# Module: `vpc`

Opinionated multi-AZ AWS VPC with public and private subnets, an internet
gateway, and optional NAT gateway(s).

## Architecture

```mermaid
flowchart LR
    Internet((Internet))
    IGW[Internet Gateway]
    NAT[NAT Gateway]

    subgraph VPC["VPC (10.0.0.0/16)"]
        direction TB
        subgraph AZ1["AZ: us-east-1a"]
            PubA[Public subnet<br/>10.0.0.0/20]
            PrvA[Private subnet<br/>10.0.32.0/20]
        end
        subgraph AZ2["AZ: us-east-1b"]
            PubB[Public subnet<br/>10.0.16.0/20]
            PrvB[Private subnet<br/>10.0.48.0/20]
        end
    end

    Internet --- IGW
    IGW --- PubA
    IGW --- PubB
    PubA --- NAT
    NAT --- PrvA
    NAT --- PrvB
```

## Usage

```hcl
module "vpc" {
  source = "github.com/dgh09/terraform-aws-modules//modules/vpc?ref=v0.1.0"

  name               = "demo"
  cidr_block         = "10.0.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b"]

  enable_nat_gateway = true
  single_nat_gateway = true # cheaper — flip to false for HA

  tags = {
    Environment = "dev"
    Project     = "portfolio"
    ManagedBy   = "terraform"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|:---:|
| `name` | Name prefix applied to all resources. | `string` | n/a | ✅ |
| `cidr_block` | IPv4 CIDR block for the VPC. | `string` | `"10.0.0.0/16"` | ❌ |
| `availability_zones` | AZs to spread subnets across (min 2). | `list(string)` | n/a | ✅ |
| `enable_nat_gateway` | Create NAT gateway for private subnets. | `bool` | `true` | ❌ |
| `single_nat_gateway` | Share one NAT across AZs (cheaper, not HA). | `bool` | `true` | ❌ |
| `tags` | Tags applied to every resource. | `map(string)` | `{}` | ❌ |

## Outputs

| Name | Description |
|---|---|
| `vpc_id` | ID of the created VPC. |
| `vpc_cidr_block` | CIDR block of the created VPC. |
| `public_subnet_ids` | Public subnet IDs (one per AZ). |
| `private_subnet_ids` | Private subnet IDs (one per AZ). |
| `internet_gateway_id` | Internet gateway ID. |
| `nat_gateway_ids` | NAT gateway IDs (empty when disabled). |

## Design notes

- **Subnet sizing:** `/20` blocks (4091 usable IPs each) — comfortable for real
  workloads without exhausting the `/16` supernet.
- **NAT strategy:** defaults to a single NAT gateway to keep dev costs down.
  Set `single_nat_gateway = false` for one NAT per AZ (recommended for prod).
- **Tagging:** every resource merges `var.tags` with a `Name` tag derived from
  `var.name`, which keeps cost allocation and discovery tidy.
