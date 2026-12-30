#what image to use for the EC2 instnce
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
}
