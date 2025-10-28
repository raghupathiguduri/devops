########################################
# Local Maps to Flatten Resources/Methods
########################################
locals {
  # Flattens all custom origins across all distributions for dynamic block usage
  all_custom_origins = merge([
    for cdn_key, cdn in var.cdn_distributions : {
      for origin_key, origin in lookup(cdn, "origins", {}) :
      "${cdn_key}-${origin_key}" => {
        cdn_key    = cdn_key
        origin_key = origin_key
        config     = origin
      }
      # The 'if' condition applies to the innermost comprehension
      if lookup(origin, "type", "S3") == "CUSTOM"
    }
  ]...)
}

########################################
# 1. CloudFront Distribution
########################################
resource "aws_cloudfront_distribution" "cdn" {
  for_each = var.cdn_distributions

  enabled         = true
  is_ipv6_enabled = lookup(each.value, "is_ipv6_enabled", true)
  comment         = each.value.comment

  # ---------- ORIGINS ----------
  dynamic "origin" {
    for_each = each.value.origins
    content {
      domain_name = lookup(origin.value, "type", "S3") == "S3" ? (
        lookup(origin.value, "s3_bucket_key", null) != null ? 
          var.s3_bucket_outputs[origin.value.s3_bucket_key].bucket_regional_domain_name :
          origin.value.domain_name
      ) : (
        origin.value.domain_name
      )
      
      origin_id = origin.key

      dynamic "s3_origin_config" {
        for_each = lookup(origin.value, "type", "S3") == "S3" ? [1] : []
        content {
          origin_access_identity = lookup(origin.value, "origin_access_identity", "")  
        }
      }

      dynamic "custom_origin_config" {
        for_each = lookup(origin.value, "type", "S3") == "CUSTOM" ? [1] : []
        content {
          http_port              = lookup(origin.value.custom_origin_config, "http_port", 80)
          https_port             = lookup(origin.value.custom_origin_config, "https_port", 443)
          origin_protocol_policy = origin.value.custom_origin_config.origin_protocol_policy
          origin_ssl_protocols   = origin.value.custom_origin_config.origin_ssl_protocols
        }
      }
    }
  }

  default_root_object = each.value.default_root_object

  # ---------- DEFAULT CACHE BEHAVIOR ----------
  default_cache_behavior {
    target_origin_id       = each.value.default_cache_behavior.target_origin_id
    viewer_protocol_policy = each.value.default_cache_behavior.viewer_protocol_policy

    allowed_methods = each.value.default_cache_behavior.allowed_methods
    cached_methods  = each.value.default_cache_behavior.cached_methods

    dynamic "forwarded_values" {
      for_each = [each.value.default_cache_behavior.forwarded_values]
      content {
        query_string = forwarded_values.value.query_string
        dynamic "cookies" {
          for_each = [forwarded_values.value.cookies]
          content {
            forward = cookies.value.forward
          }
        }
      }
    }

    cache_policy_id          = lookup(each.value.default_cache_behavior, "cache_policy_id", null)
    origin_request_policy_id = lookup(each.value.default_cache_behavior, "origin_request_policy_id", null)

    min_ttl     = lookup(each.value.default_cache_behavior, "min_ttl", null)
    max_ttl     = lookup(each.value.default_cache_behavior, "max_ttl", null)
    default_ttl = lookup(each.value.default_cache_behavior, "default_ttl", null)
  }
  
  # ---------- ORDERED CACHE BEHAVIORS ----------
  dynamic "ordered_cache_behavior" {
    for_each = lookup(each.value, "ordered_cache_behaviors", [])
    content {
      path_pattern           = ordered_cache_behavior.value.path_pattern
      target_origin_id       = ordered_cache_behavior.value.target_origin_id
      viewer_protocol_policy = ordered_cache_behavior.value.viewer_protocol_policy

      allowed_methods = ordered_cache_behavior.value.allowed_methods
      cached_methods  = ordered_cache_behavior.value.cached_methods

      dynamic "forwarded_values" {
        for_each = [ordered_cache_behavior.value.forwarded_values]
        content {
          query_string = forwarded_values.value.query_string
          dynamic "cookies" {
            for_each = [forwarded_values.value.cookies]
            content {
              forward = cookies.value.forward
            }
          }
        }
      }
      
      cache_policy_id          = lookup(ordered_cache_behavior.value, "cache_policy_id", null)
      origin_request_policy_id = lookup(ordered_cache_behavior.value, "origin_request_policy_id", null)
    }
  }

  # ---------- CUSTOM ERROR RESPONSES ----------
  dynamic "custom_error_response" {
    for_each = lookup(each.value, "custom_error_responses", [])
    content {
      error_code            = custom_error_response.value.error_code
      response_page_path    = custom_error_response.value.response_page_path
      response_code         = custom_error_response.value.response_code
      error_caching_min_ttl = custom_error_response.value.error_caching_min_ttl
    }
  }
  
  price_class = lookup(each.value, "price_class", "PriceClass_100")

  # ---------- VIEWER CERTIFICATE ----------
  viewer_certificate {
    acm_certificate_arn            = lookup(each.value, "acm_certificate_arn", null)
    ssl_support_method             = lookup(each.value, "ssl_support_method", "sni-only")
    minimum_protocol_version       = lookup(each.value, "minimum_protocol_version", "TLSv1.2_2019")
    cloudfront_default_certificate = lookup(each.value, "acm_certificate_arn", null) == null
  }

  restrictions {
    geo_restriction {
      restriction_type = lookup(each.value, "geo_restriction_type", "none")
      locations        = lookup(each.value, "geo_restriction_locations", [])
    }
  }

  tags = merge(
    var.default_tags,
    each.value.tags
  )
}