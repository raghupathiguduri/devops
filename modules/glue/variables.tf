variable "glue_jobs" {
  description = "Map of Glue job configurations"
  type = map(object({
    name              = string
    role_arn          = string
    script_location   = string
    description       = optional(string)
    command_name      = optional(string, "glueetl")
    worker_type       = optional(string, "G.1X")
    number_of_workers = optional(number, 2)
    tags              = optional(map(string), {})
  }))
}

variable "tags" {
  description = "Default tags to apply to all resources"
  type        = map(string)
  default     = {}
}