provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = "Ghost"
      ManagedBy = "Terraform"
      Owner     = "Aziza"
    }
  }
}