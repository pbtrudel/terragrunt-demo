# Project config for `webapp`.
# NOT used as an include target — env configs read this with
# read_terragrunt_config() for project-level locals (tags, project_name).
# The root.hcl provides provider + state.

locals {
  project_name = "webapp"
  tags = {
    Project   = local.project_name
    ManagedBy = "terragrunt"
  }
}
