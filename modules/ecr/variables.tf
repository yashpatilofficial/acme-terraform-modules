variable "repositories" {
  description = "Repository names to create, e.g. [\"acme/acme-api\"]."
  type        = list(string)
}

variable "organization_id" {
  description = "AWS Organization ID allowed to pull. Null disables the org condition (single-account sandboxes)."
  type        = string
  default     = null
}

variable "pull_principal_tag" {
  description = "Principal tag key/value a role must carry to pull (attribute-based access control)."
  type = object({
    key   = string
    value = string
  })
  default = {
    key   = "ecr-pull"
    value = "allowed"
  }
}

variable "push_role_arns" {
  description = "Roles allowed to push (CI publisher roles)."
  type        = list(string)
  default     = []
}

variable "keep_last_images" {
  description = "Untagged and old images beyond this count are expired."
  type        = number
  default     = 30
}

variable "kms_key_arn" {
  description = "KMS key for image encryption. Null uses AES256."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags added to every resource."
  type        = map(string)
  default     = {}
}
