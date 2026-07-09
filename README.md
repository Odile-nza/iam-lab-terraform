# IAM Setup for Data Engineering — Terraform + CI/CD

Terraform implementation of the IAM lab (5 roles + 1 custom policy), deployed via GitHub Actions.

## What this builds

| Role | Trusted by | Purpose |
|---|---|---|
| `DataEngineerRole` | EC2 | Pipelines: S3 (data lake), Glue, Redshift, EMR, Kinesis, Lambda, CloudWatch |
| `GlueServiceRole` | Glue | ETL jobs |
| `LambdaExecutionRole` | Lambda | Serverless processing |
| `RedshiftIAMRole` | Redshift | COPY/UNLOAD from S3 |
| `AnalystReadOnlyRole` | EC2 | Read-only Athena/Redshift/QuickSight/S3 |

Plus a custom managed policy, `DataLakeBucketAccessPolicy`, scoped to `data-lake-*`
buckets, with unencrypted uploads denied.

## Changes vs. the original console-based lab

The original lab attaches `AmazonS3FullAccess` to four of the five roles — full
read/write/delete on **every** bucket in the account, which doesn't actually
follow the least-privilege principle the lab itself describes. Here, anywhere
S3 access was needed, the role gets `DataLakeBucketAccessPolicy` instead, scoped
to `data-lake-*` buckets only.

The other AWS-managed `*FullAccess` policies (Glue, Redshift, EMR, Kinesis,
Lambda, DynamoDB) are kept as-is to match the lab's scope. In a real
environment, tighten these further with resource ARNs or tags — that's a
natural next exercise once this is working.

## Repo structure

```
terraform/
  versions.tf              # provider + backend config
  variables.tf              # aws_region, data_lake_bucket_prefix, environment
  trust_policies.tf         # assume-role documents per AWS service
  data_lake_policy.tf       # custom DataLakeBucketAccessPolicy
  role_data_engineer.tf
  role_glue_service.tf
  role_lambda_execution.tf
  role_redshift_iam.tf
  role_analyst_read_only.tf
  outputs.tf
.github/workflows/terraform.yml
```

## Before you run this

1. **Remote state** (recommended): create an S3 bucket + DynamoDB lock table,
   then uncomment the `backend "s3"` block in `versions.tf`. Without this,
   state lives only on whichever machine runs `terraform apply` — fine for
   solo local testing, risky for CI/CD with a team.

2. **AWS auth for GitHub Actions**: the workflow assumes an IAM role via OIDC
   (`secrets.AWS_ROLE_ARN`), which avoids storing long-lived AWS access keys
   in GitHub. You'll need to:
   - Create an OIDC identity provider for GitHub in IAM (one-time, per AWS account)
   - Create a role that trusts that provider, scoped to your repo
   - Add that role's ARN as a repository secret named `AWS_ROLE_ARN`

   If your mentor wants something simpler to start, you can swap this for
   static `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` secrets instead —
   OIDC is the better practice but adds setup steps.

3. **GitHub Environment gate** (optional but good practice): the apply job
   targets a GitHub Environment called `production`. If you add required
   reviewers to that environment in repo settings, merges to `main` will
   pause for manual approval before `terraform apply` runs — a middle ground
   between full auto-apply and a separate manual step.

## Local usage

```bash
cd terraform
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
terraform apply
```

## How the pipeline works

- **Pull request touching `terraform/**`** → `terraform plan` runs, results
  logged (and commented on the PR).
- **Merge to `main`** → `terraform apply -auto-approve` runs automatically
  (gated by the `production` environment if you've added required reviewers).

## Verifying after apply

```bash
terraform output
aws iam list-roles --query "Roles[?RoleName=='DataEngineerRole']"
aws iam list-attached-role-policies --role-name DataEngineerRole
```
