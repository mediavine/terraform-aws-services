output "waf_log_bucket_arn" {
  description = "Pass to the waf module's logging_destination_arn"
  value       = module.waf_log_bucket.bucket_arn
}
