/**
 * # waf
 *
 * AWS WAFv2 web ACL for public HTTP(S) endpoints (SRE-3890).
 *
 * - AWS managed rule groups (IP reputation, common, known bad inputs) by default
 * - Per-IP rate limiting
 * - A single `mode` switch: ship in `count`, review logs for about a week, then set `block`
 * - Optional origin lock, so an origin only serves its CDN: by source IP range, by
 *   shared-secret header, or both, with exact-path exemptions for direct callers
 * - Attaches to REGIONAL resources; CLOUDFRONT web ACLs are attached on the distribution
 * - Logging on by default, to the central aws-waf-logs- S3 bucket in MediavineMonitoring
 *   (created once with the waf-log-bucket module)
 */

locals {
  require_header    = var.required_header_name != null
  require_source_ip = var.allowed_source_cidrs != null
  origin_lock_mode  = coalesce(var.origin_lock_mode, var.mode)
  has_exempt_paths  = length(var.origin_lock_exempt_paths) > 0

  # WAF IP sets hold one address family each.
  allowed_source_cidrs = {
    IPV4 = [for c in coalesce(var.allowed_source_cidrs, []) : c if !can(regex(":", c))]
    IPV6 = [for c in coalesce(var.allowed_source_cidrs, []) : c if can(regex(":", c))]
  }

  priorities = concat(
    local.require_header ? [0] : [],
    local.require_source_ip ? [var.allowed_source_rule_priority] : [],
    [for r in var.rate_limit_rules : r.priority],
    [for g in var.managed_rule_groups : g.priority],
  )


  redacted_headers = distinct([
    for h in concat(var.redacted_headers, local.require_header ? [var.required_header_name] : []) : lower(h)
  ])
}

