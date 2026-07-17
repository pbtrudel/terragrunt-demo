# Terragrunt Demo — Shared Modules + Central Standards + Per-Project Environments

A Terragrunt layout with **generic, reusable Terraform modules**, a **central
standards config** (naming, VM SKUs, server roles), and **projects** that call
the modules with their own `dev` / `stg` / `prd` configurations.

## Layout

```
terragrunt-demo/
├── root.hcl                 # Root: provider, S3 remote state
├── standards.hcl            # CENTRAL STANDARDS — naming, VM SKUs, roles, env defaults
├── modules/                 # Generic, reusable Terraform — env-agnostic
│   ├── vpc/                 # VPC + subnets + NAT + route tables
│   ├── ec2/                 # EC2 + SG with vm_role + allowed_instance_types validation
│   ├── s3/                  # S3 bucket + versioning + encryption
│   └── rds/                 # RDS + subnet group + SG with allowed_instance_classes
└── projects/
    └── webapp/
        ├── terragrunt.hcl   # Project config: project_name, tags (read via read_terragrunt_config)
        ├── dev/
        ├── stg/
        └── prd/             # Each env: vpc/, ec2/, s3/, rds/ — include root.hcl + read standards
```

## Config inheritance

```
root.hcl (provider + state)
      ▲
      │ include (find_in_parent_folders)
env terragrunt.hcl ── reads standards.hcl directly
      │                reads project terragrunt.hcl for tags
      │                derives name_prefix, allowed_skus, role defaults
      │
      └── terraform.source ── modules/<name> + inputs
```

Flat includes (one level) — each env config directly includes `root.hcl` and
reads the project config with `read_terragrunt_config()`.

## Central Standards (`standards.hcl`)

Every environment config reads this directly:

```hcl
read_terragrunt_config(find_in_parent_folders("standards.hcl"))
```

| Section | What | Consumed by |
|---|---|---|
| `naming` | Format pattern + standard tag keys | All env configs derive `name_prefix` |
| `ec2_allowed_skus` | Per-tier approved EC2 instance types | `ec2` module via `allowed_instance_types` |
| `rds_allowed_skus` | Per-tier approved RDS instance classes | `rds` module via `allowed_instance_classes` |
| `roles` | VM purpose (`web`, `api`, `worker`, `bastion`) | `ec2` configs construct ingress from role |
| `env_defaults` | Per-tier defaults (backup, Multi-AZ, sizes) | All env configs pick up tier defaults |

### Naming convention

```
webapp-dev-vpc          webapp-stg-ec2-1        webapp-prd-rds
webapp-dev-ec2-sg       webapp-stg-s3           webapp-prd-db-sg
```

Generated from: `format(standards.naming.pattern, project, env, component)`

### VM roles

Each EC2 config declares `vm_role` — validated against `standards.hcl`:

| Role | Ports | SSH | Use case |
|---|---|---|---|
| `web` | 80, 443 | yes | Internet-facing web servers |
| `api` | 8080 | yes | Internal API servers |
| `worker` | — | yes | Background jobs |
| `bastion` | 22 | yes | SSH jump box |

Pass `allowed_instance_types` and the module rejects unapproved SKUs at plan
time via `try()`-guarded validation locals.

## Validation

```bash
# Terraform formatting
terraform fmt -recursive .

# Terragrunt HCL formatting + validation
terragrunt hcl fmt
terragrunt hcl validate
```

## Usage

```bash
cd projects/webapp/dev
terragrunt run-all apply
```

Or a single component:

```bash
cd projects/webapp/dev/vpc
terragrunt apply
```

## Requirements

- [Terragrunt](https://terragrunt.gruntwork.io/) >= 0.60.x
- [Terraform](https://www.terraform.io/) >= 1.5.x
- AWS credentials
- S3 bucket `terragrunt-demo-000000000000-tfstate` + DynamoDB `terragrunt-demo-tfstate-lock`
