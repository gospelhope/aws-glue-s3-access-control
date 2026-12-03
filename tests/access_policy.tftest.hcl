mock_provider "aws" {}

variables {
  glue_role_name     = "example-glue-role"
  bronze_bucket_name = "example-bronze"
  silver_bucket_name = "example-silver"
}

run "default_permissions" {
  command = plan

  assert {
    condition = (
      toset(jsondecode(aws_iam_role_policy.glue_s3_access.policy).Statement[0].Action) == toset(["s3:ListBucket"]) &&
      toset(jsondecode(aws_iam_role_policy.glue_s3_access.policy).Statement[0].Resource) == toset(["arn:aws:s3:::example-bronze", "arn:aws:s3:::example-silver"])
    )
    error_message = "ListBucket should be limited to the two data lake buckets."
  }

  assert {
    condition = (
      toset(jsondecode(aws_iam_role_policy.glue_s3_access.policy).Statement[1].Action) == toset(["s3:GetObject"]) &&
      toset(jsondecode(aws_iam_role_policy.glue_s3_access.policy).Statement[1].Resource) == toset(["arn:aws:s3:::example-bronze/*"])
    )
    error_message = "Bronze access must be read-only and scoped to Bronze objects."
  }

  assert {
    condition = (
      toset(jsondecode(aws_iam_role_policy.glue_s3_access.policy).Statement[2].Action) == toset(["s3:PutObject"]) &&
      toset(jsondecode(aws_iam_role_policy.glue_s3_access.policy).Statement[2].Resource) == toset(["arn:aws:s3:::example-silver/*"])
    )
    error_message = "Silver must be write-only by default, without deletion access."
  }
}

run "optional_delete_permissions" {
  command = plan

  variables {
    glue_needs_silver_delete = true
  }

  assert {
    condition = (
      toset(jsondecode(aws_iam_role_policy.glue_s3_access.policy).Statement[2].Action) == toset(["s3:PutObject", "s3:DeleteObject"]) &&
      toset(jsondecode(aws_iam_role_policy.glue_s3_access.policy).Statement[2].Resource) == toset(["arn:aws:s3:::example-silver/*"])
    )
    error_message = "Optional deletion must be limited to Silver objects."
  }
}
