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

    # target_group_arn = aws_lb_target_group.ghost.arn
    target_group_arn = aws_lb_target_group.ghost_fargate.arn

    # forward {

    #   target_group {
    #     arn    = aws_lb_target_group.ghost.arn
    #     weight = 100
    #   }

    #   target_group {
    #     arn    = aws_lb_target_group.ghost_fargate.arn
    #     weight = 0
    #   }
    # }
  }
}

# lab 4

resource "aws_lb_target_group" "ghost_fargate" {
  name        = "ghost-fargate"
  port        = 2368
  protocol    = "HTTP"
  target_type = "ip"

  vpc_id = aws_vpc.cloudx.id

  health_check {
    enabled             = true
    protocol            = "HTTP"
    port                = "traffic-port"
    path                = "/"

    matcher             = "200-399"

    interval            = 60
    timeout             = 10
    healthy_threshold   = 2
    unhealthy_threshold = 10
  }

  deregistration_delay = 30

  tags = {
    Name = "ghost-fargate"
  }
}