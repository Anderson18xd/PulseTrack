output "arn_lambda" {
  value = aws_lambda_function.lambda.arn
}

output "arn_rol_lambda" {
  value = aws_iam_role.role_lambda.arn
}

output "arn_queue" {
  value = aws_sqs_queue.terraform_queue.arn
}

output "arn_deadletter_queue" {
  value = aws_sqs_queue.terraform_queue_deadletter.arn
}
