output "private_key_pem" {
  value = tls_private_key.ssh_private_key.private_key_openssh
  sensitive = true
}

output "vpc_id" {
  value = aws_vpc.trial_vpc.id
}

output "public_subnet_id" {
  value = aws_subnet.public_subnet.id
}

output "private_subnet_id" {
  value = aws_subnet.private_subnet.id
}

output "web_ec2_public_ip" {
  value = aws_instance.web.public_ip
}

output "db_ec2_private_ip" {
  value = aws_instance.db.private_ip
}

output "web_security_group_id" {
  value = aws_security_group.web_app_sg.id
}
output "db_security_group_id" {
  value = aws_security_group.db_sg.id
}