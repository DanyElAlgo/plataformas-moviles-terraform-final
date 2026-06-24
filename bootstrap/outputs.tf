output "state_bucket_name" {
  description = "Use this as the `bucket` in envs/prod/backend.tf"
  value       = aws_s3_bucket.tfstate.id
}

output "lock_table_name" {
  description = "Use this as the `dynamodb_table` in envs/prod/backend.tf"
  value       = aws_dynamodb_table.tflock.name
}
