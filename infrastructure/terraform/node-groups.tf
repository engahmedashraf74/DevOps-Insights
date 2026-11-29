# ==========================================
# EKS Managed Node Group
# ==========================================

resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${local.name_prefix}-workers"
  node_role_arn   = aws_iam_role.eks_nodes.arn

  subnet_ids = [
    aws_subnet.private["eu-central-1a"].id,
    aws_subnet.private["eu-central-1b"].id
  ]

  # t3.medium provides 2 vCPU / 4 GiB RAM per node. Two nodes are a
  # practical starting point for the Online Boutique demo microservices.
  instance_types = [var.worker_instance_type]
  capacity_type  = "ON_DEMAND"
  disk_size      = 20

  scaling_config {
    desired_size = var.worker_desired_size
    min_size     = var.worker_min_size
    max_size     = var.worker_max_size
  }

  update_config {
    max_unavailable = 1
  }

  lifecycle {
    ignore_changes = [
      scaling_config[0].desired_size
    ]
  }

  tags = {
    Name        = "${local.name_prefix}-workers"
    Project     = "OnlineBoutique"
    Environment = "Development"
  }

  depends_on = [
    aws_eks_addon.vpc_cni,
    aws_eks_addon.kube_proxy
  ]
}
