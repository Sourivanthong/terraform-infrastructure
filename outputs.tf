
output "instance_hostname" {
  description = "Private DNS name of the EC2 instance."
  value       = aws_instance.web_server.private_dns
}

output "public_ip" {
  value = aws_instance.web_server.public_ip
}

output "ssh_command" {
  value = "ssh -i ${path.root}/ssh-key-pair.pem ubuntu@${aws_instance.web_server.public_ip}"
}

