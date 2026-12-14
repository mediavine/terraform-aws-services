# waf-log-bucket example

Creates the central WAF log bucket in MediavineMonitoring. Pass its `waf_log_bucket_arn` output to every `waf` module as `logging_destination_arn`.
<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
README.MD updated successfully
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 5.40 |

## Providers

No providers.

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_waf_log_bucket"></a> [waf\_log\_bucket](#module\_waf\_log\_bucket) | ../../modules/waf-log-bucket | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_bucket_name"></a> [bucket\_name](#input\_bucket\_name) | Globally unique bucket name starting with aws-waf-logs- | `string` | `"aws-waf-logs-mediavine-central"` | no |
| <a name="input_organization_id"></a> [organization\_id](#input\_organization\_id) | AWS Organizations ID whose accounts may deliver WAF logs | `string` | `"o-q3q3ramdnd"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_waf_log_bucket_arn"></a> [waf\_log\_bucket\_arn](#output\_waf\_log\_bucket\_arn) | Pass to the waf module's logging\_destination\_arn |
<!-- END_TF_DOCS -->
