variable "waf_log_bucket_arn" {
  description = "ARN of the central WAF log bucket in MediavineMonitoring (output bucket_arn of the waf-log-bucket module)"
  type        = string
}

variable "alb_arn" {
  description = "ARN of a public ALB to protect"
  type        = string
}

variable "cdn_origin_alb_arn" {
  description = "ARN of an ALB that sits behind a CDN"
  type        = string
}

variable "fastly_origin_alb_arn" {
  description = "ARN of an ALB that sits behind Fastly"
  type        = string
}

variable "origin_verify_secret" {
  description = "Shared secret the CDN sends in x-origin-verify"
  type        = string
  sensitive   = true
}
