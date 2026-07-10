variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "data_lake_bucket_prefix" {
  description = "Prefix used for data lake S3 buckets that roles are scoped to (e.g. 'data-lake-' matches data-lake-raw, data-lake-curated, etc.)"
  type        = string
  default     = "data-lake-"
}

variable "environment" {
  description = "Environment tag applied to all resources (e.g. dev, staging, prod)"
  type        = string
  default     = "dev"
}
# updated
# trigger
# fresh creds
# fix creds
# plan only pipeline
# update
