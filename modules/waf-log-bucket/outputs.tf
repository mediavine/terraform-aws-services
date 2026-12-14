output "bucket_arn" {
  description = "ARN of the WAF log bucket. Pass to the waf module's logging_destination_arn in each source account."
  value       = aws_s3_bucket.this.arn
}

output "bucket_name" {
  description = "Name of the WAF log bucket"
  value       = aws_s3_bucket.this.id
}
