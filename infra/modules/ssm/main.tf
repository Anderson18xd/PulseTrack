resource "aws_ssm_parameter" "ssm" {
  name  = "${var.project}-${var.environment}-ssm"
  type  = "String"
  value = var.parameter
}
