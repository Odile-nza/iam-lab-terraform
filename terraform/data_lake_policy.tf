# Custom policy: scoped access to data-lake-* buckets only, with
# unencrypted uploads denied. This is the one piece of the original
# lab that already followed least privilege — kept mostly as-is.

data "aws_iam_policy_document" "data_lake_bucket_access" {
  statement {
    sid    = "ListDataLakeBucket"
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation",
    ]
    resources = ["arn:aws:s3:::${var.data_lake_bucket_prefix}*"]
  }

  statement {
    sid    = "ReadWriteDataLakeObjects"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
    ]
    resources = ["arn:aws:s3:::${var.data_lake_bucket_prefix}*/*"]
  }

  statement {
    sid    = "DenyUnencryptedUploads"
    effect = "Deny"
    actions = ["s3:PutObject"]
    resources = ["arn:aws:s3:::${var.data_lake_bucket_prefix}*/*"]

    condition {
      test     = "StringNotEquals"
      variable = "s3:x-amz-server-side-encryption"
      values   = ["AES256"]
    }
  }
}

resource "aws_iam_policy" "data_lake_bucket_access" {
  name        = "DataLakeBucketAccessPolicy"
  description = "Scoped access to data-lake-* S3 buckets with encryption enforcement"
  policy      = data.aws_iam_policy_document.data_lake_bucket_access.json
}
