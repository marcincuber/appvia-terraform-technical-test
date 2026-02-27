variable "name" {
  description = "The name of the candidate, used in resource naming"
  type        = string
}

variable "tags" {
  description = "The tags to apply to all resources"
  type        = map(any)
  default     = {}
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC"
  type        = string
}
