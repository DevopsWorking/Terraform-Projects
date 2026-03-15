data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default-sub" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

resource "aws_launch_template" "template" {
  name_prefix   = "template-1"
  image_id      = "ami-02dfbd4ff395f2a1b"
  instance_type = var.instance_type

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "terraform-asg-server"
    }
  }
}

resource "aws_autoscaling_group" "asg" {
  desired_capacity = 2
  max_size = 3
  min_size = 1

  vpc_zone_identifier = data.aws_subnets.default-sub.ids
  launch_template {
    id = aws_launch_template.template.id
    version = "$Latest"
  }
  tag {
    key = "Name"
    value = "Terraform-asg"
    propagate_at_launch = true
  }
}
