output "learning_mode" {
  description = "Confirms whether this configuration will create AWS resources."
  value       = var.create_ec2 ? "AWS lab enabled" : "Safe mode: no AWS resources will be created"
}

output "server_public_ip" {
  description = "Public IP of the EC2 instance, or null when the lab is disabled."
  value       = try(aws_instance.server[0].public_ip, null)
}

output "vpc_id" {
  description = "ID of the learning VPC, or null when the lab is disabled."
  value       = try(aws_vpc.learning[0].id, null)
}
