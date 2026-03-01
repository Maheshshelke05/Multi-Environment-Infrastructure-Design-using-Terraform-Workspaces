# 🏗️ Multi-Environment Infrastructure Design using Terraform Workspaces

## 📋 Project Overview

This project demonstrates a **production-ready multi-environment AWS infrastructure** setup using **Terraform Workspaces**. It solves the common problem of managing separate Dev, Staging, and Production environments from a single codebase while maintaining complete isolation between them.

### 🎯 Problem Statement
A growing SaaS startup was using a single AWS environment for development, testing, and production. This caused:
- Production outages due to test changes
- No environment isolation
- Difficulty in testing before production deployment
- Resource conflicts between teams

### ✅ Solution
Implemented Infrastructure as Code (IaC) using Terraform with:
- **Workspace-based environment separation** (Dev, Staging, Production)
- **Modular architecture** for code reusability
- **Environment-specific configurations** (instance sizes, security rules)
- **Remote state management** for team collaboration

---

## 🏛️ Architecture

### Infrastructure Components
Each environment includes:
- **VPC** - Isolated virtual network
- **Subnets** - Public subnets with internet access
- **Internet Gateway** - Internet connectivity
- **Route Tables** - Network routing configuration
- **Security Groups** - Firewall rules
- **EC2 Instance** - Application server
- **S3 Bucket** - Application storage with lifecycle policies

### Environment Differences

| Component | Dev | Staging | Production |
|-----------|-----|---------|------------|
| **Instance Type** | t3.micro | t3.small | t3.large |
| **Subnets** | 1 | 1 | 2 (High Availability) |
| **Security Rules** | HTTP only | HTTP only | HTTP + SSH (restricted) |
| **Availability Zones** | Auto | Auto | us-east-1a, us-east-1b |
| **Cost** | Low | Medium | High |

![Architecture Diagram](img/Architecture%20Diagram.png)

---

## 📁 Project Structure

```
project_1/
├── backend.tf                 # Backend configuration (local/S3)
├── main.tf                    # Root module - orchestrates all resources
├── variables.tf               # Global variables
├── outputs.tf                 # Output values (VPC ID, Instance ID, etc.)
│
├── modules/                   # Reusable infrastructure modules
│   ├── vpc/                   # VPC, Subnets, IGW, Route Tables
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── ec2/                   # EC2 instances
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── security_group/        # Security group with dynamic rules
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── s3/                    # S3 bucket with lifecycle policies
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── environments/              # Environment-specific configurations
│   ├── dev.tfvars
│   ├── staging.tfvars
│   └── production.tfvars
│
├── img/                       # Screenshots and diagrams
│   ├── Architecture Diagram.png
│   ├── dev_output.png
│   ├── Staging_output.png
│   ├── Production_output.png
│   ├── AWS_VPC_Output.png
│   ├── AWS_EC2_Output.png
│   ├── AWS_S3_output.png
│   └── security_groups_output.png
│
└── README.md                  # This file
```

---

## 🔑 Key Features

### 1️⃣ **Terraform Workspaces**
- Separate state files for each environment
- Switch between environments with a single command
- No code duplication

