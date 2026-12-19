module "ssm" {
  source      = "../../modules/ssm"
  project     = var.project
  environment = var.environment
  parameter   = var.environment
}