module "oidc" {
  source      = "../../modules/oidc"
  project     = var.project
  environment = var.environment
}
