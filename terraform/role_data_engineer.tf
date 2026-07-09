# ---------------------------------------------------------------------------
# Role 1: DataEngineerRole
# Purpose: main role for data engineers — pipelines, S3, Glue, Redshift, etc.
#
# NOTE on least privilege: the original lab attaches AmazonS3FullAccess,
# which grants read/write/delete on every bucket in the account. We swap
# that for the scoped DataLakeBucketAccessPolicy (data-lake-* buckets only,
# encrypted uploads only). The remaining FullAccess policies (Glue,
# Redshift, EMR, Kinesis, Lambda) are kept as managed policies for now to
# match lab scope — in a real environment these should also be scoped to
# specific resources/tags.
# ---------------------------------------------------------------------------

resource "aws_iam_role" "data_engineer" {
  name               = "DataEngineerRole"
  description        = "Role for data engineers to access S3 (data lake), Glue, Redshift, EMR, Kinesis, Lambda, and CloudWatch"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_iam_role_policy_attachment" "data_engineer_data_lake" {
  role       = aws_iam_role.data_engineer.name
  policy_arn = aws_iam_policy.data_lake_bucket_access.arn
}

resource "aws_iam_role_policy_attachment" "data_engineer_glue" {
  role       = aws_iam_role.data_engineer.name
  policy_arn = "arn:aws:iam::aws:policy/AWSGlueConsoleFullAccess"
}

resource "aws_iam_role_policy_attachment" "data_engineer_redshift" {
  role       = aws_iam_role.data_engineer.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRedshiftFullAccess"
}

resource "aws_iam_role_policy_attachment" "data_engineer_emr" {
  role       = aws_iam_role.data_engineer.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEMRFullAccessPolicy_v2"
}

resource "aws_iam_role_policy_attachment" "data_engineer_kinesis" {
  role       = aws_iam_role.data_engineer.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonKinesisFullAccess"
}

resource "aws_iam_role_policy_attachment" "data_engineer_lambda" {
  role       = aws_iam_role.data_engineer.name
  policy_arn = "arn:aws:iam::aws:policy/AWSLambda_FullAccess"
}

resource "aws_iam_role_policy_attachment" "data_engineer_cloudwatch" {
  role       = aws_iam_role.data_engineer.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
}
