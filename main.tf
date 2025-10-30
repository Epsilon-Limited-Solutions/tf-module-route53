locals {
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      ManagedBy   = "Terraform"
      Module      = "tf-module-route53"
    }
  )

  is_private_zone = var.vpc_id != null
}

# Route53 Hosted Zone
resource "aws_route53_zone" "this" {
  name          = var.zone_name
  comment       = var.comment
  force_destroy = var.force_destroy

  dynamic "vpc" {
    for_each = local.is_private_zone ? [1] : []

    content {
      vpc_id = var.vpc_id
    }
  }

  tags = merge(
    local.common_tags,
    {
      Name = var.zone_name
    }
  )
}

# DNS Records
resource "aws_route53_record" "this" {
  for_each = { for idx, record in var.records : idx => record }

  zone_id = aws_route53_zone.this.zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = each.value.alias == null ? each.value.ttl : null
  records = each.value.alias == null ? each.value.records : null

  dynamic "alias" {
    for_each = each.value.alias != null ? [each.value.alias] : []

    content {
      name                   = alias.value.name
      zone_id                = alias.value.zone_id
      evaluate_target_health = alias.value.evaluate_target_health
    }
  }
}
