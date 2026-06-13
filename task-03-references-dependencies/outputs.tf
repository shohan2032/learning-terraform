output "vpc_id" {
  value       = aws_vpc.main.id
  description = "The ID of the created VPC."
}

output "public_subnet_id" {
  value       = aws_subnet.public.id
  description = "The ID of the created public subnet."
}

output "security_group_id" {
  value       = aws_security_group.web_sg.id
  description = "The ID of the created security group."
}

output "availability_zone_used" {
  value       = data.aws_availability_zones.available.names[0]
  description = "The availability zone used for the public subnet."
}
