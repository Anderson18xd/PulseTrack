output "arn_kms" {
  value = aws_kms_key.kms.arn
}

output "id_kms" {
  value = aws_kms_key.kms.id
}