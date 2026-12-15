# waf example

Shows the WAF module on a public ALB, on a CDN-fronted origin locked with a shared-secret header, and on a CloudFront distribution.
<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
README.MD updated successfully
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 5.40 |
| <a name="requirement_http"></a> [http](#requirement\_http) | ~> 3.4 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_http"></a> [http](#provider\_http) | ~> 3.4 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_waf_alb"></a> [waf\_alb](#module\_waf\_alb) | ../../modules/waf | n/a |
| <a name="module_waf_cdn_origin"></a> [waf\_cdn\_origin](#module\_waf\_cdn\_origin) | ../../modules/waf | n/a |
| <a name="module_waf_cloudfront"></a> [waf\_cloudfront](#module\_waf\_cloudfront) | ../../modules/waf | n/a |
| <a name="module_waf_fastly_origin"></a> [waf\_fastly\_origin](#module\_waf\_fastly\_origin) | ../../modules/waf | n/a |

## Resources

| Name | Type |
|------|------|
| [http_http.fastly_ip_ranges](https://registry.terraform.io/providers/hashicorp/http/latest/docs/data-sources/http) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_alb_arn"></a> [alb\_arn](#input\_alb\_arn) | ARN of a public ALB to protect | `string` | n/a | yes |
| <a name="input_cdn_origin_alb_arn"></a> [cdn\_origin\_alb\_arn](#input\_cdn\_origin\_alb\_arn) | ARN of an ALB that sits behind a CDN | `string` | n/a | yes |
| <a name="input_fastly_origin_alb_arn"></a> [fastly\_origin\_alb\_arn](#input\_fastly\_origin\_alb\_arn) | ARN of an ALB that sits behind Fastly | `string` | n/a | yes |
| <a name="input_origin_verify_secret"></a> [origin\_verify\_secret](#input\_origin\_verify\_secret) | Shared secret the CDN sends in x-origin-verify | `string` | n/a | yes |
| <a name="input_waf_log_bucket_arn"></a> [waf\_log\_bucket\_arn](#input\_waf\_log\_bucket\_arn) | ARN of the central WAF log bucket in MediavineMonitoring (output bucket\_arn of the waf-log-bucket module) | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_alb_web_acl_arn"></a> [alb\_web\_acl\_arn](#output\_alb\_web\_acl\_arn) | ARN of the ALB web ACL |
| <a name="output_cloudfront_web_acl_arn"></a> [cloudfront\_web\_acl\_arn](#output\_cloudfront\_web\_acl\_arn) | ARN of the CloudFront web ACL |
<!-- END_TF_DOCS -->
