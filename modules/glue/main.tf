resource "aws_glue_job" "this" {
  for_each = var.glue_jobs

  name         = each.value.name
  role_arn     = each.value.role_arn
  description  = each.value.description

  command {
    name            = each.value.command_name
    script_location = each.value.script_location
  }

  worker_type       = each.value.worker_type
  number_of_workers = each.value.number_of_workers

  tags = merge(var.tags, each.value.tags)
}
