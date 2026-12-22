output "arn_s3" {
  value = aws_s3_bucket.s3.arn
}

output "id_s3" {
  value = aws_s3_bucket.s3.id
}

output "arn_cloudfront" {
  value = aws_cloudfront_distribution.s3_distribution.arn
}

output "id_cloudfront" {
  value = aws_cloudfront_distribution.s3_distribution.id
}

output "arn_s3_upload" {
  value = aws_s3_bucket.s3_.arn
}

output "id_s3_upload" {
  value = aws_s3_bucket.s3_.id
}