output "role_arn" {
  description = "Role ARN to put in the workflow's role-to-assume."
  value       = aws_iam_role.this.arn
}

output "provider_arn" {
  description = "GitHub OIDC provider ARN."
  value       = local.provider_arn
}
