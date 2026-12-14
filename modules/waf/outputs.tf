output "web_acl_arn" {
  description = "ARN of the web ACL. For CLOUDFRONT scope, pass this to the distribution's web_acl_id."
  value       = aws_wafv2_web_acl.this.arn
}

output "web_acl_id" {
  description = "ID of the web ACL"
  value       = aws_wafv2_web_acl.this.id
}

output "web_acl_name" {
  description = "Name of the web ACL"
  value       = aws_wafv2_web_acl.this.name
}

output "web_acl_capacity" {
  description = "Web ACL capacity units (WCUs) in use. The default limit is 1500."
  value       = aws_wafv2_web_acl.this.capacity
}
