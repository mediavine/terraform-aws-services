variable "name" {
  description = "Name of the web ACL. Also used as the CloudWatch metric name prefix."
  type        = string
}

variable "description" {
  description = "Description of the web ACL."
  type        = string
  default     = "Managed by Terraform"
}

variable "scope" {
  description = "REGIONAL (ALB, API Gateway REST, AppSync, Cognito, App Runner, Verified Access) or CLOUDFRONT. CLOUDFRONT web ACLs must be created with a us-east-1 provider and are attached on the distribution (web_acl_id), not by this module."
  type        = string
  default     = "REGIONAL"

  validation {
    condition     = contains(["REGIONAL", "CLOUDFRONT"], var.scope)
    error_message = "scope must be REGIONAL or CLOUDFRONT."
  }
}

variable "mode" {
  description = "Default action for every rule in the web ACL: count (observe only) or block. Start new web ACLs in count for about a week, review the logs, then switch to block. Individual rules can override this with their own mode."
  type        = string
  default     = "count"

  validation {
    condition     = contains(["count", "block"], var.mode)
    error_message = "mode must be count or block."
  }
}

variable "managed_rule_groups" {
  description = <<-EOT
    AWS managed rule groups to add. Each entry:
      name                  - rule group name, e.g. AWSManagedRulesCommonRuleSet
      priority              - rule priority (lower runs first; must be unique across the web ACL)
      vendor_name           - defaults to AWS
      version               - pin a rule group version; null uses the default version
      mode                  - count or block; null uses var.mode
      rules_to_count        - rule names inside the group to force to COUNT (e.g. SizeRestrictions_BODY) even when the group blocks
  EOT
  type = list(object({
    name           = string
    priority       = number
    vendor_name    = optional(string, "AWS")
    version        = optional(string)
    mode           = optional(string)
    rules_to_count = optional(list(string), [])
  }))
  default = [
    { name = "AWSManagedRulesAmazonIpReputationList", priority = 10 },
    { name = "AWSManagedRulesCommonRuleSet", priority = 20 },
    { name = "AWSManagedRulesKnownBadInputsRuleSet", priority = 30 },
  ]

  validation {
    condition     = alltrue([for g in var.managed_rule_groups : g.mode == null || contains(["count", "block"], coalesce(g.mode, "count"))])
    error_message = "managed_rule_groups[*].mode must be count, block or null."
  }
}

variable "rate_limit_rules" {
  description = <<-EOT
    Rate-based rules, aggregated per client IP. Each entry:
      name                 - rule name
      priority             - rule priority (must be unique across the web ACL)
      limit                - max requests per IP in the evaluation window (minimum 10)
      evaluation_window_sec - 60, 120, 300 or 600
      uri_path_starts_with - only count requests whose path starts with this (e.g. /login); null counts all requests
      mode                 - count or block; null uses var.mode
  EOT
  type = list(object({
    name                  = string
    priority              = number
    limit                 = number
    evaluation_window_sec = optional(number, 300)
    uri_path_starts_with  = optional(string)
    mode                  = optional(string)
  }))
  default = [
    { name = "rate-limit-per-ip", priority = 1, limit = 2000 },
  ]

  validation {
    condition     = alltrue([for r in var.rate_limit_rules : r.limit >= 10 && contains([60, 120, 300, 600], r.evaluation_window_sec)])
    error_message = "rate_limit_rules[*].limit must be >= 10 and evaluation_window_sec one of 60, 120, 300, 600."
  }

  validation {
    condition     = alltrue([for r in var.rate_limit_rules : r.mode == null || contains(["count", "block"], coalesce(r.mode, "count"))])
    error_message = "rate_limit_rules[*].mode must be count, block or null."
  }
}

variable "required_header_name" {
  description = "Optional name of a shared-secret header the CDN adds to origin requests (e.g. x-origin-verify). When set with required_header_value, requests without the exact value are counted or blocked (per var.origin_lock_mode), except on origin_lock_exempt_paths, so the origin only serves traffic that came through the CDN. Runs at priority 0 and is always redacted from logs."
  type        = string
  default     = null
}

variable "required_header_value" {
  description = "Secret value expected in required_header_name."
  type        = string
  default     = null
  sensitive   = true
}

variable "allowed_source_cidrs" {
  description = "Optional source IP ranges (IPv4 and IPv6) allowed to reach the origin, normally the CDN's published ranges. Requests from any other source IP are counted or blocked (per var.origin_lock_mode), except on origin_lock_exempt_paths. Null turns the rule off. Must be known at plan time. A CDN's ranges are shared by all its customers, so required_header_name is the stronger lock."
  type        = list(string)
  default     = null

  validation {
    condition     = var.allowed_source_cidrs == null || try(length(var.allowed_source_cidrs) > 0, false)
    error_message = "allowed_source_cidrs must not be empty: an empty list would match every request. Use null to turn the rule off."
  }

  validation {
    condition     = alltrue([for c in coalesce(var.allowed_source_cidrs, []) : can(cidrhost(c, 0)) && !endswith(c, "/0")])
    error_message = "allowed_source_cidrs must be valid CIDR ranges. WAF doesn't accept /0."
  }
}

variable "allowed_source_rule_priority" {
  description = "Priority of the allowed_source_cidrs rule. Must be unique across the web ACL."
  type        = number
  default     = 5
}

variable "origin_lock_exempt_paths" {
  description = "URI paths that skip the origin lock (allowed_source_cidrs and required_header_name), for callers that reach the origin directly, such as webhooks and uptime monitors. Exact, case-sensitive match on the path without the query string. Every other rule still applies to them."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for p in var.origin_lock_exempt_paths : startswith(p, "/")])
    error_message = "origin_lock_exempt_paths must start with /."
  }
}

variable "origin_lock_mode" {
  description = "Action for the origin lock rules (allowed_source_cidrs and required_header_name): count or block. Null uses var.mode."
  type        = string
  default     = null

  validation {
    condition     = var.origin_lock_mode == null || contains(["count", "block"], coalesce(var.origin_lock_mode, "count"))
    error_message = "origin_lock_mode must be count, block or null."
  }
}

variable "associated_resource_arns" {
  description = "REGIONAL scope only. Map of a static key to the ARN of a resource to attach the web ACL to (ALB, API Gateway REST stage, AppSync API, Cognito user pool, App Runner service). Keys must be known at plan time."
  type        = map(string)
  default     = {}
}

variable "logging_destination_arn" {
  description = "ARN of the WAF log destination: normally the central S3 bucket in MediavineMonitoring (see the waf-log-bucket module), e.g. arn:aws:s3:::aws-waf-logs-<name>. A CloudWatch log group or Firehose stream in this account also works. The name must start with aws-waf-logs-. Required unless logging_enabled is false."
  type        = string
  default     = null

  validation {
    condition     = var.logging_destination_arn == null || can(regex("(:::|:log-group:|:deliverystream/)aws-waf-logs-", var.logging_destination_arn))
    error_message = "logging_destination_arn must be an S3 bucket, CloudWatch log group or Firehose stream ARN whose name starts with aws-waf-logs-."
  }
}

variable "logging_enabled" {
  description = "Send WAF logs to logging_destination_arn. Every web ACL should log (SRE-3543); set false only for throwaway testing."
  type        = bool
  default     = true
}

variable "redacted_headers" {
  description = "Header names to redact from WAF logs. required_header_name, if set, is always redacted."
  type        = list(string)
  default     = ["authorization", "cookie"]
}

variable "log_only_non_allowed" {
  description = "Only log requests that a rule counted or blocked, dropping plain ALLOW requests to cut log volume."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
