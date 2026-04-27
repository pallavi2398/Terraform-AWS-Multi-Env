output "s3_bucket_name" {
  description = "Name of the created S3 bucket(s)"
  value       = aws_s3_bucket.my_s3_bucket[*].bucket
}

output "s3_bucket_arn" {
  description = "ARN of the created S3 bucket(s)"
  value       = aws_s3_bucket.my_s3_bucket[*].arn
}

output "s3_bucket_domain_name" {
  description = "Domain name of the created S3 bucket(s)"
  value       = aws_s3_bucket.my_s3_bucket[*].bucket_domain_name
}