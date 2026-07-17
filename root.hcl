# =============================================================================
# ROOT TERRAGRUNT CONFIG — shared by ALL projects and environments.
# Defines provider and remote state.
# Path from a live config: projects/webapp/dev/vpc -> repo root.
# =============================================================================

# Generate a provider.tf snippet in each environment directory that includes
# this file. Region is driven from the central region config.
generate "provider" {
  path      = "provider.tf"          # file written alongside the env's terragrunt.hcl
  if_exists = "overwrite_terragrunt" # re-generate on every run so config stays fresh
  contents  = <<EOF
provider "aws" {
  region = "${read_terragrunt_config(find_in_parent_folders("region.hcl")).locals.region}"
}
EOF
}

# S3 remote state with DynamoDB locking. State key is derived from the
# environment-relative path so each component gets its own state file.
# Example: projects/webapp/dev/vpc -> terraform.tfstate under that prefix.
remote_state {
  backend = "s3"
  config = {
    bucket         = "terragrunt-demo-000000000000-tfstate"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = read_terragrunt_config(find_in_parent_folders("region.hcl")).locals.region
    encrypt        = true
    dynamodb_table = "terragrunt-demo-tfstate-lock"
  }
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}

# -----------------------------------------------------------------------------
# TAG COMPLIANCE
# Inject the ManagedBy tag centrally so every component inherits it without
# repetition. Environment configs can override it via their own tags input
# (child inputs take precedence over this parent input merge).
# Required-tag enforcement lives in each module's variables.tf validation.
# -----------------------------------------------------------------------------
locals {
  _tag_rules = read_terragrunt_config(find_in_parent_folders("tags.hcl")).locals
}

inputs = merge(
  try(local.inputs, {}),
  {
    tags = merge(
      {
        (_tag_rules.tag_keys.managed_by) = _tag_rules.managed_by_value
      },
      try(local.inputs.tags, {}),
    )
  },
)
