######################
# Step Function (SFN) State Machine Resources
######################

resource "aws_sfn_state_machine" "step_functions" {
  for_each = var.step_functions

  name       = each.key # Using the map key as the resource name
  role_arn   = each.value.role_arn
  definition = each.value.definition
  
  # Type defaults to STANDARD if not explicitly set
  type       = lookup(each.value, "type", "STANDARD") 
  
  tags = merge(
    var.default_tags,
    each.value.tags
  )
}