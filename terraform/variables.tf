variable "region" {
  default = "us-east-1"
}

variable "ami_id" {
  description = "Custom AMI ID from Packer build"
}

variable "my_ip" {
  description = "Your public IP"
}

variable "key_name" {
  description = "AWS key pair name for SSH access"
}
