# Example: `simple-vpc`

Minimal example that provisions the [`vpc`](../../modules/vpc) module in
`us-east-1` with two AZs and a single (cost-optimized) NAT gateway.

## Run it

```bash
terraform init
terraform plan
terraform apply
```

## Tear it down

```bash
terraform destroy
```

> ⚠️ A NAT gateway costs ~$0.045/hour + data processing. Don't forget to run
> `destroy` when you're done exploring.
