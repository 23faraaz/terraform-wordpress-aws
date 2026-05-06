output "wordpress_public_ip" {
  description = "Public IP address of the WordPress EC2 instance"
  value       = aws_instance.wordpress.public_ip
}

output "wordpress_url" {
  description = "Public URL for the WordPress site"
  value       = "http://${aws_instance.wordpress.public_ip}"
}

output "instance_id" {
  description = "ID of the WordPress EC2 instance"
  value       = aws_instance.wordpress.id
}

output "vpc_id" {
  description = "ID of the VPC created for WordPress"
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public.id
}

output "security_group_id" {
  description = "ID of the WordPress security group"
  value       = aws_security_group.wordpress.id
}