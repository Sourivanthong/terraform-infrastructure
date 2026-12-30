#set AWS as the service provider to build the resources in
provider "aws" {
  region = var.aws_region
}

#Generate an RSA private key
resource "tls_private_key" "ssh-keypair" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

#Place the private key in a local file
resource "local_file" "private_key" {
  content  = tls_private_key.ssh-keypair.private_key_pem
  filename = "${path.root}/ssh-key-pair.pem"
}

#Create a AWS key pair using the public key
resource "aws_key_pair" "ssh-keypair" {
  key_name   = "ssh-key-pair"
  public_key = tls_private_key.ssh-keypair.public_key_openssh
}

#Deploy resources using the key pair
#This uses the EC2 defined earlier, applies the security group, and gives access to the keys generated
resource "aws_instance" "web_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.aws_instance_type
  key_name               = aws_key_pair.ssh-keypair.key_name
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  tags                   = { Name = var.instance_name }

  # install apache web server and start a splash page 
  user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y apache2
    systemctl start apache2
    systemctl enable apache2
    echo "<h1>Hello, you are connected</h1>" > /var/www/html/index.html
  EOF
}

#Create a AWS security group to access the resource via ssh
resource "aws_security_group" "web_sg" {
  name        = "web-server-sg"
  description = "Allow SSH and HTTP/S inbound"

  #open port 22 for ssh  
  ingress {
    description = "SSH inbound"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  #open port 80
  ingress {
    description = "HTTP inbound"
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 80
    protocol    = "tcp"
    to_port     = 80
  }

  #open port 443
  ingress {
    description = "HTTPS inbound"
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 443
    protocol    = "tcp"
    to_port     = 443
  }

  #allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "-1" #all protocols
  }
}
