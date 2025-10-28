resource "aws_iam_role" "roles" {
  for_each = { for r in var.iam_roles : r.name => r }

  name               = each.value.name
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = each.value.principal }
    }]
  })
  tags = merge(var.default_tags, each.value.tags)
}

# Attach managed policies if provided
resource "aws_iam_role_policy_attachment" "managed" {
  for_each = { for r in var.iam_roles : r.name => r if length(r.managed_policy_arns) > 0 }

  role       = aws_iam_role.roles[each.key].name
  policy_arn = each.value.managed_policy_arns[0] # You can loop inside if multiple policies needed
}

# Create inline policies if provided
resource "aws_iam_role_policy" "inline" {
  for_each = { for r in var.iam_roles : r.name => r if length(r.inline_policies) > 0 }

  role   = aws_iam_role.roles[each.key].name
  name   = keys(each.value.inline_policies)[0]
  policy = values(each.value.inline_policies)[0]
}
