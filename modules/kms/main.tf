######################
# KMS Key Resources
######################

resource "aws_kms_key" "keys" {
  for_each                    = var.kms_keys

  description                 = each.value.description
  key_usage                   = each.value.key_usage
  deletion_window_in_days     = each.value.deletion_window_in_days
  enable_key_rotation         = lookup(each.value, "enable_key_rotation", true) # Default to true if not specified
  policy                      = lookup(each.value, "policy", null)            # Allows custom policy if provided

  tags = merge(
    var.default_tags,
    each.value.tags
  )
}