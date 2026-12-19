module "arn_secretsman" {
  source      = "../../modules/secrets_manager"
  project     = var.project
  environment = var.environment
}