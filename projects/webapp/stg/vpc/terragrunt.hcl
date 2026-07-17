# =============================================================================
# VPC — stg
# =============================================================================

include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  project   = read_terragrunt_config(find_in_parent_folders("terragrunt.hcl"))
  standards = read_terragrunt_config(find_in_parent_folders("standards.hcl"))

  env_tier  = "stg"
  component = "vpc"

  # e.g. webapp-stg-vpc
  name_prefix = format(
    local.standards.locals.naming.pattern,
    local.project.locals.project_name,
    local.env_tier,
    local.component,
  )
}

terraform {
  source = "../../../../modules//vpc"
}

inputs = {
  name_prefix = local.name_prefix

  # Staging: same /16 size as dev, isolated CIDR (10.20.x.x).
  cidr_block           = "10.20.0.0/16"
  public_subnet_cidrs  = ["10.20.1.0/24", "10.20.2.0/24"]
  private_subnet_cidrs = ["10.20.10.0/24", "10.20.11.0/24"]
  availability_zones   = ["us-east-1a", "us-east-1b"]

  tags = merge(local.project.locals.tags, {
    Environment = local.env_tier
  })
}
