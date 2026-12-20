# trivy:ignore:AVD-AWS-0053
# trivy:ignore:AVD-AWS-0054
module "alb" {
  source   = "terraform-aws-modules/alb/aws"
  version  = "10.5.1"
  name     = "${var.project}-${var.environment}-alb"
  vpc_id   = module.vpc.vpc_id
  subnets  = module.vpc.public_subnets
  internal = false
  security_group_ingress_rules = {
    all_http = {
      from_port   = 80
      to_port     = 80
      ip_protocol = "tcp"
      description = "HTTP web traffic"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }
  security_group_egress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "10.0.0.0/16"
    }
  }

  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"
      forward = {
        target_group_key = "app"
      }
    }
  }

  target_groups = {
    app = {
      name_prefix       = "app"
      protocol          = "HTTP"
      port              = 8000
      target_type       = "ip"
      create_attachment = false
      health_check = {
        enabled = true
        path    = "/health"
      }
    }
  }
  tags = {
    Project     = var.project
    ManagedBy   = "terraform"
    Environment = var.environment
  }
}
