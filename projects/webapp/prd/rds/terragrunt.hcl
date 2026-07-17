# =============================================================================
# RDS — prd
# =============================================================================

include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  project   = read_terragrunt_config(find_in_parent_folders("terragrunt.hcl"))
  standards = read_terragrunt_config(find_in_parent_folders("standards.hcl"))

  env_tier = "prd"
  component = "rds"

  # e.g. webapp-prd-rds
  name_prefix = format(
    local.standards.locals.naming.pattern,
    local.project.locals.project_name,
    local.env_tier,
    local.component,
  )

  env_defaults = local.standards.locals.env_defaults[local.env_tier]
  allowed_skus = local.standards.locals.rds_allowed_skus[local.env_tier]
}

dependency "vpc" {
  config_path = "../vpc"
}

terraform {
  source = "../../../../modules//rds"
}

inputs = {
  name_prefix = local.name_prefix
  vpc_id      = dependency.vpc.outputs.vpc_id
  private_subnet_ids = dependency.vpc.outputs.private_subnet_ids

  allowed_instance_classes = local.allowed_skus

  # Production: Multi-AZ, 14-day backups, final snapshot on destroy.
  engine                = "postgres"
  engine_version        = "15.4"
  instance_class        = "db.t3.medium"
  allocated_storage     = 100
  max_allocated_storage = 500
  username              = "webapp"
  password              = "prd-change-me-please"
  port                  = 5432
  allowed_cidrs         = ["10.30.0.0/16"]
  backup_retention_period = local.env_defaults.backup_retention
  multi_az              = local.env_defaults.multi_az
  skip_final_snapshot   = local.env_defaults.skip_final_snapshot

  tags = merge(local.project.locals.tags, {
    Environment = local.env_tier
  })
}
