module "worker" {
  source             = "../../modules/worker"
  project            = var.project
  environment        = var.environment
  arn_dynamodb       = module.dynamodb_table.dynamodb_table_arn
  arn_s3             = module.cloudfront.arn_s3_upload
  id_s3              = module.cloudfront.id_s3_upload
  name_dynamodbtable = module.dynamodb_table.dynamodb_table_id
  id_kms             = module.kms.id_kms
  arn_kms            = module.kms.arn_kms
}
