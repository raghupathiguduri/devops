variable "cognito_pool_config" {
  description = "Configuration object for the single Cognito User Pool."
  type = object({
    name                     = string
    alias_attributes         = list(string)
    auto_verified_attributes = list(string)
    mfa_configuration        = string # OFF, ON, or OPTIONAL
    tags                     = map(string)
    
    device_configuration = optional(object({
      challenge_required_on_new_device      = bool
      device_only_remembered_on_user_prompt = bool
    }))

    account_recovery_mechanisms = list(object({
      name     = string # e.g., "verified_email"
      priority = number
    }))

    password_policy = object({
      minimum_length                   = number
      require_lowercase                = bool
      require_uppercase                = bool
      require_numbers                  = bool
      require_symbols                  = bool
      temporary_password_validity_days = number
    })

    admin_create_user_config = object({
      allow_admin_create_user_only = bool
      invite_message_template = object({
        email_message = string
        email_subject = string
      })
    })
    
    verification_message_template = object({
      default_email_option = string # e.g., "CONFIRM_WITH_CODE"
      email_subject        = string
    })

    schema_attributes = list(object({
      attribute_data_type = string # e.g., "String", "Number"
      name                = string
      required            = bool
    }))

    email_configuration = object({
      email_sending_account = string # e.g., "COGNITO_DEFAULT"
      from_email_address    = string
    })
    
    # Map of application clients for this specific pool
    app_clients = map(object({
      name                          = string
      generate_secret               = bool
      prevent_user_existence_errors = string # ENABLED or DISABLED
      explicit_auth_flows           = list(string)
      refresh_token_validity        = number
    }))
  })
}

variable "default_tags" {
  description = "Common tags to apply to all Cognito resources."
  type        = map(string)
}
