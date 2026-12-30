variable "instance_name" {
  description = "Value of the EC2 instance's Name tag."
  type        = string
  default     = "ec2-webserver-1"
}

variable "aws_instance_type" {
  description = "The EC2 instance type."
  type        = string
  default     = "t2.micro"
}

variable "aws_key_name" {
  description = "The name of the AWS key pair to use"
  type        = string
  default     = "ssh-test-key-pair"
}

variable "aws_region" {
  description = "the AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}
