output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.nextwork_vpc.id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public_subnet.id
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = aws_subnet.private_subnet.id
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.nextwork_ig.id
}

output "security_group_id" {
  description = "ID of the Security Group"
  value       = aws_security_group.nextwork_sg.id
}

output "public_network_acl_id" {
  description = "ID of the Public Network ACL"
  value       = aws_network_acl.public_nacl.id
}

output "private_network_acl_id" {
  description = "ID of the Private Network ACL"
  value       = aws_network_acl.private_nacl.id
}

output "public_server_id" {
  description = "ID of the Public EC2 Instance"
  value       = aws_instance.public_server.id
}

output "public_server_public_ip" {
  description = "Public IP of the Public EC2 Instance"
  value       = aws_instance.public_server.public_ip
}

output "private_server_id" {
  description = "ID of the Private EC2 Instance"
  value       = aws_instance.private_server.id
}

output "private_server_private_ip" {
  description = "Private IP of the Private EC2 Instance"
  value       = aws_instance.private_server.private_ip
}

output "private_security_group_id" {
  description = "ID of the Private Security Group"
  value       = aws_security_group.private_sg.id
}