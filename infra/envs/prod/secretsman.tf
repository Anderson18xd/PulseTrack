module "secretsman" {
  source      = "../../modules/secrets_manager"
  project     = var.project
  environment = var.environment
}