# ---------------------------------------------------------------------------
# Role 2: GlueServiceRole
# Purpose: used by AWS Glue jobs for ETL processing.
# S3 access scoped to data-lake-* buckets instead of AmazonS3FullAccess.
# ---------------------------------------------------------------------------

resource "aws_iam_role" "glue_service" {
  name               = "GlueServiceRole"
  description        = "Service role used by AWS Glue ETL jobs"
  assume_role_policy = data.aws_iam_policy_document.glue_assume_role.json

  tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_iam_role_policy_attachment" "glue_service_glue" {
  role       = aws_iam_role.glue_service.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

resource "aws_iam_role_policy_attachment" "glue_service_data_lake" {
  role       = aws_iam_role.glue_service.name
  policy_arn = aws_iam_policy.data_lake_bucket_access.arn
}

resource "aws_iam_role_policy_attachment" "glue_service_cloudwatch" {
  role       = aws_iam_role.glue_service.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
}

resource "aws_iam_role_policy_attachment" "glue_service_secrets" {
  role       = aws_iam_role.glue_service.name
  policy_arn = "arn:aws:iam::aws:policy/SecretsManagerReadWrite"
}
