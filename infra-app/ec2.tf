resource "aws_key_pair" "mykey" {
  key_name   = "${var.env}-infra-app-key"
  public_key = file("terra-key-ec2.pub")

  tags = {
    Environment=var.env
  }
}

# Default vpc
resource "aws_default_vpc" "default" {
  tags = {
    Name = "Default VPC"
  }
}
# Security Groups
resource "aws_security_group" "my_security_group" {
  name        = "${var.env}-infra-app-sg"
  description = "This will add tf generated Security group"
  vpc_id      = aws_default_vpc.default.id

  # inbound rules
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH open"
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP open"
  }
  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Notes app port open"
  }
  # outbound Rules
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" // all access
    cidr_blocks = ["0.0.0.0/0"]
    description = "all access open outbound"
  }
}

resource "aws_instance" "my_Ec2_instance" {
  for_each = tomap({
    tws-automate-micro ="t2.micro"    // name ="type"
  })
  depends_on = [ aws_security_group.my_security_group ,aws_key_pair.mykey]
  key_name = aws_key_pair.mykey.key_name
  security_groups = [aws_security_group.my_security_group.name]
  instance_type = each.value   //changed from var.ec2_instance_type
  ami = var.ec2_ami_id #ubantu
  user_data = file("install_nginx.sh")
  root_block_device {
    volume_size = var.env == "prd" ? 20 : var.ec2_root_storage_size
    volume_type = "gp3"
  }
  tags = {
    Name=each.key
    Environment=var.env         // changed from "arsha-ec2-terraform"
  }
}

