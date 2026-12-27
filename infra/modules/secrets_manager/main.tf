resource "random_password" "app_secret" {
  length           = 32
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "aws_secretsmanager_secret" "secman" {
  name                    = "${var.project}-${var.environment}-secman-1234"
  description             = "Random password"
  recovery_window_in_days = var.environment == "dev" ? 7 : 0
}

resource "aws_secretsmanager_secret_version" "secret" {
  secret_id     = aws_secretsmanager_secret.secman.id
  secret_string = random_password.app_secret.result
}
