resource "aws_s3_bucket" "app_storage" {
  bucket = var.bucket_name

  tags = merge(
    var.tags,
    {
      Environment = var.environment
    }
  )
}

resource "aws_s3_bucket_lifecycle_configuration" "rules" {
  bucket = aws_s3_bucket.app_storage.id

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
}
