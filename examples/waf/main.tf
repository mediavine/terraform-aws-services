# Example usage of the WAF module

provider "aws" {
  region = "us-east-1"
}

# CLOUDFRONT-scoped web ACLs must be created in us-east-1.
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

# 1. Public ALB that is not behind a CDN.
#    Ships in COUNT; flip mode to "block" after reviewing a week of logs.
module "waf_alb" {
  source = "../../modules/waf"

  name = "example-alb"

  logging_destination_arn = var.waf_log_bucket_arn
  mode                    = "count"

  associated_resource_arns = {
    alb = var.alb_arn
  }

  rate_limit_rules = [
    { name = "rate-limit-per-ip", priority = 1, limit = 2000 },
    { name = "rate-limit-login", priority = 2, limit = 100, uri_path_starts_with = "/login" },
  ]

  # Keep large uploads working while the rest of the common rule set blocks.
  managed_rule_groups = [
    { name = "AWSManagedRulesAmazonIpReputationList", priority = 10 },
    { name = "AWSManagedRulesCommonRuleSet", priority = 20, rules_to_count = ["SizeRestrictions_BODY"] },
    { name = "AWSManagedRulesKnownBadInputsRuleSet", priority = 30 },
  ]

  tags = {
    Team = "SRE"
  }
}

# 2. Origin behind a CDN: only serve requests carrying the CDN's shared-secret header.
module "waf_cdn_origin" {
  source = "../../modules/waf"

  name = "example-cdn-origin"

  logging_destination_arn = var.waf_log_bucket_arn
  mode                    = "count"

  associated_resource_arns = {
    alb = var.cdn_origin_alb_arn
  }

  required_header_name  = "x-origin-verify"
  required_header_value = var.origin_verify_secret
}

# 3. CloudFront distribution: create here, attach with web_acl_id on the distribution.
module "waf_cloudfront" {
  source = "../../modules/waf"
  providers = {
    aws = aws.us_east_1
  }

  name = "example-cloudfront"

  logging_destination_arn = var.waf_log_bucket_arn
  scope                   = "CLOUDFRONT"
  mode                    = "count"
}

# resource "aws_cloudfront_distribution" "example" {
#   web_acl_id = module.waf_cloudfront.web_acl_arn
#   ...
# }
