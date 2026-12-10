variable "name" {
  description = "Cluster name."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes minor version. Null lets EKS pick its default."
  type        = string
  default     = null
}

variable "subnet_ids" {
  description = "Private app-tier subnets for the control-plane ENIs and nodes."
  type        = list(string)
}

variable "endpoint_public_access" {
  description = "Expose the API endpoint publicly. Keep false outside of local/dev experiments."
  type        = bool
  default     = false
}

variable "auto_mode" {
  description = "Enable EKS Auto Mode (managed compute, storage and load balancing)."
  type        = bool
  default     = true
}

variable "admin_principal_arns" {
  description = "IAM principals granted cluster-admin through EKS access entries."
  type        = list(string)
  default     = []
}

variable "kms_key_arn" {
  description = "KMS key used for envelope encryption of Kubernetes secrets."
  type        = string
}

variable "tags" {
  description = "Tags added to every resource."
  type        = map(string)
  default     = {}
}
