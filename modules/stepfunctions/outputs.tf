output "state_machine_arns" {
  description = "Map of Step Function State Machine ARNs keyed by the configuration name."
  value       = { for name, sfn in aws_sfn_state_machine.step_functions : name => sfn.id }
}