# ECR Repositories for Online Boutique

locals {
  ecr_services = toset([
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

resource "aws_ecr_repository" "services" {
  for_each = local.ecr_services

  name                 = "${var.project_name}-${each.value}"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name    = "${var.project_name}-${each.value}"
    Service = each.value
  }
}

output "ecr_repository_urls" {
  description = "ECR repository URLs for Online Boutique services"

  value = {
    for service, repository in aws_ecr_repository.services :
    service => repository.repository_url
  }
}