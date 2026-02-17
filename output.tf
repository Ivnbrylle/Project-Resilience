output "alb_dns_name" {
  description = "The DNS name of the Load Balancer"
  value       = aws_lb.app_alb.dns_name
}

output "database_endpoint" {
  description = "The connection endpoint for the RDS database"
  value       = aws_db_instance.resilience_db.endpoint
}