# 📝 Interview Q&A - Part 2

## Remaining Project Questions (6-15)

### Q6. How do you handle environment-specific configurations?

**Answer:**

I use a multi-layered approach combining locals, variables, and tfvars files:

**Layer 1: Locals Block (main.tf)**
```hcl
locals {
  env = terraform.workspace
  
  settings = {
    dev = {
      instance_type  = "t3.micro"
      ami            = "ami-0c94855ba95c71c99"
      bucket_suffix  = "dev"
      cidr_block     = "10.0.0.0/16"
      public_subnets = ["10.0.1.0/24"]
    }
    staging = {
      instance_type  = "t3.small"
      bucket_suffix  = "staging"
      public_subnets = ["10.0.2.0/24"]
    }
    production = {
      instance_type  = "t3.large"
      bucket_suffix  = "prod"
      public_subnets = ["10.0.3.0/24", "10.0.4.0/24"]
      azs            = ["us-east-1a", "us-east-1b"]
    }
  }
}
```

**Layer 2: Environment-specific tfvars**
```
environments/
├── dev.tfvars
├── staging.tfvars
└── production.tfvars
```

**Layer 3: Dynamic Configuration**
```hcl
module "ec2" {
  instance_type = local.settings[local.env].instance_type
}
```

This gives flexibility and maintainability.

---

### Q7. What security measures did you implement?

**Answer:**

**1. Network Security:**
- Private S3 buckets
- Restricted SSH (production only, internal network)
- Security groups with least privilege

**2. Access Control:**
- Environment-specific IAM roles
- No hardcoded credentials
- AWS credentials via aws configure

**3. Data Security:**
- S3 server-side encryption
- Private bucket ACLs
- Lifecycle policies for data retention

**4. Operational Security:**
- Resource tagging for audit trails
- Separate VPCs (network isolation)
- State file encryption (when using S3 backend)

**5. Compliance:**
- Environment tags for tracking
- Proper naming conventions
- Documentation

---

### Q8. Explain the S3 lifecycle policy implementation.

**Answer:**

**Policy Configuration:**
```hcl
rule {
  id     = "cleanup"
  status = "Enabled"
  
  transition {
    days          = 30
    storage_class = "GLACIER"
  }
  
  expiration {
    days = 365
  }
}
```

**Timeline:**
- **Day 0-30:** Standard storage ($0.023/GB)
- **Day 31-365:** GLACIER storage ($0.004/GB) - 82% cheaper
- **Day 365+:** Automatic deletion

**Cost Savings Example:**
- 100GB data for 1 year
- Standard: $276/year
- With lifecycle: $100/year
- **Savings: $176/year (64%)**

---

### Q9. Why specify availability zones for production?

**Answer:**

**Problem Encountered:**
When deploying production, got error:
```
Error: t3.large not supported in us-east-1e
```

**Solution:**
Explicitly specified AZs:
```hcl
availability_zones = ["us-east-1a", "us-east-1b"]
```

**Benefits:**
1. **High Availability:** 2 subnets in different AZs
2. **Instance Type Support:** Ensured t3.large available
3. **Disaster Recovery:** If one AZ fails, other continues
4. **Predictability:** Know exactly where resources are

**Dev/Staging:** Auto AZ selection for cost optimization

---

### Q10. How to add a new environment (QA)?

**Answer:**

**Step 1:** Create tfvars file
```bash
# environments/qa.tfvars
aws_region = "us-east-1"
```

**Step 2:** Add to locals
```hcl
locals {
  settings = {
    qa = {
      instance_type  = "t3.small"
      bucket_suffix  = "qa"
      public_subnets = ["10.0.5.0/24"]
    }
  }
}
```

**Step 3:** Create workspace
```bash
terraform workspace new qa
```

**Step 4:** Deploy
```bash
terraform workspace select qa
terraform apply -var-file=environments/qa.tfvars
```

Takes 5 minutes to add new environment!

---

## 🔧 Terraform General Questions (30)

### Q1. What is Terraform?

**Answer:**

Terraform is an **Infrastructure as Code (IaC)** tool by HashiCorp.

**Key Features:**
- Declarative configuration (describe what you want)
- Multi-cloud support (AWS, Azure, GCP)
- State management
- Execution plans
- Resource graph

**Example:**
```hcl
resource "aws_instance" "web" {
  ami           = "ami-123456"
  instance_type = "t3.micro"
}
```

**Benefits:**
- Version control infrastructure
- Automate deployments
- Consistent environments
- Disaster recovery

---

### Q2. Terraform vs CloudFormation?

**Answer:**

| Feature | Terraform | CloudFormation |
|---------|-----------|----------------|
| **Cloud Support** | Multi-cloud | AWS only |
| **Language** | HCL | JSON/YAML |
| **State** | Explicit state file | Implicit |
| **Community** | Large | AWS-focused |
| **Learning Curve** | Moderate | Steep |

**When to use Terraform:**
- Multi-cloud strategy
- Better syntax (HCL)
- Larger community

**When to use CloudFormation:**
- AWS-only
- Native integration
- No state management needed

---

### Q3. What is terraform state?

**Answer:**

State file tracks infrastructure:

**Contents:**
- Resource IDs
- Attributes
- Dependencies
- Metadata

**Location:**
- Local: `terraform.tfstate`
- Remote: S3, Terraform Cloud

**Why important:**
- Maps config to real resources
- Tracks metadata
- Performance optimization
- Collaboration

