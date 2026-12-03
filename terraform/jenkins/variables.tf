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

variable "allowed_jenkins_cidr" {
  description = "Your public IP address in CIDR notation, ending in /32"
  type        = string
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
