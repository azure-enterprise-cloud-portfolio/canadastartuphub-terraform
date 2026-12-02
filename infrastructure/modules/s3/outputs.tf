
output "bucket_id" {
  description = "Bucket identifier."
  value       = aws_s3_bucket.this.id
}

output "bucket_name" {
  description = "Bucket name."
  value       = aws_s3_bucket.this.bucket
}

output "bucket_arn" {
  description = "Bucket ARN."
  value       = aws_s3_bucket.this.arn
}

output "bucket_region" {
  description = "Bucket region."
  value       = aws_s3_bucket.this.region
}

output "bucket_domain_name" {
  description = "Bucket regional domain."
  value       = aws_s3_bucket.this.bucket_regional_domain_name
}
