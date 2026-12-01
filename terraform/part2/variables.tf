
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-southeast-2"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "flask-express-part2"
}

variable "key_name" {
  description = "Existing AWS EC2 key pair"
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "Your public IP with /32"
  type        = string
}

variable "mongo_uri" {
  description = "MongoDB Atlas connection string"
  type        = string
  sensitive   = true
}

variable "repo_url" {
  description = "GitHub project repository"
  type        = string
  default     = "https://github.com/anilmoharana999-arch/Deveops-docker-project.git"
}
