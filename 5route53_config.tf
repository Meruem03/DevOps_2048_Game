variable "domain_name" {
  description = "The domain name for the application"
  type        = string
  default     = "tascademy.online"
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "final_project_zone" {
  name = var.domain_name
}

# DNS Record for the ALB
resource "aws_route53_record" "final_project_record" {
  zone_id = aws_route53_zone.final_project_zone.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_lb.final_project_alb.dns_name
    zone_id                = aws_lb.final_project_alb.zone_id
    evaluate_target_health = true
  }
}

output "route53_nameservers" {
  value = aws_route53_zone.final_project_zone.name_servers
}