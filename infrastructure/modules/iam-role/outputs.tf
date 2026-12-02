
output "role_name" {
  description = "IAM role name."
  value       = aws_iam_role.this.name
}

output "role_arn" {
  description = "IAM role ARN."
  value       = aws_iam_role.this.arn
}

output "role_id" {
  description = "IAM role ID."
  value       = aws_iam_role.this.id
}

output "role_unique_id" {
  description = "Unique IAM role identifier."
  value       = aws_iam_role.this.unique_id
}
