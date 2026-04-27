#  locals {
#   key_name = var.env == "dev" ? "terra-automate-key-dev" : "terra-automate-key-prod"
# }

# key-value pair
resource "aws_key_pair" "ec2_key" {
  key_name   = "${var.env}-terra-automate-key.pub"
  public_key = file("././terra-automate-key.pub")
}

# vpc (virtual private cloud)
resource "aws_default_vpc" "default" {
}

# security group
resource "aws_security_group" "my_security_group" {
  name        = "${var.env}-terra_security_group"
  description = "This is inbound and outbound rule for you vpc security group"
  vpc_id      = aws_default_vpc.default.id #interpolation
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh" {
  security_group_id = aws_security_group.my_security_group.id
  cidr_ipv4         = aws_default_vpc.default.cidr_block
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "allow_http" {
  security_group_id = aws_security_group.my_security_group.id
  cidr_ipv4         = aws_default_vpc.default.cidr_block
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic" {
  security_group_id = aws_security_group.my_security_group.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

# EC2 instance
resource "aws_instance" "my_instance" {
  count = var.ec2_instance_count
  ami                    = var.ec2_ami_id
  instance_type          = var.ec2_instance_type
  key_name               = aws_key_pair.ec2_key.key_name
  vpc_security_group_ids = [aws_security_group.my_security_group.id]
  #root storage (EBS)
  root_block_device {
    volume_size = var.ec2_volume_size
    volume_type = "gp3"
  }
  tags = {
    Name = "${var.env}-${var.ec2_instance_name}"
    Environment= var.env
  }

}

#instance state

resource "aws_ec2_instance_state" "my_instance" {
  count       = length(aws_instance.my_instance)
  instance_id = aws_instance.my_instance[count.index].id
  state       = var.ec2_instance_state
}