# =============================================================================
# VPC — dev
# =============================================================================

# Pull in the root provider + remote state config.
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  # Read project-level config for project name and base tags.
  project   = read_terragrunt_config(find_in_parent_folders("terragrunt.hcl"))
  # Read central standards for naming pattern and env defaults.
  standards = read_terragrunt_config(find_in_parent_folders("standards.hcl"))

  env_tier    = "dev"
  component   = "vpc"

  # e.g. webapp-dev-vpc
  name_prefix = format(
    local.standards.locals.naming.pattern,
    local.project.locals.project_name,
    local.env_tier,
    local.component,
  )
}

terraform {
  # The double-slash tells Terragrunt the sub-path after modules/.
  source = "../../../../modules//vpc"
}

inputs = {
  name_prefix = local.name_prefix

  # Dev gets a /16 VPC with one public and one private pair across 2 AZs.
  cidr_block           = "10.10.0.0/16"
  public_subnet_cidrs  = ["10.10.1.0/24", "10.10.2.0/24"]
  private_subnet_cidrs = ["10.10.10.0/24", "10.10.11.0/24"]
  availability_zones   = ["us-east-1a", "us-east-1b"]

  tags = merge(local.project.locals.tags, {
    Environment = local.env_tier
  })
}
