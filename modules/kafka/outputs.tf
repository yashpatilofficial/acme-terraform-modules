output "cluster_arn" {
  description = "MSK cluster ARN."
  value       = aws_msk_serverless_cluster.this.arn
}

output "cluster_name" {
  description = "MSK cluster name."
  value       = aws_msk_serverless_cluster.this.cluster_name
}

output "bootstrap_brokers" {
  description = "Bootstrap string for IAM auth, falling back to plaintext (emulators expose only plaintext)."
  value = coalesce(
    data.aws_msk_bootstrap_brokers.this.bootstrap_brokers_sasl_iam,
    data.aws_msk_bootstrap_brokers.this.bootstrap_brokers,
  )
}

output "security_group_id" {
  description = "Security group attached to the brokers."
  value       = aws_security_group.this.id
}
