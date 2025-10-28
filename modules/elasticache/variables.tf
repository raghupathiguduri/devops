variable "elasticache_clusters" {
  description = "Map of ElastiCache Replication Group (Redis Cluster) configurations."
  type = map(object({
    subnet_ids           = list(string)  # Subnets from the VPC module
    node_type            = string       # e.g., cache.t3.micro
    num_cache_clusters   = number       # Number of nodes (including primary)
    parameter_group_name = string       # e.g., default.redis6.x

    # Optional fields
    description          = optional(string)
    port                 = optional(number, 6379)
    tags                 = map(string)
  }))
}

variable "default_tags" {
  description = "Common tags to apply to all ElastiCache resources."
  type        = map(string)
}
