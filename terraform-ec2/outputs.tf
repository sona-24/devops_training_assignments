
output "instance_id" {
  value = aws_instance.app_server.id
}

output "public_ip" {
  value = aws_instance.app_server.public_ip
}

output "private_ip" {
  value = aws_instance.app_server.private_ip
}

output "ami_id" {
  value = data.aws_ami.amazon_linux.id
}

output "security_group_id" {
  value = aws_security_group.ec2_sg.id
}
