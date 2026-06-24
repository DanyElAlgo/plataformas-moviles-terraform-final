output "event_bus_name" {
  description = "Pass this to the Purchases service as EVENT_BUS_NAME."
  value       = aws_cloudwatch_event_bus.this.name
}

output "event_bus_arn" {
  value = aws_cloudwatch_event_bus.this.arn
}

output "reports_bucket" {
  value = aws_s3_bucket.reports.bucket
}

output "lambda_name" {
  value = aws_lambda_function.pdf.function_name
}

output "dlq_url" {
  value = aws_sqs_queue.dlq.id
}
