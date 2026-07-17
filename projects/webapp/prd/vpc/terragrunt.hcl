# =============================================================================
# VPC — prd
# =============================================================================

include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  project   = read_terragrunt_config(find_in_parent_folders("terragrunt.hcl"))
  standards = read_terragrunt_config(find_in_parent_folders("standards.hcl"))

  env_tier  = "prd"
  component = "vpc"

  # e.g. webapp-prd-vpc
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

  # Production: three subnets across three AZs for full HA.
  cidr_block           = "10.30.0.0/16"
  public_subnet_cidrs  = ["10.30.1.0/24", "10.30.2.0/24", "10.30.3.0/24"]
  private_subnet_cidrs = ["10.30.10.0/24", "10.30.11.0/24", "10.30.12.0/24"]
  availability_zones   = ["us-east-1a", "us-east-1b", "us-east-1c"]

  tags = merge(local.project.locals.tags, {
    Environment = local.env_tier
  })
}
