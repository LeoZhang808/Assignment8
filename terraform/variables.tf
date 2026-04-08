variable "region" {
  default = "us-east-1"
}

variable "my_ip" {
  description = "Your public IP in CIDR (e.g. 203.0.113.1/32)"
}

variable "key_name" {
  description = "AWS key pair name for SSH access"
}
