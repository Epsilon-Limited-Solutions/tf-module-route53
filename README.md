# tf-module-route53

DNS management module for Route53 hosted zones and records.

## Features

- Public and private hosted zones
- A, AAAA, CNAME, MX, TXT records
- Alias records for AWS resources
- VPC association for private zones

## Usage

### Public Hosted Zone

```hcl
module "public_zone" {
  source = "./tf-module-route53"

  zone_name   = "example.com"
  environment = "production"

  records = [
    {
      name    = "www"
      type    = "A"
      ttl     = 300
      records = ["1.2.3.4"]
    },
    {
      name = "api"
      type = "A"
      alias = {
        name                   = module.alb.lb_dns_name
        zone_id                = module.alb.lb_zone_id
        evaluate_target_health = true
      }
    }
  ]

  tags = {
    Application = "web"
  }
}
```

### Private Hosted Zone

```hcl
module "private_zone" {
  source = "./tf-module-route53"

  zone_name   = "internal.example.com"
  environment = "production"
  vpc_id      = module.vpc.vpc_id

  records = [
    {
      name    = "db"
      type    = "CNAME"
      ttl     = 300
      records = [module.rds.db_instance_address]
    }
  ]

  tags = {
    Application = "internal"
  }
}
```
