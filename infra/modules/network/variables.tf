variable "name" {
  description = "Name prefix for the network resources."
  type        = string
}

variable "cidr" {
  description = "VPC address range."
  type        = string
}

variable "azs" {
  description = "Availability zones, one public subnet in each."
  type        = list(string)
}
