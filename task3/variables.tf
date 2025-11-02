variable "REGION" {
  type        = string
  description = "AWS region to deploy resources in"
  default     = "us-east-1"
}

variable "RESOURCE_PREFIX" {
  type        = string
  description = "The prefix name to assign to the resources"
  default     = "sample"
}
variable "NETWORK_BITS" {
  type        = number
  description = "The number of bits to use for Network Bits the VPC"
  default     = 16

  validation {
    condition     = contains([16, 28], var.NETWORK_BITS)
    error_message = "NETWORK_BITS must be either 16 or 28. 16 for larger networks(65536 IPs), 28 for smaller networks(16 IPs)."
  }
}

variable "VPC_START_IP" {
  type        = string
  description = "The CIDR block for the VPC"
  validation {
    condition = (
      can(regex("^10\\.0\\.0\\.0$", var.VPC_START_IP)) ||
      can(regex("^172\\.16\\.0\\.0$", var.VPC_START_IP)) ||
      can(regex("^192\\.168\\.0\\.0$", var.VPC_START_IP))
    )
    error_message = "VPC_START_IP must be RFC 1918 compliant (private IP range: 10.0.0.0/[16|28], 172.16.0.0/[16|28], or 192.168.0.0/[16|28])."
  }
}

variable "PUBLIC_SUBNET_CIDR" {
  type        = string
  description = "The CIDR block for the public subnet"
}

variable "PRIVATE_SUBNET_CIDR" {
  type        = string
  description = "The CIDR block for the private subnet"
}

variable "SSH_KEY_NAME" {
  type        = string
  description = "The name of the SSH key pair to use for EC2 instances"
}
variable "WEB_INSTANCE_TYPE" {
  type        = string
  description = "EC2 instance type for the web server"
  default     = "t2.micro"
}

variable "DB_INSTANCE_TYPE" {
  type        = string
  description = "EC2 instance type for the DB server"
  default     = "t2.micro"
}

variable "DB_PORT" {
  type = number
  description = "The port number for the database server"
}