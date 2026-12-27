module "dynamodb_table" {
  source       = "terraform-aws-modules/dynamodb-table/aws"
  version      = "5.5.3"
  name         = "${var.project}-${var.environment}-dynamodbtable"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "PK"
  range_key    = "SK"

  attributes = [
    {
      name = "PK"
      type = "S"
    },
    {
      name = "SK"
      type = "S"
    }
  ]

  tags = {
    Project     = var.project
    ManagedBy   = "terraform"
    Environment = var.environment
  }
}


