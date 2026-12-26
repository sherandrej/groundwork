variable "region" {
  description = "AWS region."
  type        = string
  default     = "eu-central-1"
}

variable "key_name" {
  description = "EC2 key pair for Ansible over SSM."
  type        = string
  default     = null
}

variable "public_tcp_ports" {
  description = "TCP ports open to the internet. The demo needs none."
  type        = list(number)
  default     = []

  validation {
    condition     = !contains(var.public_tcp_ports, 22)
    error_message = "Port 22 stays closed: connect through SSM."
  }
}
