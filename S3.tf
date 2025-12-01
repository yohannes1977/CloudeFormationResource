# Terraform configuration for creating an S3 bucket with configurable parameters



variable "s3_bucket_name" {
	description = "Name of the S3 bucket to create (must be globally unique)"
	type        = string
	default     = ""
}

variable "s3_acl" {
	description = "ACL for the S3 bucket"
	type        = string
	default     = "private"
}

resource "aws_s3_bucket" "this" {
	bucket = var.s3_bucket_name == "" ? null : var.s3_bucket_name
	acl    = var.s3_acl

	versioning {
		enabled = true
	}

	lifecycle_rule {
		id      = "auto-delete-old-objects"
		enabled = false
	}
}

resource "aws_s3_bucket_public_access_block" "this" {
	bucket = aws_s3_bucket.this.id

	block_public_acls       = true
	block_public_policy     = true
	ignore_public_acls      = true
	restrict_public_buckets = true
}

output "s3_bucket_id" {
	description = "The name (ID) of the created S3 bucket"
	value       = aws_s3_bucket.this.id
}

output "s3_bucket_arn" {
	description = "ARN of the created S3 bucket"
	value       = aws_s3_bucket.this.arn
}