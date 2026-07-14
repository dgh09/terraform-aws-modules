# terraform-aws-modules

Reusable, production-style **Terraform modules for AWS**. Each module is
opinionated, minimal, and designed to compose cleanly into larger stacks.

Every module ships with:

- Explicit `variables.tf` with types, descriptions and sensible defaults.
- Rich `outputs.tf` so downstream modules can consume it.
- An example under `examples/` you can `terraform apply` end to end.
- CI validation (`fmt`, `validate`, `tflint`, `checkov`) on every push.

---

## 📦 Modules

| Module | Purpose | Status |
|---|---|---|
| [`vpc`](./modules/vpc) | Multi-AZ VPC with public/private subnets and a NAT gateway. | ✅ Ready |
| [`ecs-fargate`](./modules/ecs-fargate) | Fargate cluster + service behind an ALB, with IAM roles and CloudWatch logs. | ✅ Ready |
| `rds-postgres` | Postgres RDS with parameter groups and backups. | 🚧 Planned |
| `iam-baseline` | Baseline IAM roles/policies for CI, apps and humans. | 🚧 Planned |

## 🚀 Quick start

```hcl
module "vpc" {
  source = "github.com/dgh09/terraform-aws-modules//modules/vpc?ref=v0.1.0"

  name               = "demo"
  cidr_block         = "10.0.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b"]

  tags = {
    Environment = "dev"
    Project     = "portfolio"
  }
}
```

## 🧪 Local development

Requirements:

- Terraform >= 1.6
- AWS credentials (only needed to `apply` examples, not to `validate`)
- Optional: [`tflint`](https://github.com/terraform-linters/tflint), [`checkov`](https://www.checkov.io/)

```bash
cd examples/simple-vpc
terraform init
terraform validate
terraform plan
```

## 📁 Repository layout

```
.
├── modules/            # Reusable modules, one folder each
│   └── vpc/
├── examples/           # Runnable examples that consume the modules
│   └── simple-vpc/
└── .github/workflows/  # CI: fmt, validate, tflint, checkov
```

## 📄 License

[MIT](./LICENSE)
