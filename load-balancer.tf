#trivy:ignore:AVD-AWS-0053
resource "aws_lb" "alb" {
  name               = "terraform-test-${var.name}-alb"
  load_balancer_type = "application"
  subnets            = [aws_subnet.subnet_2a.id, aws_subnet.subnet_2b.id, aws_subnet.subnet_2c.id]
  security_groups    = [aws_security_group.alb.id]

  drop_invalid_header_fields = true

  tags = var.tags
}

#trivy:ignore:AVD-AWS-0054
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 80
  protocol          = "HTTP"
  tags              = var.tags

  # By default, return a simple 404 page
  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "404: page not found"
      status_code  = 404
    }
  }
}

resource "aws_security_group" "alb" {
  name   = "terraform-test-${var.name}-alb"
  vpc_id = aws_vpc.main.id
  tags   = var.tags

  # Allow inbound HTTP requests
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow outbound to instances
  egress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = [aws_subnet.subnet_2a.cidr_block, aws_subnet.subnet_2b.cidr_block, aws_subnet.subnet_2c.cidr_block]
  }
}

resource "aws_lb_target_group" "asg" {
  name     = "terraform-test-${var.name}-asg"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id
  tags     = var.tags

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 15
    timeout             = 3
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_lb_listener_rule" "asg" {
  listener_arn = aws_lb_listener.http.arn
  priority     = 100
  tags         = var.tags

  condition {
    path_pattern {
      values = ["*"]
    }
  }

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.asg.arn
  }
}
