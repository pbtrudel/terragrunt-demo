include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  project      = read_terragrunt_config(find_in_parent_folders("terragrunt.hcl"))
  standards    = read_terragrunt_config(find_in_parent_folders("standards.hcl"))
  env_tier     = "dev"
  component    = "s3"
  name_prefix  = format(local.standards.locals.naming.pattern, local.project.locals.project_name, local.env_tier, local.component)
  env_defaults = local.standards.locals.env_defaults[local.env_tier]
}

terraform {
  source = "../../../../modules//s3"
}

inputs = {
  name_prefix         = local.name_prefix
  bucket_name         = "assets"
  enable_versioning   = false
  block_public_access = true
  tags = merge(local.project.locals.tags, {
    Environment = local.env_tier
  })
}
