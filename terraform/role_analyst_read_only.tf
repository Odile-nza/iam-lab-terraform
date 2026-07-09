resource "aws_iam_role" "analyst_read_only" {
  name               = "AnalystReadOnlyRole"
  description        = "Read-only access for analysts using Athena, Redshift, and S3"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_iam_role_policy_attachment" "analyst_athena" {
  role       = aws_iam_role.analyst_read_only.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonAthenaFullAccess"
}

resource "aws_iam_role_policy_attachment" "analyst_redshift_ro" {
  role       = aws_iam_role.analyst_read_only.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRedshiftReadOnlyAccess"
}

resource "aws_iam_role_policy_attachment" "analyst_s3_ro" {
  role       = aws_iam_role.analyst_read_only.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}
