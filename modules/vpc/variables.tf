variable "name" {
  description = "Name prefix applied to all resources created by this module."
  type        = string
}

variable "cidr_block" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of AZs to spread subnets across. Must contain at least two."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "Provide at least two availability zones for high availability."
  }
}

variable "enable_nat_gateway" {
  description = "Whether to create a NAT gateway for private subnets. Disable to save costs in dev."
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "If true, a single NAT gateway is shared across AZs. Cheaper but not HA."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
