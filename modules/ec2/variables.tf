variable "ec2_instance_name" {
  
  description = "This variable holds the EC2 instance name"
  default = "terra-auto-server"
  type = string
}

variable "ec2_volume_size" {
  
  description = "This variable holds the EC2 volume size"
  default = 8
  type = number
}

variable "ec2_ami_id" {
  
  description = "This variable holds the EC2 instance state"
  default = "ami-0d76b909de1a0595d"   # for us-west-2 region
  type = string
}

variable "ec2_instance_state" {
  
  description = "This variable holds the EC2 ami id"
  default = "running"
  type = string
}

variable "ec2_instance_type" {
  
  description = "This variable holds the EC2 instance type"
  default = "t3.micro"
  type = string
}

variable "env" {
  
  description = "This variable holds the environment"
  default = "dev"
  type = string
}

variable "ec2_instance_count" {
  
  description = "This variable holds count of ec2 instance to be created"
  default = 1
  type = number
}