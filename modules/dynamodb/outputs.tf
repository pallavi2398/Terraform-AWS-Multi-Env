output "dynamodb_table_name" {
  description = "Name of the created DynamoDB table(s)"
  value       = aws_dynamodb_table.my-dynamodb-table[*].name
}

output "dynamodb_table_arn" {
  description = "ARN of the created DynamoDB table(s)"
  value       = aws_dynamodb_table.my-dynamodb-table[*].arn
}

output "dynamodb_table_id" {
  description = "ID of the created DynamoDB table(s)"
  value       = aws_dynamodb_table.my-dynamodb-table[*].id
}