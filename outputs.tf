output "vpc_id" {
  value = aws_vpc.cloudx.id
}

output "public_subnet_ids" {
  value = [
    for subnet in aws_subnet.public : subnet.id
  ]
}

output "vpc_cidr" {
  value = aws_vpc.cloudx.cidr_block
}

output "efs_id" {
  value = aws_efs_file_system.ghost_content.id
}

output "autoscaling_group_name" {
  value = aws_autoscaling_group.ghost_ec2_pool.name
}

output "bastion_public_ip" {
  value = aws_instance.bastion.public_ip
}

output "alb_dns_name" {
  value = aws_lb.ghost.dns_name
}