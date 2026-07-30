################################################################################
# Bastion Security Group
################################################################################

resource "aws_security_group" "bastion" {
  name        = "bastion"
  description = "allows access to bastion"
  vpc_id      = aws_vpc.cloudx.id

  tags = {
    Name = "bastion"
  }
}

resource "aws_security_group_rule" "bastion_ingress_ssh" {
  type              = "ingress"
  security_group_id = aws_security_group.bastion.id

  description = "port=22, source={your_ip}, protocol=tcp"

  from_port = 22
  to_port   = 22
  protocol  = "tcp"

  cidr_blocks = [var.my_ip]
}

resource "aws_security_group_rule" "bastion_egress_all" {
  type              = "egress"
  security_group_id = aws_security_group.bastion.id

  description = "allows any destination"

  from_port = 0
  to_port   = 0    # aws ignores ports, because not all protocols have ports
  protocol  = "-1" # all protocols

  cidr_blocks = ["0.0.0.0/0"]
}

################################################################################
# EC2 Pool Security Group
################################################################################

resource "aws_security_group" "ec2_pool" {
  name        = "ec2_pool"
  description = "allows access to ec2 instances"
  vpc_id      = aws_vpc.cloudx.id

  tags = {
    Name = "ec2_pool"
  }
}

resource "aws_security_group_rule" "ec2_ingress_ssh" {
  type              = "ingress"
  security_group_id = aws_security_group.ec2_pool.id

  description = "port=22, source_security_group={bastion}, protocol=tcp"

  from_port = 22
  to_port   = 22
  protocol  = "tcp"

  source_security_group_id = aws_security_group.bastion.id
}

resource "aws_security_group_rule" "ec2_ingress_efs" {
  type              = "ingress"
  security_group_id = aws_security_group.ec2_pool.id

  description = "port=2049, source={vpc_cidr}, protocol=tcp"

  from_port = 2049
  to_port   = 2049
  protocol  = "tcp"

  cidr_blocks = [aws_vpc.cloudx.cidr_block]
}

resource "aws_security_group_rule" "ec2_ingress_ghost" {
  type              = "ingress"
  security_group_id = aws_security_group.ec2_pool.id

  description = "port=2368, source_security_group={alb}, protocol=tcp"

  from_port = 2368
  to_port   = 2368
  protocol  = "tcp"

  source_security_group_id = aws_security_group.alb.id
}

resource "aws_security_group_rule" "ec2_egress_all" {
  type              = "egress"
  security_group_id = aws_security_group.ec2_pool.id

  description = "allows any destination"

  from_port = 0
  to_port   = 0
  protocol  = "-1"

  cidr_blocks = ["0.0.0.0/0"]
}

################################################################################
# ALB Security Group
################################################################################

resource "aws_security_group" "alb" {
  name        = "alb"
  description = "allows access to alb"
  vpc_id      = aws_vpc.cloudx.id

  tags = {
    Name = "alb"
  }
}


resource "aws_security_group_rule" "alb_ingress_http" {
  type              = "ingress"
  security_group_id = aws_security_group.alb.id

  description = "port=80, source={your_ip}, protocol=tcp"

  from_port = 80
  to_port   = 80
  protocol  = "tcp"

  cidr_blocks = [var.my_ip]
}

resource "aws_security_group_rule" "alb_egress_ec2" {
  type              = "egress"
  security_group_id = aws_security_group.alb.id

  description = "port=any, source_security_group={ec2_pool}, protocol=any"

  from_port = 0
  to_port   = 0
  protocol  = "-1"

  source_security_group_id = aws_security_group.ec2_pool.id
}

################################################################################
# EFS Security Group
################################################################################

resource "aws_security_group" "efs" {
  name        = "efs"
  description = "defines access to efs mount points"
  vpc_id      = aws_vpc.cloudx.id

  tags = {
    Name = "efs"
  }
}

resource "aws_security_group_rule" "efs_ingress_nfs" {
  type              = "ingress"
  security_group_id = aws_security_group.efs.id

  description = "port=2049, source_security_group={ec2_pool}, protocol=tcp"

  from_port = 2049
  to_port   = 2049
  protocol  = "tcp"

  source_security_group_id = aws_security_group.ec2_pool.id
}

resource "aws_security_group_rule" "efs_egress_vpc" {
  type              = "egress"
  security_group_id = aws_security_group.efs.id

  description = "allows any destination to {vpc_cidr}"

  from_port = 0
  to_port   = 0
  protocol  = "-1"

  cidr_blocks = [aws_vpc.cloudx.cidr_block]
}


# lab3

resource "aws_security_group" "mysql" {
  name        = "mysql"
  description = "defines access to ghost db"
  vpc_id      = aws_vpc.cloudx.id

  tags = {
    Name = "mysql"
  }
}

resource "aws_security_group_rule" "mysql_ingress_ec2" {
  type              = "ingress"
  security_group_id = aws_security_group.mysql.id

  description = "port=3306, source_security_group={ec2_pool}, protocol=tcp"

  from_port = 3306
  to_port   = 3306
  protocol  = "tcp"

  source_security_group_id = aws_security_group.ec2_pool.id
}

resource "aws_security_group_rule" "mysql_egress_all" {
  type              = "egress"
  security_group_id = aws_security_group.mysql.id

  description = "allows any destination"

  from_port = 0
  to_port   = 0
  protocol  = "-1"

  cidr_blocks = ["0.0.0.0/0"]
}

# lab 4

###############################################################################
# Security Group - ECS Fargate
###############################################################################


resource "aws_security_group" "fargate_pool" {
  name        = "fargate_pool"
  description = "Allows access for Fargate tasks"
  vpc_id      = aws_vpc.cloudx.id

  ingress {
    description     = "Ghost from ALB"
    from_port       = 2368
    to_port         = 2368
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  ingress {
    description     = "EFS"
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [aws_security_group.efs.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "fargate_pool"
  }
}

resource "aws_security_group_rule" "efs_from_fargate" {
  type                     = "ingress"
  from_port                = 2049
  to_port                  = 2049
  protocol                 = "tcp"
  security_group_id        = aws_security_group.efs.id
  source_security_group_id = aws_security_group.fargate_pool.id
}

resource "aws_security_group_rule" "mysql_from_fargate" {
  type                     = "ingress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  security_group_id        = aws_security_group.mysql.id
  source_security_group_id = aws_security_group.fargate_pool.id
}

###############################################################################
# VPC Endpoints Security Group
###############################################################################

resource "aws_security_group" "vpc_endpoint" {
  name_prefix = "vpc_endpoint"
  description = "Allows HTTPS from EC2 and Fargate"
  vpc_id      = aws_vpc.cloudx.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "vpc_endpoint"
  }
}

resource "aws_security_group_rule" "vpce_from_ec2" {
  type                     = "ingress"
  security_group_id        = aws_security_group.vpc_endpoint.id

  from_port = 443
  to_port   = 443
  protocol  = "tcp"

  source_security_group_id = aws_security_group.ec2_pool.id
}

resource "aws_security_group_rule" "vpce_from_fargate" {
  type                     = "ingress"
  security_group_id        = aws_security_group.vpc_endpoint.id

  from_port = 443
  to_port   = 443
  protocol  = "tcp"

  source_security_group_id = aws_security_group.fargate_pool.id
}

resource "aws_security_group_rule" "alb_egress_fargate" {
  type              = "egress"
  security_group_id = aws_security_group.alb.id

  from_port = 2368
  to_port   = 2368
  protocol  = "tcp"

  source_security_group_id = aws_security_group.fargate_pool.id
}