resource "aws_autoscaling_group" "ghost_ec2_pool" {
  name = "ghost_ec2_pool"

  min_size         = 1
  desired_capacity = 1
  max_size         = 3

  vpc_zone_identifier = [
    for subnet in aws_subnet.public : subnet.id
  ]

  target_group_arns = [
    aws_lb_target_group.ghost.arn
  ]

  launch_template {
    id      = aws_launch_template.ghost.id
    version = "$Latest"
  }

  health_check_type = "ELB"

  tag {
    key                 = "Name"
    value               = "ghost"
    propagate_at_launch = true
  }
}