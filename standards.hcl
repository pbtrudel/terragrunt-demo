# =============================================================================
# CENTRAL STANDARDS — consumed by ALL projects and environments.
# Include via: read_terragrunt_config(find_in_parent_folders("standards.hcl"))
# =============================================================================

locals {

  # ---------------------------------------------------------------------------
  # NAMING CONVENTION
  # ---------------------------------------------------------------------------
  # Every resource name follows: <project>-<environment>-<component>[-<suffix>]
  # Examples: webapp-dev-vpc, webapp-dev-ec2-1, webapp-prd-rds
  #
  # To generate a name_prefix for any component:
  #   format(local.naming.pattern, project, environment, component)
  #
  naming = {
    # Standard patterns
    pattern             = "%s-%s-%s"    # project-env-component
    pattern_with_suffix = "%s-%s-%s-%s" # project-env-component-suffix

    # Tag key conventions — source of truth is tags.hcl (tag_keys).
    tag_keys = {
      project     = "Project"
      environment = "Environment"
      component   = "Component"
      managed_by  = "ManagedBy"
      role        = "Role"
      cost_center = "CostCenter"
    }

    # Standard tag values
    managed_by = "terragrunt"
  }

  # ---------------------------------------------------------------------------
  # VM ROLES — server purpose definitions.
  # Environment configs reference these to construct ingress rules without
  # hardcoding port lists per environment.
  # ---------------------------------------------------------------------------
  roles = {

    # Web server: internet-facing, HTTP/HTTPS
    web = {
      description      = "Web server"
      ingress_ports    = [80, 443]
      ingress_protocol = "tcp"
      ingress_cidrs    = ["0.0.0.0/0"] # overridable per env
      allow_ssh        = true
    }

    # API server: HTTP only, internal or load-balanced
    api = {
      description      = "API server"
      ingress_ports    = [8080]
      ingress_protocol = "tcp"
      ingress_cidrs    = [] # expected to be set per environment
      allow_ssh        = true
    }

    # Worker / background job: no external ingress
    worker = {
      description      = "Background worker"
      ingress_ports    = []
      ingress_protocol = "tcp"
      ingress_cidrs    = []
      allow_ssh        = true
    }

    # Bastion: SSH-only access
    bastion = {
      description      = "Bastion host"
      ingress_ports    = [22]
      ingress_protocol = "tcp"
      ingress_cidrs    = [] # locked down per environment
      allow_ssh        = true
    }
  }

  # ---------------------------------------------------------------------------
  # ALLOWED VM SKUS (EC2) — per environment tier.
  # Projects must use instance types from these lists.
  # ---------------------------------------------------------------------------
  ec2_allowed_skus = {
    dev = ["t3.micro", "t3.small", "t3.medium", "t4g.micro", "t4g.small"]
    stg = ["t3.small", "t3.medium", "t3.large", "t4g.small", "t4g.medium", "m5.large"]
    prd = ["t3.medium", "t3.large", "m5.large", "m5.xlarge", "c5.large", "c5.xlarge", "r5.large"]
  }

  # ---------------------------------------------------------------------------
  # ALLOWED VM SKUS (RDS) — per environment tier.
  # ---------------------------------------------------------------------------
  rds_allowed_skus = {
    dev = ["db.t3.micro", "db.t3.small", "db.t4g.micro"]
    stg = ["db.t3.small", "db.t3.medium", "db.t4g.small", "db.t4g.medium"]
    prd = ["db.t3.medium", "db.t3.large", "db.r5.large", "db.r5.xlarge"]
  }

  # ---------------------------------------------------------------------------
  # ENVIRONMENT TIER SHORTCUTS — common defaults per tier.
  # Usage: lookup(local.env_defaults, "dev", {})
  # ---------------------------------------------------------------------------
  env_defaults = {
    dev = {
      env_name            = "dev"
      backup_retention    = 1
      multi_az            = false
      skip_final_snapshot = true
      min_size            = 1
      max_size            = 2
      default_instance    = "t3.micro"
    }
    stg = {
      env_name            = "stg"
      backup_retention    = 7
      multi_az            = false
      skip_final_snapshot = true
      min_size            = 2
      max_size            = 4
      default_instance    = "t3.small"
    }
    prd = {
      env_name            = "prd"
      backup_retention    = 14
      multi_az            = true
      skip_final_snapshot = false
      min_size            = 3
      max_size            = 6
      default_instance    = "t3.medium"
    }
  }
}
