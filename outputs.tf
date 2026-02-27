output "webapp_endpoint" {
  value       = "http://${aws_lb.alb.dns_name}"
  description = "The domain name of the load balancer"
}
