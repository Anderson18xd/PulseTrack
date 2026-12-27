module "ecr" {
  source      = "../../modules/ecr"
  project     = var.project
  environment = var.environment
}
