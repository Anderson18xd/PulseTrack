module "kms" {
  source      = "../../modules/kms"
  project     = var.project
  environment = var.environment
}
