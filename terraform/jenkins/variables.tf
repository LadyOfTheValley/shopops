
variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "environment_name" {
  type    = string
  default = "shopops"
}

variable "instance_type" {
  type    = string
  default = "t3.small"
}

variable "key_name" {
  description = "Existing EC2 key pair name"
  type        = string
}

variable "allowed_ssh_cidr" {
  type    = string
  default = "YOUR_PUBLIC_IP/32"
}

variable "allowed_jenkins_cidr" {
  type    = string
  default = "YOUR_PUBLIC_IP/32"
}

variable "vpc_id" {
  type    = string
  default = "vpc-06f07252b92a92c0f"
}

variable "public_subnet_id" {
  type    = string
  default = "subnet-040d754b521a50696"
}

variable "iam_instance_profile_name" {
  type    = string
  default = "LabInstanceProfile"
}
