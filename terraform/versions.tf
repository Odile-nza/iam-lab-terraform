terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Remote state backend — uncomment and fill in once you've created
  # an S3 bucket + DynamoDB lock table for shared/CI state.
  #
  # backend "s3" {
  #   bucket         = "your-terraform-state-bucket"
  #   key            = "iam-lab/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-locks"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region
}
