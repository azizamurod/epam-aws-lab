resource "aws_key_pair" "ghost" {
  key_name   = "ghost-ec2-pool"
  public_key = file(var.public_key_path)

  tags = {
    Name = "ghost-ec2-pool"
  }
}