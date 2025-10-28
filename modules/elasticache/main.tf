########################################
# 1. ElastiCache Subnet Groups
########################################
resource "aws_elasticache_subnet_group" "cache_subnet" {
  for_each = var.elasticache_clusters

  name       = each.key # Use map key for a unique, descriptive name
  subnet_ids = each.value.subnet_ids
  
  tags = merge(
    var.default_tags,
    each.value.tags
  )
}

########################################
# 2. ElastiCache Replication Groups (Redis Clusters)
########################################
resource "aws_elasticache_replication_group" "cache" {
  for_each = var.elasticache_clusters

  replication_group_id          = each.key
  description                   = lookup(each.value, "description", "Redis cluster for ${each.key}")
  node_type                     = each.value.node_type
  num_cache_clusters            = each.value.num_cache_clusters
  port                          = lookup(each.value, "port", 6379)
  parameter_group_name          = each.value.parameter_group_name
  # Link to the subnet group created above using the same map key
  subnet_group_name             = aws_elasticache_subnet_group.cache_subnet[each.key].name 
  
  tags = merge(
    var.default_tags,
    each.value.tags
  )
}
