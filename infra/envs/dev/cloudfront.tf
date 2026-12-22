module "cloudfront" {
  source      = "../../modules/cloudfront"
  project     = var.project
  environment = var.environment
  id_kms      = module.kms.id_kms
}
