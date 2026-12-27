module "observability" {
  source         = "../../modules/observability"
  project        = var.project
  environment    = var.environment
  email          = var.email
  arn_kms        = module.kms.arn_kms
  alb_arn_suffix = module.alb.arn_suffix
  cluster_name   = module.ecs.cluster_name
  service_name   = module.ecs.services["ecsdemo-frontend"].name
}
