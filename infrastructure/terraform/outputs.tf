output "vpc_id" {
  description = "ID of the VPC hosting the Online Boutique EKS cluster"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "eks_cluster_name" {
  description = "EKS cluster name; resource name prefix is retained for existing Terraform state"
  value       = aws_eks_cluster.main.name
}

output "eks_cluster_region" {
  description = "AWS Region of the EKS cluster"
  value       = "eu-central-1"
}

output "eks_node_group_name" {
  description = "EKS managed node group name"
  value       = aws_eks_node_group.main.node_group_name
}
