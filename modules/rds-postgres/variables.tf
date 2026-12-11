variable "name" {
  description = "Identifier for the instance and related resources."
  type        = string
}

variable "vpc_id" {
  description = "VPC the database lives in."
  type        = string
}

variable "subnet_ids" {
  description = "Data-tier subnets for the DB subnet group."
  type        = list(string)
}

variable "allowed_cidr_blocks" {
  description = "CIDRs allowed to reach PostgreSQL (normally the app tier)."
  type        = list(string)
  default     = []
}

variable "engine_version" {
  description = "PostgreSQL major version."
  type        = string
  default     = "16"
}

variable "instance_class" {
  description = "Instance class."
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage_gb" {
  description = "Initial storage in GiB."
  type        = number
  default     = 20
}

variable "master_username" {
  description = "Master user name. The password is generated and stored in Secrets Manager."
  type        = string
  default     = "acme_admin"
}

variable "kms_key_arn" {
  description = "KMS key for storage and the master secret."
  type        = string
}

variable "multi_az" {
  description = "Run a synchronous standby in a second AZ."
  type        = bool
  default     = false
}

variable "backup_retention_days" {
  description = "Automated backup retention."
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Protect the instance from deletion. Set true outside sandboxes."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags added to every resource."
  type        = map(string)
  default     = {}
}

variable "secret_host" {
  description = "Host written to the master secret. Null uses the instance address; set it where that address is not stable (emulators)."
  type        = string
  default     = null
}
