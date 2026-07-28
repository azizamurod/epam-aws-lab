variable "aws_region" {
  description = "AWS Region"
  type        = string
  default     = "us-east-1"
}

variable "my_ip" {
  description = "Your public IP with /32"
  type        = string
#   default     = "144.124.192.219/32"
  default     = "144.124.196.44/32"
}

variable "public_key_path" {
  description = "Path to public SSH key"
  type        = string
  default     = "/Users/aziza1/.ssh/id_rsa.pub"
}
# it will copy public ssh key to ec2 instances, so we can ssh 

variable "vpc_cidr" {
  default = "10.10.0.0/16"
}

variable "public_subnets" {
  description = "Public subnets"

  type = map(string)

  default = {
    a = "10.10.1.0/24"
    b = "10.10.2.0/24"
    c = "10.10.3.0/24"
  }
}

variable "instance_type" {
  default = "t2.micro"
}