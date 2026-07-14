# Module: `ecs-fargate`

Runs a container on **AWS Fargate** behind an internet-facing **Application
Load Balancer**. Composes with the [`vpc`](../vpc) module — feed it the VPC
and subnet outputs and you have a working service.

## Architecture

```mermaid
flowchart LR
    User((User)) -->|HTTP :80| ALB[Application Load Balancer<br/>public subnets]

    subgraph VPC["VPC"]
        ALB -->|target group| Task1[Fargate task<br/>private subnet AZ-a]
        ALB --> Task2[Fargate task<br/>private subnet AZ-b]
        Task1 -->|awslogs| CW[CloudWatch Logs]
        Task2 -->|awslogs| CW
    end

    Task1 -.assumes.-> TaskRole[IAM task role]
    Task1 -.assumes.-> ExecRole[IAM execution role]
```

## Usage

```hcl
module "vpc" {
  source = "../../modules/vpc"

  name               = "demo"
  cidr_block         = "10.0.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b"]
  tags               = local.tags
}

module "app" {
  source = "../../modules/ecs-fargate"

  name               = "demo-app"
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids

  container_image = "nginx:1.27"
  container_port  = 80
  cpu             = 256
  memory          = 512
  desired_count   = 2

  tags = local.tags
}

output "url" {
  value = "http://${module.app.alb_dns_name}"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|:---:|
| `name` | Name prefix applied to all resources. | `string` | n/a | ✅ |
| `vpc_id` | VPC where ALB and tasks live. | `string` | n/a | ✅ |
| `public_subnet_ids` | Public subnets for the ALB (min 2). | `list(string)` | n/a | ✅ |
| `private_subnet_ids` | Private subnets for Fargate tasks (min 2). | `list(string)` | n/a | ✅ |
| `container_image` | Image to run (e.g. `nginx:1.27` or ECR URI). | `string` | n/a | ✅ |
| `container_port` | TCP port the container listens on. | `number` | `80` | ❌ |
| `cpu` | Fargate CPU units. | `number` | `256` | ❌ |
| `memory` | Fargate memory (MiB). | `number` | `512` | ❌ |
| `desired_count` | Number of task replicas. | `number` | `2` | ❌ |
| `health_check_path` | ALB target group health check path. | `string` | `"/"` | ❌ |
| `log_retention_days` | CloudWatch log retention. | `number` | `30` | ❌ |
| `tags` | Tags applied to every resource. | `map(string)` | `{}` | ❌ |

## Outputs

| Name | Description |
|---|---|
| `cluster_id` / `cluster_name` | The ECS cluster. |
| `service_name` | The ECS service. |
| `task_definition_arn` | Current task definition ARN. |
| `task_role_arn` | Attach app-specific IAM policies here. |
| `task_execution_role_arn` | Role used by the ECS agent (image pulls, logs). |
| `alb_dns_name` / `alb_arn` | Point Route53 at `alb_dns_name`. |
| `target_group_arn` | Handy for blue/green wiring later. |
| `log_group_name` | CloudWatch log group with `awslogs` output. |
| `tasks_security_group_id` | Grant DB / cache access from this SG. |

## Design notes

- **Tasks in private subnets, ALB in public subnets** — internet traffic
  terminates at the ALB; tasks never get a public IP.
- **Container Insights enabled** on the cluster so you get per-task CPU/memory
  metrics in CloudWatch out of the box.
- **Two IAM roles, not one:** the *execution role* is what ECS uses to pull
  images and ship logs (managed policy); the *task role* is empty by default
  and is what your app code assumes for AWS API calls — attach app-specific
  policies to `task_role_arn` from the consumer.
- **HTTP only for now** — HTTPS listener + ACM cert should be a separate
  concern (a future `alb-https` module) so this stays focused.
- **Cost heads-up:** an ALB is ~$0.023/hour minimum plus LCUs; two Fargate
  tasks at 256/512 add ~$18/month. Destroy after demos.
