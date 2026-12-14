# waf-log-bucket
<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
README.MD updated successfully
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->

<!-- BEGIN_TF_DOCS -->
# waf-log-bucket

Central S3 bucket for AWS WAF logs, deployed once in the logging account
(MediavineMonitoring). Web ACLs in other accounts point at it with the waf
module's `logging_destination_arn`.

WAF writes through the log delivery service (delivery.logs.amazonaws.com),
so the bucket policy grants that service write access, limited to the
listed source accounts and/or the organization. Logs land under
`AWSLogs/<account-id>/WAFLogs/<region>/<web-acl-name>/YYYY/MM/DD/HH/mm/`.

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.40.0, < 6.0.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.40.0, < 6.0.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_s3_bucket.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_lifecycle_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_lifecycle_configuration) | resource |
| [aws_s3_bucket_logging.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_logging) | resource |
| [aws_s3_bucket_ownership_controls.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_ownership_controls) | resource |
| [aws_s3_bucket_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy) | resource |
| [aws_s3_bucket_public_access_block.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block) | resource |
| [aws_s3_bucket_server_side_encryption_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_server_side_encryption_configuration) | resource |
| [aws_s3_bucket_versioning.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning) | resource |
| [aws_iam_policy_document.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_access_log_bucket"></a> [access\_log\_bucket](#input\_access\_log\_bucket) | Optional bucket that receives S3 server access logs for this bucket. | `string` | `null` | no |
| <a name="input_bucket_name"></a> [bucket\_name](#input\_bucket\_name) | Name of the central WAF log bucket. WAF only delivers to buckets whose name starts with aws-waf-logs-. | `string` | n/a | yes |
| <a name="input_kms_key_arn"></a> [kms\_key\_arn](#input\_kms\_key\_arn) | Optional customer managed KMS key for SSE-KMS. Its key policy must let delivery.logs.amazonaws.com use kms:GenerateDataKey and kms:Decrypt. Null uses SSE-S3. | `string` | `null` | no |
| <a name="input_log_retention_days"></a> [log\_retention\_days](#input\_log\_retention\_days) | Days to keep WAF logs before they expire. | `number` | `365` | no |
| <a name="input_source_account_ids"></a> [source\_account\_ids](#input\_source\_account\_ids) | AWS account IDs whose web ACLs may deliver logs to this bucket. Each account writes under AWSLogs/<account-id>/WAFLogs/. | `list(string)` | `[]` | no |
| <a name="input_source_organization_id"></a> [source\_organization\_id](#input\_source\_organization\_id) | Optional AWS Organizations ID (o-xxxxxxxxxx). When set, any account in the organization may deliver WAF logs, so new accounts don't need a policy change. | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to every resource. | `map(string)` | `{}` | no |
| <a name="input_transition_to_ia_days"></a> [transition\_to\_ia\_days](#input\_transition\_to\_ia\_days) | Days before logs move to S3 Standard-IA. Null disables the transition. | `number` | `30` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_bucket_arn"></a> [bucket\_arn](#output\_bucket\_arn) | ARN of the WAF log bucket. Pass to the waf module's logging\_destination\_arn in each source account. |
| <a name="output_bucket_name"></a> [bucket\_name](#output\_bucket\_name) | Name of the WAF log bucket |
<!-- END_TF_DOCS -->
