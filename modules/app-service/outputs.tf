output "secret_name" {
  description = "Secrets Manager name the ExternalSecret reads (acme/<env>/<service>)."
  value       = aws_secretsmanager_secret.this.name
}

output "role_arn" {
  description = "Workload IAM role."
  value       = aws_iam_role.this.arn
}

output "database_name" {
  description = "Database the service connects to."
  value       = local.connect_db
}

output "topics" {
  description = "Topics created for this service."
  value       = keys(kafka_topic.owned)
}
