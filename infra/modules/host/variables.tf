variable "name" {
  description = "Host name, used for the instance, role and security group."
  type        = string
}

variable "vpc_id" {
  description = "VPC of the security group."
  type        = string
}

variable "subnet_id" {
  description = "Subnet of the instance."
  type        = string
}

variable "instance_type" {
  description = "Arm instance type."
  type        = string
  default     = "t4g.small"
}

variable "disk_gb" {
  description = "Root volume size."
  type        = number
  default     = 20
}

variable "key_name" {
  description = "EC2 key pair for SSH tunnelled through SSM."
  type        = string
  default     = null
}

variable "public_tcp_ports" {
  description = "TCP ports open to the internet."
  type        = list(number)
  default     = []

  validation {
    condition     = !contains(var.public_tcp_ports, 22)
    error_message = "Port 22 stays closed: connect through SSM."
  }
}
