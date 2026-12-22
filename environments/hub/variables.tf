variable "location" {
  type        = string
  description = "Primary Azure region for Hub infrastructure."
  default     = "centralindia"
}

variable "org_prefix" {
  type        = string
  description = "Short prefix for CAF resource naming."
  default     = "ent"
}

variable "tags" {
  type        = map(string)
  description = "Mandatory governance tags."
  default = {
    Environment = "Platform"
    ManagedBy   = "Terraform"
    Framework   = "CAF"
    Owner       = "Platform-DevSecOps"
  }
}

variable "hub_address_space" {
  type    = list(string)
  default = ["10.16.0.0/22"]
}

variable "spoke_cidrs" {
  type = map(list(string))
  default = {
    dev  = ["10.40.0.0/22"]
    uat  = ["10.30.0.0/22"]
    prod = ["10.20.0.0/22"]
  }
}