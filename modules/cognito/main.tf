########################################
# Cognito User Pool (Single Pool)
########################################
resource "aws_cognito_user_pool" "pool" {
  name                     = var.cognito_pool_config.name
  
  # Sign-in/Verification options
  alias_attributes         = var.cognito_pool_config.alias_attributes
  auto_verified_attributes = var.cognito_pool_config.auto_verified_attributes

  # MFA
  mfa_configuration = var.cognito_pool_config.mfa_configuration
  # Only include this block if MFA is ON or OPTIONAL
  dynamic "software_token_mfa_configuration" {
    for_each = var.cognito_pool_config.mfa_configuration == "ON" || var.cognito_pool_config.mfa_configuration == "OPTIONAL" ? [1] : []
    content {
      enabled = true
    }
  }

  # Device tracking (optional)
  dynamic "device_configuration" {
    for_each = var.cognito_pool_config.device_configuration != null ? [var.cognito_pool_config.device_configuration] : []
    content {
      challenge_required_on_new_device      = device_configuration.value.challenge_required_on_new_device
      device_only_remembered_on_user_prompt = device_configuration.value.device_only_remembered_on_user_prompt
    }
  }

  # Account recovery
  dynamic "account_recovery_setting" {
    for_each = [var.cognito_pool_config.account_recovery_mechanisms]
    content {
      dynamic "recovery_mechanism" {
        for_each = account_recovery_setting.value
        content {
          name     = recovery_mechanism.value.name
          priority = recovery_mechanism.value.priority
        }
      }
    }
  }

  # Password policy
  dynamic "password_policy" {
    for_each = [var.cognito_pool_config.password_policy]
    content {
      minimum_length                   = password_policy.value.minimum_length
      require_lowercase                = password_policy.value.require_lowercase
      require_uppercase                = password_policy.value.require_uppercase
      require_numbers                  = password_policy.value.require_numbers
      require_symbols                  = password_policy.value.require_symbols
      temporary_password_validity_days = password_policy.value.temporary_password_validity_days
    }
  }

  # Admin create user config
  dynamic "admin_create_user_config" {
    for_each = [var.cognito_pool_config.admin_create_user_config]
    content {
      allow_admin_create_user_only = admin_create_user_config.value.allow_admin_create_user_only
      dynamic "invite_message_template" {
        for_each = [admin_create_user_config.value.invite_message_template]
        content {
          email_message = invite_message_template.value.email_message
          email_subject = invite_message_template.value.email_subject
        }
      }
    }
  }

  # Verification message template
  dynamic "verification_message_template" {
    for_each = [var.cognito_pool_config.verification_message_template]
    content {
      default_email_option = verification_message_template.value.default_email_option
      email_subject        = verification_message_template.value.email_subject
    }
  }

  # Custom and standard attributes/schema
  dynamic "schema" {
    for_each = var.cognito_pool_config.schema_attributes
    content {
      attribute_data_type = schema.value.attribute_data_type
      name                = schema.value.name
      required            = schema.value.required
    }
  }

  # Email configuration
  dynamic "email_configuration" {
    for_each = [var.cognito_pool_config.email_configuration]
    content {
      email_sending_account = email_configuration.value.email_sending_account
      from_email_address    = email_configuration.value.from_email_address
    }
  }

  tags = merge(
    var.default_tags,
    var.cognito_pool_config.tags
  )
}


########################################
# Cognito User Pool App Clients
########################################
resource "aws_cognito_user_pool_client" "clients" {
  for_each = var.cognito_pool_config.app_clients

  name                          = each.value.name
  # Reference the single user pool created above
  user_pool_id                  = aws_cognito_user_pool.pool.id 
  
  generate_secret               = each.value.generate_secret
  prevent_user_existence_errors = each.value.prevent_user_existence_errors

  explicit_auth_flows           = each.value.explicit_auth_flows
  refresh_token_validity        = each.value.refresh_token_validity
}
