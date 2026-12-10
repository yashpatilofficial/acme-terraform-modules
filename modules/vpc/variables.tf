variable "name" {
  description = "Name prefix for every resource, e.g. acme-dev."
  type        = string
}

variable "cidr_block" {
  description = "IPv4 CIDR for the VPC. Must be a /16 so each tier gets /20 subnets."
  type        = string

  validation {
    condition     = can(cidrhost(var.cidr_block, 0)) && endswith(var.cidr_block, "/16")
    error_message = "cidr_block must be a valid /16 CIDR."
  }
}

variable "azs" {
  description = "Availability zones to spread subnets across (2 or 3)."
  type        = list(string)

  validation {
    condition     = length(var.azs) >= 2 && length(var.azs) <= 3
    error_message = "Provide 2 or 3 availability zones."
  }
}

variable "enable_nat_gateway" {
  description = "Create one NAT gateway for the private tiers. Off on Floci and in cost-saving mode."
  type        = bool
  default     = false
}

variable "cluster_name" {
  description = "EKS cluster name, used for the kubernetes.io/cluster tag that load balancer discovery relies on."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags added to every resource."
  type        = map(string)
  default     = {}
}
