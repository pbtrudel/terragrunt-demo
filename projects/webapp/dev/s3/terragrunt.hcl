# =============================================================================
# S3 — dev
# =============================================================================

include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  # Read project-level config for project name and base tags.
  project   = read_terragrunt_config(find_in_parent_folders("terragrunt.hcl"))
  # Read central standards for naming and env defaults.
  standards = read_terragrunt_config(find_in_parent_folders("standards.hcl"))

  env_tier = "dev"
  component = "s3"

  # e.g. webapp-dev-s3
  name_prefix = format(
    local.standards.locals.naming.pattern,
    local.project.locals.project_name,
    local.env_tier,
    local.component,
  )

  # S3 isn't as sensitive to tier sizing, but pulling env_defaults keeps
  # the pattern consistent across components.
  env_defaults = local.standards.locals.env_defaults[local.env_tier]
}

terraform {
  source = "../../../../modules//s3"
}

inputs = {
  name_prefix = local.name_prefix
  bucket_name = "assets"  # final name: webapp-dev-s3-assets-<account_id>

  # Dev: versioning off to save on storage costs; public access blocked.
  enable_versioning   = false
  block_public_access = true

  tags = merge(local.project.locals.tags, {
    Environment = local.env_tier
  })
}
