data "aws_ssm_parameter" "ami" {
  name = "/aws/service/canonical/ubuntu/pro-server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

resource "aws_launch_template" "webapp" {
  name                                 = "terraform-test-${var.name}-webapp"
  ebs_optimized                        = true
  image_id                             = data.aws_ssm_parameter.ami.value
  instance_initiated_shutdown_behavior = "terminate"

  instance_market_options {
    market_type = "spot"
  }

  instance_type = "t3.micro"

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  monitoring {
    enabled = true
  }

  vpc_security_group_ids = [aws_security_group.webapp.id]

  tag_specifications {
    resource_type = "instance"
    tags          = var.tags
  }

  user_data = base64encode(templatefile("${path.module}/content/userdata.sh", {
    index_html = file("${path.module}/content/index.html")
  }))

  tags = var.tags
}

resource "aws_security_group" "webapp" {
  name   = "terraform-test-${var.name}-webapp"
  vpc_id = aws_vpc.main.id
  tags   = var.tags

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_autoscaling_group" "webapp" {
  name                = "terraform-test-${var.name}-webapp"
  vpc_zone_identifier = [aws_subnet.subnet_2a.id, aws_subnet.subnet_2b.id, aws_subnet.subnet_2c.id]
  target_group_arns   = [aws_lb_target_group.asg.arn]
  health_check_type   = "ELB"
  min_size            = 2
  max_size            = 4

  launch_template {
    id      = aws_launch_template.webapp.id
    version = "$Latest"
  }

  dynamic "tag" {
    for_each = var.tags
    content {
      key                 = tag.key
      propagate_at_launch = true
      value               = tag.value
    }
  }
}
