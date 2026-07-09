# ---------------------------------------------------------------------------
# Role 4: RedshiftIAMRole
# Purpose: allows Redshift to access S3 for COPY/UNLOAD commands.
# S3 access scoped to data-lake-* buckets instead of AmazonS3FullAccess.
# ---------------------------------------------------------------------------

resource "aws_iam_role" "redshift_iam" {
  name               = "RedshiftIAMRole"
  description        = "Allows Redshift to run COPY/UNLOAD against data-lake-* S3 buckets"
  assume_role_policy = data.aws_iam_policy_document.redshift_assume_role.json

  tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_iam_role_policy_attachment" "redshift_iam_data_lake" {
  role       = aws_iam_role.redshift_iam.name
  policy_arn = aws_iam_policy.data_lake_bucket_access.arn
}

resource "aws_iam_role_policy_attachment" "redshift_iam_cloudwatch" {
  role       = aws_iam_role.redshift_iam.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
}
