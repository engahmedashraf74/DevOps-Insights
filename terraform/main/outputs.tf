# VPC ID
output "vpc_id" {
  value = aws_vpc.main.id
}

# EKS Cluster Name
output "eks_cluster_name" {
  value = aws_eks_cluster.main.name
}

# EKS Cluster Endpoint
output "eks_cluster_endpoint" {
  value = aws_eks_cluster.main.endpoint
}

# ECR Repository URLs
output "ecr_repository_urls" {
  value = {
    for name, repository in aws_ecr_repository.microservices :
    name => repository.repository_url
  }
}

# Private Subnets
output "private_subnet_ids" {
  value = [
    aws_subnet.private_a.id,
    aws_subnet.private_b.id
  ]
}