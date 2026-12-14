output "alb_web_acl_arn" {
  description = "ARN of the ALB web ACL"
  value       = module.waf_alb.web_acl_arn
}

output "cloudfront_web_acl_arn" {
  description = "ARN of the CloudFront web ACL"
  value       = module.waf_cloudfront.web_acl_arn
}
