variable "bucket_name" {
  description = "Globally unique bucket name starting with aws-waf-logs-"
  type        = string
  default     = "aws-waf-logs-mediavine-central"
}

variable "organization_id" {
  description = "AWS Organizations ID whose accounts may deliver WAF logs"
  type        = string
  default     = "o-q3q3ramdnd"
}
