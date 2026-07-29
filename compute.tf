resource "aws_launch_template" "ghost" {
  name = "ghost"

  image_id      = data.aws_ami.amazon_linux.id
  instance_type = "t2.micro"

  key_name = aws_key_pair.ghost.key_name

  vpc_security_group_ids = [
    aws_security_group.ec2_pool.id
  ]

  iam_instance_profile {
    name = aws_iam_instance_profile.ghost_app.name
  }

  user_data = base64encode(templatefile("${path.module}/userdata-fixed2.sh.tpl", {
    alb_dns_name = aws_lb.ghost.dns_name
    db_endpoint  = aws_db_instance.ghost.address
  }))

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "ghost"
    }
  }
}