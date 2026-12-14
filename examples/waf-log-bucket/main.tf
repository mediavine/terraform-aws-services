# Deploy once, in the MediavineMonitoring account.

provider "aws" {
  region = "us-east-1"
}

module "waf_log_bucket" {
  source = "../../modules/waf-log-bucket"

  bucket_name = var.bucket_name

  # Any account in the Mediavine organization can deliver WAF logs,
  # so new accounts need no bucket policy change.
  source_organization_id = var.organization_id

  log_retention_days = 365

  tags = {
    Team = "SRE"
  }
}
