variable "environment" {
  type        = string
  description = "Environment name"
}

variable "bucket_name" {
  description = "Name of the S3 bucket"
  type        = string
}

variable "tags" {
  type        = map(string)
  description = "Additional tags"
  default     = {}
}
