provider "aws" {
  # Keep the existing profile/account so Terraform continues using the
  # previously configured AWS credentials and state.
  profile = "terraform-admin"
  region  = "eu-central-1"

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