**Best Practices:**
- Use remote backend
- Enable state locking
- Never edit manually
- Regular backups

---

### Q4. Explain terraform plan vs apply.

**Answer:**

**terraform plan:**
- Dry run
- Shows what will change
- No modifications
- Safe to run anytime

**Output:**
```
Plan: 5 to add, 2 to change, 1 to destroy
```

**terraform apply:**
- Executes changes
- Modifies infrastructure
- Updates state file
- Requires confirmation

**Workflow:**
```bash
terraform plan -out=plan.tfplan
# Review changes
terraform apply plan.tfplan
```

---

### Q5. What are Terraform modules?

**Answer:**

Modules are reusable containers of resources.

**Structure:**
```
modules/vpc/
├── main.tf
├── variables.tf
└── outputs.tf
```

**Usage:**
```hcl
module "vpc" {
  source = "./modules/vpc"
  cidr   = "10.0.0.0/16"
}
```

**Benefits:**
- Code reusability
- Organization
- Encapsulation
- Sharing

**Types:**
- Local modules (./modules/vpc)
- Registry modules (terraform-aws-modules/vpc/aws)
- Git modules (git::https://...)

---

### Q6. What are Terraform workspaces?

**Answer:**

Workspaces manage multiple environments from single config.

**Commands:**
```bash
terraform workspace new dev
terraform workspace list
terraform workspace select prod
terraform workspace show
```

**State Organization:**
```
terraform.tfstate.d/
├── dev/terraform.tfstate
├── staging/terraform.tfstate
└── prod/terraform.tfstate
```

**Use Cases:**
- Multiple environments
- Testing changes
- Parallel development

**Access in code:**
```hcl
locals {
  env = terraform.workspace
}
```

---

### Q7. What is terraform init?

**Answer:**

Initializes Terraform working directory.

**What it does:**
1. Downloads provider plugins
2. Initializes backend
3. Downloads modules
4. Creates .terraform directory

**When to run:**
- New project
- New provider added
- Backend changed
- Module added

**Flags:**
```bash
terraform init -upgrade  # Upgrade providers
terraform init -reconfigure  # Reconfigure backend
```

---

### Q8. Explain Terraform variables.

**Answer:**

**Input Variables:**
```hcl
variable "instance_type" {
  type        = string
  default     = "t3.micro"
  description = "EC2 instance type"
}
```

**Usage:**
```hcl
resource "aws_instance" "web" {
  instance_type = var.instance_type
}
```

**Setting values:**
```bash
# CLI
terraform apply -var="instance_type=t3.small"

# tfvars file
terraform apply -var-file="prod.tfvars"

# Environment variable
export TF_VAR_instance_type=t3.small
```

**Types:**
- string
- number
- bool
- list
- map
- object

---

### Q9. What are output values?

**Answer:**

Outputs expose information after apply.

**Definition:**
```hcl
output "instance_ip" {
  value       = aws_instance.web.public_ip
  description = "Public IP of instance"
}
```

**View outputs:**
```bash
terraform output
terraform output instance_ip
```

**Use cases:**
- Display important values
- Pass to other modules
- CI/CD integration
- Documentation

---

### Q10. What is state locking?

**Answer:**

Prevents concurrent state modifications.

**Without locking:**
- User A runs apply
- User B runs apply simultaneously
- State corruption

**With locking:**
- User A acquires lock
- User B waits
- Sequential operations

**Implementation:**
```hcl
backend "s3" {
  bucket         = "my-state"
  key            = "terraform.tfstate"
  dynamodb_table = "terraform-locks"
}
```

**DynamoDB table:**
- Stores lock information
- Automatic lock/unlock
- Prevents conflicts

---

### Q11-30. Quick Fire Terraform Questions

**Q11. What is terraform destroy?**
Removes all managed resources. Use with caution.

**Q12. What are data sources?**
Fetch information without managing resources.

**Q13. What is count?**
Create multiple resource instances using index.

**Q14. What is for_each?**
Create instances using map/set keys. Better than count.

**Q15. What are dynamic blocks?**
Generate nested blocks dynamically.

**Q16. What is terraform fmt?**
Formats code to canonical style.

**Q17. What is terraform validate?**
Checks configuration syntax.

**Q18. What are provisioners?**
Execute scripts during resource creation. Use sparingly.

**Q19. What is terraform import?**
Bring existing resources under Terraform management.

**Q20. What are lifecycle rules?**
Control resource behavior (create_before_destroy, prevent_destroy).

**Q21. What is terraform taint?**
Mark resource for recreation. Replaced by -replace flag.

**Q22. What are providers?**
Plugins to interact with APIs (AWS, Azure, etc).

**Q23. What is terraform graph?**
Generate dependency graph visualization.

**Q24. What is terraform refresh?**
Update state with real infrastructure. Use apply -refresh-only.

**Q25. What are meta-arguments?**
Special arguments: depends_on, count, for_each, provider, lifecycle.

**Q26. What is remote backend?**
Store state remotely (S3, Terraform Cloud) for collaboration.

**Q27. What is Terraform Cloud?**
HashiCorp's managed service for Terraform.

**Q28. What are sensitive variables?**
Variables marked sensitive won't show in logs.

**Q29. What is terraform console?**
Interactive console for testing expressions.

**Q30. What are best practices?**
- Use remote backend
- Use modules
- Version control
- Never commit state
- Use workspaces
- Tag resources
- Document code

---

**🎉 Interview Ready! Good Luck! 🚀**
