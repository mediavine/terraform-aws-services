variable "bucket_name" {
  description = "Name of the central WAF log bucket. WAF only delivers to buckets whose name starts with aws-waf-logs-."
  type        = string

  validation {
    condition     = startswith(var.bucket_name, "aws-waf-logs-")
    error_message = "bucket_name must start with aws-waf-logs-."
  }
}

variable "source_account_ids" {
  description = "AWS account IDs whose web ACLs may deliver logs to this bucket. Each account writes under AWSLogs/<account-id>/WAFLogs/."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for id in var.source_account_ids : can(regex("^[0-9]{12}$", id))])
    error_message = "source_account_ids must be 12-digit AWS account IDs."
  }
}

variable "source_organization_id" {
  description = "Optional AWS Organizations ID (o-xxxxxxxxxx). When set, any account in the organization may deliver WAF logs, so new accounts don't need a policy change."
  type        = string
  default     = null
}

variable "kms_key_arn" {
  description = "Optional customer managed KMS key for SSE-KMS. Its key policy must let delivery.logs.amazonaws.com use kms:GenerateDataKey and kms:Decrypt. Null uses SSE-S3."
  type        = string
  default     = null
}

variable "log_retention_days" {
  description = "Days to keep WAF logs before they expire."
  type        = number
  default     = 365
}

variable "transition_to_ia_days" {
  description = "Days before logs move to S3 Standard-IA. Null disables the transition."
  type        = number
  default     = 30
}

variable "access_log_bucket" {
  description = "Optional bucket that receives S3 server access logs for this bucket."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
