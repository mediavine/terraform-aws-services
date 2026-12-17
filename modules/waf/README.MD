# waf
<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
README.MD updated successfully
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->

<!-- BEGIN_TF_DOCS -->
# waf

AWS WAFv2 web ACL for public HTTP(S) endpoints (SRE-3890).

- AWS managed rule groups (IP reputation, common, known bad inputs) by default
- Per-IP rate limiting
- A single `mode` switch: ship in `count`, review logs for about a week, then set `block`
- Optional origin lock, so an origin only serves its CDN: by source IP range, by
  shared-secret header, or both, with exact-path exemptions for direct callers
- Attaches to REGIONAL resources; CLOUDFRONT web ACLs are attached on the distribution
- Logging on by default, to the central aws-waf-logs- S3 bucket in MediavineMonitoring
  (created once with the waf-log-bucket module)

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
| [aws_wafv2_ip_set.allowed_source](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/wafv2_ip_set) | resource |
| [aws_wafv2_web_acl.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/wafv2_web_acl) | resource |
| [aws_wafv2_web_acl_association.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/wafv2_web_acl_association) | resource |
| [aws_wafv2_web_acl_logging_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/wafv2_web_acl_logging_configuration) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_allowed_source_cidrs"></a> [allowed\_source\_cidrs](#input\_allowed\_source\_cidrs) | Optional source IP ranges (IPv4 and IPv6) allowed to reach the origin, normally the CDN's published ranges. Requests from any other source IP are counted or blocked (per var.origin\_lock\_mode), except on origin\_lock\_exempt\_paths. Null turns the rule off. Must be known at plan time. A CDN's ranges are shared by all its customers, so required\_header\_name is the stronger lock. | `list(string)` | `null` | no |
| <a name="input_allowed_source_rule_priority"></a> [allowed\_source\_rule\_priority](#input\_allowed\_source\_rule\_priority) | Priority of the allowed\_source\_cidrs rule. Must be unique across the web ACL. | `number` | `5` | no |
| <a name="input_associated_resource_arns"></a> [associated\_resource\_arns](#input\_associated\_resource\_arns) | REGIONAL scope only. Map of a static key to the ARN of a resource to attach the web ACL to (ALB, API Gateway REST stage, AppSync API, Cognito user pool, App Runner service). Keys must be known at plan time. | `map(string)` | `{}` | no |
| <a name="input_description"></a> [description](#input\_description) | Description of the web ACL. | `string` | `"Managed by Terraform"` | no |
| <a name="input_log_only_non_allowed"></a> [log\_only\_non\_allowed](#input\_log\_only\_non\_allowed) | Only log requests that a rule counted or blocked, dropping plain ALLOW requests to cut log volume. | `bool` | `false` | no |
| <a name="input_logging_destination_arn"></a> [logging\_destination\_arn](#input\_logging\_destination\_arn) | ARN of the WAF log destination: normally the central S3 bucket in MediavineMonitoring (see the waf-log-bucket module), e.g. arn:aws:s3:::aws-waf-logs-<name>. A CloudWatch log group or Firehose stream in this account also works. The name must start with aws-waf-logs-. Required unless logging\_enabled is false. | `string` | `null` | no |
| <a name="input_logging_enabled"></a> [logging\_enabled](#input\_logging\_enabled) | Send WAF logs to logging\_destination\_arn. Every web ACL should log (SRE-3543); set false only for throwaway testing. | `bool` | `true` | no |
| <a name="input_managed_rule_groups"></a> [managed\_rule\_groups](#input\_managed\_rule\_groups) | AWS managed rule groups to add. Each entry:<br/>  name                  - rule group name, e.g. AWSManagedRulesCommonRuleSet<br/>  priority              - rule priority (lower runs first; must be unique across the web ACL)<br/>  vendor\_name           - defaults to AWS<br/>  version               - pin a rule group version; null uses the default version<br/>  mode                  - count or block; null uses var.mode<br/>  rules\_to\_count        - rule names inside the group to force to COUNT (e.g. SizeRestrictions\_BODY) even when the group blocks | <pre>list(object({<br/>    name           = string<br/>    priority       = number<br/>    vendor_name    = optional(string, "AWS")<br/>    version        = optional(string)<br/>    mode           = optional(string)<br/>    rules_to_count = optional(list(string), [])<br/>  }))</pre> | <pre>[<br/>  {<br/>    "name": "AWSManagedRulesAmazonIpReputationList",<br/>    "priority": 10<br/>  },<br/>  {<br/>    "name": "AWSManagedRulesCommonRuleSet",<br/>    "priority": 20<br/>  },<br/>  {<br/>    "name": "AWSManagedRulesKnownBadInputsRuleSet",<br/>    "priority": 30<br/>  }<br/>]</pre> | no |
| <a name="input_mode"></a> [mode](#input\_mode) | Default action for every rule in the web ACL: count (observe only) or block. Start new web ACLs in count for about a week, review the logs, then switch to block. Individual rules can override this with their own mode. | `string` | `"count"` | no |
| <a name="input_name"></a> [name](#input\_name) | Name of the web ACL. Also used as the CloudWatch metric name prefix. | `string` | n/a | yes |
| <a name="input_origin_lock_exempt_paths"></a> [origin\_lock\_exempt\_paths](#input\_origin\_lock\_exempt\_paths) | URI paths that skip the origin lock (allowed\_source\_cidrs and required\_header\_name), for callers that reach the origin directly, such as webhooks and uptime monitors. Exact, case-sensitive match on the path without the query string. Every other rule still applies to them. | `list(string)` | `[]` | no |
| <a name="input_origin_lock_mode"></a> [origin\_lock\_mode](#input\_origin\_lock\_mode) | Action for the origin lock rules (allowed\_source\_cidrs and required\_header\_name): count or block. Null uses var.mode. | `string` | `null` | no |
| <a name="input_rate_limit_rules"></a> [rate\_limit\_rules](#input\_rate\_limit\_rules) | Rate-based rules, aggregated per client IP. Each entry:<br/>  name                 - rule name<br/>  priority             - rule priority (must be unique across the web ACL)<br/>  limit                - max requests per IP in the evaluation window (minimum 10)<br/>  evaluation\_window\_sec - 60, 120, 300 or 600<br/>  uri\_path\_starts\_with - only count requests whose path starts with this (e.g. /login); null counts all requests<br/>  mode                 - count or block; null uses var.mode | <pre>list(object({<br/>    name                  = string<br/>    priority              = number<br/>    limit                 = number<br/>    evaluation_window_sec = optional(number, 300)<br/>    uri_path_starts_with  = optional(string)<br/>    mode                  = optional(string)<br/>  }))</pre> | <pre>[<br/>  {<br/>    "limit": 2000,<br/>    "name": "rate-limit-per-ip",<br/>    "priority": 1<br/>  }<br/>]</pre> | no |
| <a name="input_redacted_headers"></a> [redacted\_headers](#input\_redacted\_headers) | Header names to redact from WAF logs. required\_header\_name, if set, is always redacted. | `list(string)` | <pre>[<br/>  "authorization",<br/>  "cookie"<br/>]</pre> | no |
| <a name="input_required_header_name"></a> [required\_header\_name](#input\_required\_header\_name) | Optional name of a shared-secret header the CDN adds to origin requests (e.g. x-origin-verify). When set with required\_header\_value, requests without the exact value are counted or blocked (per var.origin\_lock\_mode), except on origin\_lock\_exempt\_paths, so the origin only serves traffic that came through the CDN. Runs at priority 0 and is always redacted from logs. | `string` | `null` | no |
| <a name="input_required_header_value"></a> [required\_header\_value](#input\_required\_header\_value) | Secret value expected in required\_header\_name. | `string` | `null` | no |
| <a name="input_scope"></a> [scope](#input\_scope) | REGIONAL (ALB, API Gateway REST, AppSync, Cognito, App Runner, Verified Access) or CLOUDFRONT. CLOUDFRONT web ACLs must be created with a us-east-1 provider and are attached on the distribution (web\_acl\_id), not by this module. | `string` | `"REGIONAL"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to every resource. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_web_acl_arn"></a> [web\_acl\_arn](#output\_web\_acl\_arn) | ARN of the web ACL. For CLOUDFRONT scope, pass this to the distribution's web\_acl\_id. |
| <a name="output_web_acl_capacity"></a> [web\_acl\_capacity](#output\_web\_acl\_capacity) | Web ACL capacity units (WCUs) in use. The default limit is 1500. |
| <a name="output_web_acl_id"></a> [web\_acl\_id](#output\_web\_acl\_id) | ID of the web ACL |
| <a name="output_web_acl_name"></a> [web\_acl\_name](#output\_web\_acl\_name) | Name of the web ACL |
<!-- END_TF_DOCS -->
