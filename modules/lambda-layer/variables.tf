variable "lambda_layers" {
  description = "Map of Lambda layer configurations"
  type = map(object({
    filename                 = string
    description              = string
    compatible_runtimes      = list(string)
    compatible_architectures = optional(list(string), ["x86_64"])
  }))
}

variable "tags" {
  description = "Tags to apply to Lambda layers"
  type        = map(string)
  default     = {}
}