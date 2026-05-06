variable "aws_region" {
  description = "AWS region to deploy resources into"
  type        = string
  default     = "eu-west-2"
}

variable "project_name" {
  description = "Name of the project used for tagging and resource naming"
  type        = string
}

variable "environment" {
  description = "Deployment environment name"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the WordPress server"
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "Trusted CIDR block allowed to SSH into the EC2 instance"
  type        = string
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB"
  type        = number
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
}

variable "availability_zone" {
  description = "Availability zone for the public subnet"
  type        = string
}

variable "key_name" {
  description = "Name of the existing AWS EC2 key pair used for SSH access"
  type        = string
}