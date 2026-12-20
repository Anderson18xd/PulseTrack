output "id_ecr" {
  value = aws_ecr_repository.ecr.id
}

output "arn_ecr" {
  value = aws_ecr_repository.ecr.arn
}

output "url_ecr" {
  value = aws_ecr_repository.ecr.repository_url
}