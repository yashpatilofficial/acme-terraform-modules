variable "name" {
  description = "Role name."
  type        = string
}

variable "create_provider" {
  description = "Create the GitHub OIDC identity provider (once per account)."
  type        = bool
  default     = false
}

variable "provider_arn" {
  description = "Existing GitHub OIDC provider ARN, used when create_provider is false."
  type        = string
  default     = null
}

variable "subjects" {
  description = "Allowed token subjects, e.g. repo:owner/repo:ref:refs/heads/main or repo:owner/repo:environment:aws-dev."
  type        = list(string)

  validation {
    condition     = alltrue([for s in var.subjects : startswith(s, "repo:")])
    error_message = "Every subject must start with repo: so wildcards cannot match other owners."
  }
}

variable "policy_arns" {
  description = "Managed policies to attach."
  type        = list(string)
  default     = []
}

variable "inline_policy_json" {
  description = "Optional inline policy document."
  type        = string
  default     = null
}

variable "max_session_duration" {
  description = "Session length in seconds."
  type        = number
  default     = 3600
}

variable "tags" {
  description = "Tags added to the role (also usable as principal tags for ABAC)."
  type        = map(string)
  default     = {}
}
