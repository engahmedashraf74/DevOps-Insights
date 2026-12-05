terraform {
  backend "s3" {
    bucket = "online-boutique-terraform-state-ahmed-2026"
    key    = "online-boutique/terraform.tfstate"
    region = "eu-central-1"
  }
}
