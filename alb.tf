resource "aws_lb" "ghost" {
  name               = "ghost"
  internal           = false
  load_balancer_type = "application"

  security_groups = [
    aws_security_group.alb.id
  ]

  subnets = [
    for subnet in aws_subnet.public : subnet.id
  ]

  tags = {
    Name = "ghost"
  }
}

resource "aws_lb_target_group" "ghost" {
  name     = "ghost-ec2"
  port     = 2368
  protocol = "HTTP"

  vpc_id = aws_vpc.cloudx.id

  health_check {
    path = "/"

    protocol = "HTTP"
  }

  tags = {
    Name = "ghost-ec2"
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.ghost.arn

  port     = 80
  protocol = "HTTP"

  default_action {
    type = "forward"

    target_group_arn = aws_lb_target_group.ghost.arn
  }
}