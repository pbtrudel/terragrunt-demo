# =============================================================================
# RDS — dev
# =============================================================================

include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  # Read project-level config for project name and base tags.
  project   = read_terragrunt_config(find_in_parent_folders("terragrunt.hcl"))
  # Read central standards for naming, RDS SKU allow-lists, and env defaults.
  standards = read_terragrunt_config(find_in_parent_folders("standards.hcl"))

  env_tier = "dev"
  component = "rds"

  # e.g. webapp-dev-rds
  name_prefix = format(
    local.standards.locals.naming.pattern,
    local.project.locals.project_name,
    local.env_tier,
    local.component,
  )

  # Tier-specific defaults (backup retention, Multi-AZ, final snapshot policy).
  env_defaults = local.standards.locals.env_defaults[local.env_tier]

  # Restrict instance classes to the dev allow-list from standards.
  allowed_skus = local.standards.locals.rds_allowed_skus[local.env_tier]
}

# RDS deploys into the private subnets created by the sibling vpc component.
dependency "vpc" {
  config_path = "../vpc"
}

terraform {
  source = "../../../../modules//rds"
}

inputs = {
  name_prefix = local.name_prefix

  # Network wiring from the VPC dependency (private subnets only).
  vpc_id             = dependency.vpc.outputs.vpc_id
  private_subnet_ids = dependency.vpc.outputs.private_subnet_ids

  # SKU compliance — the module validates instance_class at plan time.
  allowed_instance_classes = local.allowed_skus

  # Dev: smallest Postgres, no Multi-AZ, skip final snapshot for easy cleanup.
  engine                = "postgres"
  engine_version        = "15.4"
  instance_class        = "db.t3.micro"
  allocated_storage     = 20
  max_allocated_storage = 100
  username              = "webapp"
  password              = "dev-change-me-please"
  port                  = 5432
  allowed_cidrs         = ["10.10.0.0/16"]
  backup_retention_period = local.env_defaults.backup_retention
  multi_az              = local.env_defaults.multi_az
  skip_final_snapshot   = local.env_defaults.skip_final_snapshot

  tags = merge(local.project.locals.tags, {
    Environment = local.env_tier
  })
}