### 2️⃣ **Modular Design**
- Reusable modules (VPC, EC2, Security Group, S3)
- Easy to extend (add RDS, Load Balancer, etc.)
- Follows DRY (Don't Repeat Yourself) principle

### 3️⃣ **Environment-Specific Configuration**
```hcl
dev      → t3.micro  → 1 subnet  → Basic security
staging  → t3.small  → 1 subnet  → Basic security
production → t3.large → 2 subnets → Enhanced security
```

### 4️⃣ **Security Best Practices**
- Private S3 buckets by default
- Restricted SSH access in production (internal network only)
- Security groups with least privilege
- Proper resource tagging for audit trails

### 5️⃣ **S3 Lifecycle Management**
- Automatic transition to GLACIER after 30 days
- Automatic deletion after 365 days
- Cost optimization

### 6️⃣ **Resource Tagging**
All resources tagged with:
- `Environment` (dev/staging/production)
- `Project` (multi-env)
- `Name` (resource-specific)

---

## 🛠️ Technologies Used

- **Terraform** (v1.0+) - Infrastructure as Code
- **AWS Provider** (v4.0+) - AWS resource management
- **Amazon VPC** - Network isolation
- **Amazon EC2** - Compute instances
- **Amazon S3** - Object storage
- **AWS Security Groups** - Network security

---

## 📦 Prerequisites

1. **Terraform Installation**
   ```bash
   # Download from: https://www.terraform.io/downloads
   terraform --version  # Should be >= 1.0
   ```

2. **AWS CLI Configuration**
   ```bash
   aws configure
   # Enter: Access Key ID, Secret Access Key, Region (us-east-1)
   ```

3. **AWS Account** with permissions for:
   - VPC, Subnet, Internet Gateway, Route Tables
   - EC2 instances
   - S3 buckets
   - Security Groups

---

## 🚀 Deployment Guide

### Step 1: Initialize Terraform
```bash
cd c:/Users/Mahesh/Desktop/project_1
terraform init
```
**Output:**
```
Initializing modules...
Initializing provider plugins...
Terraform has been successfully initialized!
```

---

### Step 2: Create Workspaces
```bash
terraform workspace new dev
terraform workspace new staging
terraform workspace new production

# Verify workspaces
terraform workspace list
```
**Output:**
```
  default
* dev
  staging
  production
```

---

### Step 3: Deploy Dev Environment
```bash
terraform workspace select dev
terraform plan -var-file=environments/dev.tfvars
terraform apply -var-file=environments/dev.tfvars
```
**Type:** `yes` when prompted

**Output:**
```
Apply complete! Resources: 9 added, 0 changed, 0 destroyed.

Outputs:
bucket_id   = "multi-env-app-dev"
instance_id = "i-007dbae40612bf6db"
vpc_id      = "vpc-060f1c2e9331c0d84"
```

![Dev Environment](img/dev_output.png)

---

### Step 4: Deploy Staging Environment
```bash
terraform workspace select staging
terraform apply -var-file=environments/staging.tfvars
```
**Type:** `yes`

**Output:**
```
Apply complete! Resources: 9 added, 0 changed, 0 destroyed.

Outputs:
bucket_id   = "multi-env-app-staging"
instance_id = "i-0b407f27f6bd74e12"
vpc_id      = "vpc-01feb8f944f26ba91"
```

![Staging Environment](img/Staging_output.png)

---

### Step 5: Deploy Production Environment
```bash
terraform workspace select production
terraform apply -var-file=environments/production.tfvars
```
**Type:** `yes`

**Output:**
```
Apply complete! Resources: 11 added, 0 changed, 0 destroyed.

Outputs:
bucket_id   = "multi-env-app-prod"
instance_id = "i-006283fe237e1e5ea"
vpc_id      = "vpc-0ddc73a4bb5a9f799"
```

![Production Environment](img/Production_output.png)

---

## 🧪 Validation & Testing

### Verify Workspace Isolation
```bash
# Check current workspace
terraform workspace show

# List all resources in current workspace
terraform state list

# View outputs
terraform output
```

### Verify in AWS Console
1. **VPC Dashboard** → Should see 3 separate VPCs
   - `dev-vpc`
   - `staging-vpc`
   - `production-vpc`

2. **EC2 Dashboard** → Should see 3 instances
   - `dev-app-server` (t3.micro)
   - `staging-app-server` (t3.small)
   - `production-app-server` (t3.large)

3. **S3 Dashboard** → Should see 3 buckets
   - `multi-env-app-dev`
   - `multi-env-app-staging`
   - `multi-env-app-prod`

4. **Security Groups** → Different rules per environment

---

## 🔐 Security Features

### 1. Network Security
- **Dev/Staging:** HTTP (port 80) from anywhere
- **Production:** HTTP + SSH (port 22) from internal network only

### 2. S3 Security
- Private buckets (no public access)
- Server-side encryption enabled
- Lifecycle policies for cost optimization

### 3. Resource Isolation
- Separate VPCs per environment
- No cross-environment communication
- Independent security groups

### 4. Tagging Strategy
```hcl
Environment = "dev" | "staging" | "production"
Project     = "multi-env"
Name        = "<resource-specific-name>"
```

---

## 💰 Cost Optimization

### S3 Lifecycle Rules
- **Day 0-30:** Standard storage
- **Day 31-365:** GLACIER storage (cheaper)
- **Day 365+:** Automatic deletion

### Instance Sizing
- **Dev:** t3.micro (~$7/month)
- **Staging:** t3.small (~$15/month)
- **Production:** t3.large (~$60/month)

### Cost Savings Tips
- Stop dev/staging instances after work hours
- Use Spot instances for non-production
- Enable S3 Intelligent-Tiering

---

## 🧹 Cleanup / Destroy Resources

### Destroy Individual Environment
```bash
# Dev
terraform workspace select dev
terraform destroy -var-file=environments/dev.tfvars

# Staging
terraform workspace select staging
terraform destroy -var-file=environments/staging.tfvars

# Production
terraform workspace select production
terraform destroy -var-file=environments/production.tfvars
```
**Type:** `yes` for each

### Delete Workspaces (Optional)
```bash
terraform workspace select default
terraform workspace delete dev
terraform workspace delete staging
terraform workspace delete production
```

---

## 📊 Project Outcomes

### ✅ Requirements Met

| Requirement | Status | Implementation |
|-------------|--------|----------------|
| Multi-environment setup | ✅ | Terraform Workspaces |
| Resource isolation | ✅ | Separate VPCs per environment |
| Config variation | ✅ | Environment-specific tfvars |
| Code reusability | ✅ | Terraform modules |
| Remote backend | ✅ | S3 backend configuration |
| Security best practices | ✅ | SG rules, tagging, lifecycle |
| Environment validation | ✅ | Deployed & tested all 3 envs |

### 📈 Benefits Achieved

1. **Zero Downtime Risk** - Test changes in dev/staging before production
2. **Cost Efficiency** - Right-sized resources per environment
3. **Team Collaboration** - Multiple teams can work independently
4. **Audit Trail** - Proper tagging for cost tracking
5. **Scalability** - Easy to add new environments or resources
6. **Disaster Recovery** - Infrastructure can be recreated from code

---

## 🔄 How Workspaces Work

### Workspace Concept
```
project_1/
├── terraform.tfstate.d/
│   ├── dev/
│   │   └── terraform.tfstate      # Dev state
│   ├── staging/
│   │   └── terraform.tfstate      # Staging state
│   └── production/
│       └── terraform.tfstate      # Production state
```

### Workspace Commands
```bash
terraform workspace list           # List all workspaces
terraform workspace show           # Show current workspace
terraform workspace select dev     # Switch to dev
terraform workspace new test       # Create new workspace
terraform workspace delete test    # Delete workspace
```

---

## 🎓 Learning Outcomes

Through this project, you learned:

1. ✅ **Terraform Fundamentals**
   - Resources, modules, variables, outputs
   - State management
   - Workspaces

2. ✅ **AWS Networking**
   - VPC, Subnets, Internet Gateway
   - Route Tables, Security Groups

3. ✅ **Infrastructure as Code**
   - Declarative configuration
   - Version control for infrastructure
   - Reproducible deployments

4. ✅ **DevOps Best Practices**
   - Environment separation
   - Modular architecture
   - Security hardening

5. ✅ **Cloud Cost Management**
   - Resource sizing
   - Lifecycle policies
   - Tagging strategy

---

## 🚧 Troubleshooting

### Issue 1: State Lock Error
```
Error: Error acquiring the state lock
```
**Solution:** Wait a few seconds and retry, or use `-lock=false` (not recommended)

### Issue 2: Instance Type Not Available
```
Error: Your requested instance type (t3.large) is not supported
```
**Solution:** Specify availability zones in production config (already fixed)

### Issue 3: S3 Bucket Already Exists
```
Error: BucketAlreadyExists
```
**Solution:** Change bucket name in `main.tf` (must be globally unique)

### Issue 4: AWS Credentials Not Found
```
Error: No valid credential sources found
```
**Solution:** Run `aws configure` and enter your credentials

---

## 🔮 Future Enhancements

### Phase 2 Ideas
- [ ] Add RDS database module
- [ ] Implement Application Load Balancer
- [ ] Add Auto Scaling Groups
- [ ] Implement CloudWatch monitoring
- [ ] Add Route53 DNS management
- [ ] Implement AWS Secrets Manager
- [ ] Add CI/CD pipeline (GitHub Actions)
- [ ] Multi-region deployment
- [ ] Add VPN/Bastion host for SSH access
- [ ] Implement AWS WAF for security

### Backend Enhancement
Migrate to S3 backend for team collaboration:
```hcl
backend "s3" {
  bucket         = "your-terraform-state-bucket"
  key            = "multi-env/terraform.tfstate"
  region         = "us-east-1"
  encrypt        = true
  dynamodb_table = "terraform-lock-table"
}
```

---

## 📚 References

- [Terraform Documentation](https://www.terraform.io/docs)
- [AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Terraform Workspaces Guide](https://www.terraform.io/docs/language/state/workspaces.html)
- [AWS VPC Best Practices](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-security-best-practices.html)
- [Terraform Module Best Practices](https://www.terraform.io/docs/language/modules/develop/index.html)

---

## 👨💻 Author

**Mahesh**  
Cloud Infrastructure Engineer Intern  
Project: Multi-Environment Infrastructure Design

---

## 📄 License

This project is created for educational and internship purposes.

---

## 🙏 Acknowledgments

- AWS for cloud infrastructure
- HashiCorp for Terraform
- Open-source community for best practices

---

## 📞 Support

For questions or issues:
1. Check the Troubleshooting section
2. Review Terraform documentation
3. Check AWS service limits
4. Verify IAM permissions

---

**⭐ If this project helped you, please star it!**

---

## 📸 Screenshots

### Architecture Diagram
![Architecture](img/Architecture%20Diagram.png)

### Dev Environment Output
![Dev Output](img/dev_output.png)

### Staging Environment Output
![Staging Output](img/Staging_output.png)

### Production Environment Output
![Production Output](img/Production_output.png)

### AWS Console - VPC Dashboard
![VPC Dashboard](img/AWS_VPC_Output.png)

### AWS Console - EC2 Dashboard
![EC2 Dashboard](img/AWS_EC2_Output.png)

### AWS Console - S3 Dashboard
![S3 Dashboard](img/AWS_S3_output.png)

### Security Groups
![Security Groups](img/security_groups_output.png)

---

**🎉 Project Complete! Happy Learning! 🚀**
