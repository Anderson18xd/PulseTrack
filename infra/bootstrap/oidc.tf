module "oidc" {
  source      = "../../infra/modules/oidc"
  project     = var.project
  environment = var.environment
}