# Both families always exist while the lock is on, so the rule keeps the same shape
# whatever the list holds. An empty set matches nothing.
resource "aws_wafv2_ip_set" "allowed_source" {
  for_each = local.require_source_ip ? local.allowed_source_cidrs : {}

  name               = "${var.name}-allowed-${lower(each.key)}"
  description        = "Source ranges allowed to reach the origin (${each.key})"
  scope              = var.scope
  ip_address_version = each.key
  addresses          = each.value
  tags               = var.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_wafv2_web_acl" "this" {
  name        = var.name
  description = var.description
  scope       = var.scope
  tags        = var.tags

  default_action {
    allow {}
  }

  # Shared-secret header: anything that didn't come through the CDN.
  dynamic "rule" {
    for_each = local.require_header ? [1] : []
    content {
      name     = "require-origin-header"
      priority = 0

      action {
        dynamic "count" {
          for_each = local.origin_lock_mode == "count" ? [1] : []
          content {}
        }
        dynamic "block" {
          for_each = local.origin_lock_mode == "block" ? [1] : []
          content {}
        }
      }

      statement {
        dynamic "not_statement" {
          for_each = local.has_exempt_paths ? [] : [1]
          content {
            statement {
              byte_match_statement {
                positional_constraint = "EXACTLY"
                search_string         = var.required_header_value

                field_to_match {
                  single_header {
                    name = lower(var.required_header_name)
                  }
                }

                text_transformation {
                  priority = 0
                  type     = "NONE"
                }
              }
            }
          }
        }

        # Header missing or wrong AND the path isn't exempt.
        dynamic "and_statement" {
          for_each = local.has_exempt_paths ? [1] : []
          content {
            statement {
              not_statement {
                statement {
                  byte_match_statement {
                    positional_constraint = "EXACTLY"
                    search_string         = var.required_header_value

                    field_to_match {
                      single_header {
                        name = lower(var.required_header_name)
                      }
                    }

                    text_transformation {
                      priority = 0
                      type     = "NONE"
                    }
                  }
                }
              }
            }

            dynamic "statement" {
              for_each = var.origin_lock_exempt_paths
              content {
                not_statement {
                  statement {
                    byte_match_statement {
                      positional_constraint = "EXACTLY"
                      search_string         = statement.value

                      field_to_match {
                        uri_path {}
                      }

                      text_transformation {
                        priority = 0
                        type     = "NONE"
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${var.name}-require-origin-header"
        sampled_requests_enabled   = true
      }
    }
  }

  # Source IP lock: anything that didn't come from the allowed ranges.
  dynamic "rule" {
    for_each = local.require_source_ip ? [1] : []
    content {
      name     = "require-allowed-source-ip"
      priority = var.allowed_source_rule_priority

      action {
        dynamic "count" {
          for_each = local.origin_lock_mode == "count" ? [1] : []
          content {}
        }
        dynamic "block" {
          for_each = local.origin_lock_mode == "block" ? [1] : []
          content {}
        }
      }

      # In neither IP set AND the path isn't exempt.
      statement {
        and_statement {
          statement {
            not_statement {
              statement {
                ip_set_reference_statement {
                  arn = aws_wafv2_ip_set.allowed_source["IPV4"].arn
                }
              }
            }
          }
          statement {
            not_statement {
              statement {
                ip_set_reference_statement {
                  arn = aws_wafv2_ip_set.allowed_source["IPV6"].arn
                }
              }
            }
          }

          dynamic "statement" {
            for_each = var.origin_lock_exempt_paths
            content {
              not_statement {
                statement {
                  byte_match_statement {
                    positional_constraint = "EXACTLY"
                    search_string         = statement.value

                    field_to_match {
                      uri_path {}
                    }

                    text_transformation {
                      priority = 0
                      type     = "NONE"
                    }
                  }
                }
              }
            }
          }
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${var.name}-require-allowed-source-ip"
        sampled_requests_enabled   = true
      }
    }
  }

  dynamic "rule" {
    for_each = var.rate_limit_rules
    content {
      name     = rule.value.name
      priority = rule.value.priority

      action {
        dynamic "count" {
          for_each = coalesce(rule.value.mode, var.mode) == "count" ? [1] : []
          content {}
        }
        dynamic "block" {
          for_each = coalesce(rule.value.mode, var.mode) == "block" ? [1] : []
          content {}
        }
      }

      statement {
        rate_based_statement {
          limit                 = rule.value.limit
          evaluation_window_sec = rule.value.evaluation_window_sec
          aggregate_key_type    = "IP"

          dynamic "scope_down_statement" {
            for_each = rule.value.uri_path_starts_with == null ? [] : [rule.value.uri_path_starts_with]
            content {
              byte_match_statement {
                positional_constraint = "STARTS_WITH"
                search_string         = scope_down_statement.value

                field_to_match {
                  uri_path {}
                }

                text_transformation {
                  priority = 0
                  type     = "LOWERCASE"
                }
              }
            }
          }
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${var.name}-${rule.value.name}"
        sampled_requests_enabled   = true
      }
    }
  }

  dynamic "rule" {
    for_each = var.managed_rule_groups
    content {
      name     = "${rule.value.vendor_name}-${rule.value.name}"
      priority = rule.value.priority

      # Managed groups use override_action: none = the group's own actions (block), count = observe only.
      override_action {
        dynamic "count" {
          for_each = coalesce(rule.value.mode, var.mode) == "count" ? [1] : []
          content {}
        }
        dynamic "none" {
          for_each = coalesce(rule.value.mode, var.mode) == "block" ? [1] : []
          content {}
        }
      }

      statement {
        managed_rule_group_statement {
          name        = rule.value.name
          vendor_name = rule.value.vendor_name
          version     = rule.value.version

          dynamic "rule_action_override" {
            for_each = rule.value.rules_to_count
            content {
              name = rule_action_override.value
              action_to_use {
                count {}
              }
            }
          }
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${var.name}-${rule.value.name}"
        sampled_requests_enabled   = true
      }
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = var.name
    sampled_requests_enabled   = true
  }

  lifecycle {
    precondition {
      condition     = length(local.priorities) == length(distinct(local.priorities))
      error_message = "Rule priorities must be unique across rate_limit_rules, managed_rule_groups, the required header rule (priority 0) and allowed_source_rule_priority."
    }
    precondition {
      condition     = (var.required_header_name == null) == (var.required_header_value == null)
      error_message = "Set both required_header_name and required_header_value, or neither."
    }
    precondition {
      condition     = !local.has_exempt_paths || local.require_header || local.require_source_ip
      error_message = "origin_lock_exempt_paths has no effect without allowed_source_cidrs or required_header_name."
    }
    precondition {
      condition     = var.scope == "REGIONAL" || length(var.associated_resource_arns) == 0
      error_message = "associated_resource_arns is for REGIONAL scope only. Attach a CLOUDFRONT web ACL with web_acl_id on the distribution."
    }
    precondition {
      condition     = !var.logging_enabled || var.logging_destination_arn != null
      error_message = "Set logging_destination_arn (the central aws-waf-logs- bucket in MediavineMonitoring), or set logging_enabled = false."
    }
  }
}

resource "aws_wafv2_web_acl_association" "this" {
  for_each = var.scope == "REGIONAL" ? var.associated_resource_arns : {}

  resource_arn = each.value
  web_acl_arn  = aws_wafv2_web_acl.this.arn
}

resource "aws_wafv2_web_acl_logging_configuration" "this" {
  count = var.logging_enabled ? 1 : 0

  resource_arn            = aws_wafv2_web_acl.this.arn
  log_destination_configs = [var.logging_destination_arn]

  dynamic "redacted_fields" {
    for_each = local.redacted_headers
    content {
      single_header {
        name = redacted_fields.value
      }
    }
  }

  dynamic "logging_filter" {
    for_each = var.log_only_non_allowed ? [1] : []
    content {
      default_behavior = "DROP"

      filter {
        behavior    = "KEEP"
        requirement = "MEETS_ANY"

        condition {
          action_condition {
            action = "BLOCK"
          }
        }
        condition {
          action_condition {
            action = "COUNT"
          }
        }
      }
    }
  }
}
