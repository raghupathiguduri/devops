######################
# Secrets Manager Resources
######################

resource "aws_secretsmanager_secret" "secret" {
  for_each = var.secrets_configs

  name            = each.value.name
  description     = each.value.description
  # Use lookup to make kms_key_id truly optional
  kms_key_id      = lookup(each.value, "kms_key_id", null) 
  
  tags = merge(
    var.default_tags,
    each.value.tags
  )
}

# Optional: To set an initial value for the secret
resource "aws_secretsmanager_secret_version" "secret_initial_value" {
  # Only create a version if 'initial_secret_value' is provided
  for_each = {
    for k, v in aws_secretsmanager_secret.secret : k => v
    if lookup(var.secrets_configs[k], "initial_secret_value", "") != ""
  }

  secret_id     = each.value.id
  secret_string = var.secrets_configs[each.key].initial_secret_value
}
