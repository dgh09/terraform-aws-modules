# Example: `simple-fargate`

Composes the [`vpc`](../../modules/vpc) and [`ecs-fargate`](../../modules/ecs-fargate)
modules to deploy public `nginx` behind an ALB in `us-east-1`.

## Run it

```bash
terraform init
terraform plan
terraform apply
```

Once apply finishes, grab the URL:

```bash
terraform output url
# → http://fargate-example-1234567890.us-east-1.elb.amazonaws.com
```

Give the ALB ~60 seconds to mark targets healthy, then open the URL in a
browser. You should see the default nginx welcome page.

## Tear it down

```bash
terraform destroy
```

> ⚠️ This example provisions an ALB (~$0.023/h), a NAT gateway (~$0.045/h) and
> two Fargate tasks. Roughly **$1.60/day** if you leave it running. Destroy
> when you're done exploring.
