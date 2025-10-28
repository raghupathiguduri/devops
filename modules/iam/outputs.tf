output "role_arns" {
  value = { for r in aws_iam_role.roles : r.name => r.arn }
}
