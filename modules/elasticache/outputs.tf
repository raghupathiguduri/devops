output "primary_endpoint_addresses" {
  description = "Map of primary endpoint addresses for all Redis replication groups."
  value       = { for k, v in aws_elasticache_replication_group.cache : k => v.primary_endpoint_address }
}

output "replication_group_ids" {
  description = "Map of ElastiCache Replication Group IDs."
  value       = { for k, v in aws_elasticache_replication_group.cache : k => v.id }
}