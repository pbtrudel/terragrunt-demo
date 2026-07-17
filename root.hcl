# =============================================================================
# ROOT TERRAGRUNT CONFIG — shared by ALL projects and environments.
# Defines provider and remote state.
# Path from a live config: projects/webapp/dev/vpc -> repo root.
# =============================================================================

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region = "us-east-1"
}
EOF
}

remote_state {
  backend = "s3"
  config = {
    bucket         = "terragrunt-demo-000000000000-tfstate"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terragrunt-demo-tfstate-lock"
  }
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}
