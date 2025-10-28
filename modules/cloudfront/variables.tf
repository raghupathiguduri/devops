variable "cdn_distributions" {
  description = "Map of CloudFront distribution configurations. Use a single key for one distribution."
  type = map(object({
    comment               = string
    stage_name            = string
    default_root_object   = string
    tags                  = map(string)
    
    # Optional Top-Level
    is_ipv6_enabled       = optional(bool, true)
    price_class           = optional(string, "PriceClass_100")
    acm_certificate_arn   = optional(string)
    ssl_support_method    = optional(string, "sni-only")
    
    geo_restriction_type      = optional(string, "none")
    geo_restriction_locations = optional(list(string), [])
    
    # ---------- ORIGINS (Allows multiple origins for one distribution) ----------
    origins = map(object({
      domain_name          = optional(string)
      s3_bucket_key        = optional(string)
      type                 = optional(string, "S3")
      origin_access_identity = optional(string) 
      custom_origin_config = optional(object({
        http_port              = optional(number, 80)
        https_port             = optional(number, 443)
        origin_protocol_policy = string # http-only, https-only, match-viewer
        origin_ssl_protocols   = list(string)
      }))
    }))

    # ---------- CACHE BEHAVIOR ----------
    default_cache_behavior = object({
      target_origin_id       = string
      viewer_protocol_policy = string # redirect-to-https, https-only, allow-all
      allowed_methods        = list(string)
      cached_methods         = list(string)
      
      forwarded_values = object({
        query_string = bool
        cookies = object({
          forward = string # none, whitelist, all
        })
      })
      
      cache_policy_id        = optional(string)
      origin_request_policy_id = optional(string)

      min_ttl                = optional(number)
      max_ttl                = optional(number)
      default_ttl            = optional(number)
    })
    
    # Optional: Other behaviors (e.g., /api/*)
    ordered_cache_behaviors = optional(list(object({
      path_pattern           = string
      target_origin_id       = string
      viewer_protocol_policy = string
      allowed_methods        = list(string)
      cached_methods         = list(string)

      forwarded_values = object({
        query_string = bool
        cookies = object({
          forward = string
        })
      })

      cache_policy_id        = optional(string)
      origin_request_policy_id = optional(string)
    })), [])

    # Optional: Error Pages
    custom_error_responses = optional(list(object({
      error_code            = number
      response_page_path    = string
      response_code         = number
      error_caching_min_ttl = number
    })), [])
  }))
}

variable "s3_bucket_outputs" {
  description = "Map of S3 bucket outputs from the S3 module"
  type = map(object({
    bucket_regional_domain_name = string
  }))
  default = {}
}

variable "default_tags" {
  description = "Common tags to apply to all CloudFront resources."
  type        = map(string)
}