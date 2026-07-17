# =============================================================================
# PROJECT CONFIG — consumed by environment configs via read_terragrunt_config().
# NOT used as a direct include target — env configs include root.hcl instead.
# Provides project-level values (name, tags) that don't change across tiers.
# =============================================================================

locals {
  # Human-friendly project identifier used in naming and tagging.
  project_name = "webapp"

  # Base tags applied to every resource. Environment configs merge in
  # Environment-specific tags on top of these.
  tags = {
    Project   = local.project_name
    ManagedBy = "terragrunt"
  }
}
