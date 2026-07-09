# ---------------------------------------------------------------------------
# Role 3: LambdaExecutionRole
# Purpose: used by Lambda functions for serverless data processing.
# S3 access scoped to data-lake-* buckets instead of AmazonS3FullAccess.
# DynamoDB/Kinesis kept as FullAccess to match lab scope — in production
# these should be scoped to specific table/stream ARNs.
# ---------------------------------------------------------------------------

resource "aws_iam_role" "lambda_execution" {
  name               = "LambdaExecutionRole"
  description        = "Execution role for Lambda functions doing serverless data processing"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json

  tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_iam_role_policy_attachment" "lambda_execution_basic" {
  role       = aws_iam_role.lambda_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "lambda_execution_data_lake" {
  role       = aws_iam_role.lambda_execution.name
  policy_arn = aws_iam_policy.data_lake_bucket_access.arn
}

resource "aws_iam_role_policy_attachment" "lambda_execution_dynamodb" {
  role       = aws_iam_role.lambda_execution.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess"
}

resource "aws_iam_role_policy_attachment" "lambda_execution_kinesis" {
  role       = aws_iam_role.lambda_execution.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonKinesisFullAccess"
}

resource "aws_iam_role_policy_attachment" "lambda_execution_secrets" {
  role       = aws_iam_role.lambda_execution.name
  policy_arn = "arn:aws:iam::aws:policy/SecretsManagerReadWrite"
}
