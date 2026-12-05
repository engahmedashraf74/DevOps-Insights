# ECR Repositories for Online Boutique Microservices
locals {
  ecr_repositories = toset([
    "adservice",
    "cartservice",
    "checkoutservice",
    "currencyservice",
    "emailservice",
    "frontend",
    "loadgenerator",
    "paymentservice",
    "productcatalogservice",
    "recommendationservice",
    "shippingservice"
  ])
}

resource "aws_ecr_repository" "microservices" {
  for_each = local.ecr_repositories

  name                 = "online-boutique/${each.value}"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Project   = "Online Boutique"
    Service   = each.value
    ManagedBy = "Terraform"
  }
}