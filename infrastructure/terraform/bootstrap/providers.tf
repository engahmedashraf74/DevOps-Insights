provider "aws" {
  profile = "online-boutique"

  region = "eu-central-1"

  allowed_account_ids = [
    "661609780585"
  ]

  default_tags {
    tags = {
      Project     = "OnlineBoutique"
      Environment = "Development"
      ManagedBy   = "Terraform"
      Team        = "DevOps"
    }
  }
}
