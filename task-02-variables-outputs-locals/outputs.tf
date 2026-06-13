output "bucket_name" {
  value       = aws_s3_bucket.demo.bucket
  description = "The name of the S3 bucket."
}

output "bucket_arn" {
  value       = aws_s3_bucket.demo.arn
  description = "The ARN of the S3 bucket."
}

output "bucket_region" {
  value       = aws_s3_bucket.demo.region
  description = "The AWS region where the S3 bucket is deployed."
}
