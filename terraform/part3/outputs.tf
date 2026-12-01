output "flask_ecr_repository_url" {
  description = "Flask ECR repository URL"
  value       = aws_ecr_repository.flask.repository_url
}

output "express_ecr_repository_url" {
  description = "Express ECR repository URL"
  value       = aws_ecr_repository.express.repository_url
}

output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer"
  value       = aws_lb.main.dns_name
}

output "frontend_url" {
  description = "Express frontend URL"
  value       = "http://${aws_lb.main.dns_name}"
}

output "backend_url" {
  description = "Flask backend URL"
  value       = "http://${aws_lb.main.dns_name}:5000"
}

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = aws_ecs_cluster.main.name
}

output "flask_service_name" {
  value = aws_ecs_service.flask.name
}

output "express_service_name" {
  value = aws_ecs_service.express.name
}
