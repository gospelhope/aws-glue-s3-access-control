# AWS Glue S3 Access Control

Terraform configuration for restricting an existing AWS Glue execution role to the S3 buckets used by a Bronze-to-Silver data pipeline.

## Access model

| Resource | Permissions |
| --- | --- |
| Bronze bucket | List bucket, read objects |
| Silver bucket | List bucket, write objects |
| Silver objects (optional) | Delete objects for workflows that explicitly require cleanup |

No wildcard S3 actions or account-wide S3 resource permissions are granted by this policy. Other policies attached to the role can still grant additional access. This example assumes the Glue role and buckets already exist; it does not provision a Glue job or data lake.

## Validate locally

Terraform 1.7+ is required for the mocked policy tests (the configuration itself supports 1.3+).

```sh
terraform init -backend=false
terraform validate
terraform test
```

The tests use a mocked AWS provider and do not deploy resources.

## Configuration

Copy `terraform.tfvars.example` to `terraform.tfvars` and supply the existing bucket and role names. Review `terraform plan` before applying. The optional deletion permission is disabled by default.

This is a reference implementation derived from a cloud security design review. It has not been deployed as a standalone stack. Jobs using SSE-KMS, additional prefixes, temporary data or output readback may need additional scoped permissions.
