
output "flask_public_ip" {
  description = "Flask EC2 public IP"
  value       = aws_instance.flask.public_ip
}

output "flask_private_ip" {
  description = "Flask EC2 private IP"
  value       = aws_instance.flask.private_ip
}

output "express_public_ip" {
  description = "Express EC2 public IP"
  value       = aws_instance.express.public_ip
}

output "flask_url" {
  description = "Flask backend URL"
  value       = "http://${aws_instance.flask.public_ip}:5000"
}

output "express_url" {
  description = "Express frontend URL"
  value       = "http://${aws_instance.express.public_ip}:3000"
}
