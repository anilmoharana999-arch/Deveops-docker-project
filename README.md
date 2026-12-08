# Flask and Express DevOps Deployment Project

## Overview

This project demonstrates deploying a Flask backend and Express.js frontend using Docker, Kubernetes, and AWS services with Terraform.

The application provides a student registration form. Registration data is submitted through the Express frontend, processed by the Flask backend, and stored in MongoDB Atlas.

## Technology Stack

- **Frontend:** Node.js, Express.js
- **Backend:** Python, Flask
- **Database:** MongoDB Atlas
- **Containers:** Docker, Docker Compose
- **Orchestration:** Kubernetes, Minikube, AWS ECS Fargate
- **Cloud:** AWS
- **Infrastructure as Code:** Terraform
- **Registry:** Amazon ECR
- **Load Balancer:** AWS Application Load Balancer
- **Secrets:** AWS Secrets Manager
- **Remote State:** Amazon S3

## Project Structure

```text
Deveops-docker-project/
├── backend/
├── frontend/
├── k8s/
├── terraform/
│   ├── part1/
│   ├── part2/
│   └── part3/
├── docker-compose.yml
├── .gitignore
└── README.md
```

## Part 1: Docker and Docker Compose

Build and start the application:

```bash
docker compose up --build -d
```

Check containers:

```bash
docker compose ps
```

Access the application:

- Frontend: `http://localhost:3000`
- Backend: `http://localhost:5000`

Configure `backend/.env` with your MongoDB connection string. Never commit this file.

Stop the application:

```bash
docker compose down
```

## Part 2: Kubernetes with Minikube

Start Minikube and deploy the application:

```bash
minikube start
kubectl apply -f k8s/
```

Check deployments and services:

```bash
kubectl get pods
kubectl get services
```

Access the frontend:

```bash
minikube service express-frontend --url
```

Clean up:

```bash
kubectl delete -f k8s/
minikube stop
```

## Part 3: AWS EC2 with Terraform

Two Terraform configurations demonstrate EC2 deployments:

- **Part 1:** Flask and Express application on a single EC2 instance.
- **Part 2:** Separate EC2 instances for the Flask backend and Express frontend.

From the relevant Terraform directory:

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

Destroy resources when finished:

```bash
terraform destroy
```

## Part 4: AWS ECR, ECS Fargate and ALB

The `terraform/part3/` configuration deploys the application using:

- Amazon ECR for Docker images.
- Amazon ECS with Fargate for containers.
- Amazon VPC for networking.
- Application Load Balancer for traffic routing.
- AWS Secrets Manager for MongoDB credentials.
- CloudWatch for container logs.
- Amazon S3 for Terraform remote state.

### Deployment

Initialize Terraform:

```bash
cd terraform/part3
terraform init
terraform fmt
terraform validate
```

Build Docker images from the project root:

```bash
docker build -t flask-express-backend ./backend
docker build -t flask-express-frontend ./frontend
```

Tag and push both images to their respective ECR repositories.

Deploy using the MongoDB secret ARN:

```bash
terraform plan -var="mongo_secret_arn=<YOUR_SECRET_ARN>"
terraform apply -var="mongo_secret_arn=<YOUR_SECRET_ARN>"
```

After deployment, use Terraform outputs to access the frontend and backend through the ALB.

Test registration and verify the submitted data in MongoDB Atlas.

### Cleanup

Destroy infrastructure to avoid unnecessary AWS charges:

```bash
terraform plan -destroy -var="mongo_secret_arn=<YOUR_SECRET_ARN>"
terraform destroy -var="mongo_secret_arn=<YOUR_SECRET_ARN>"
```

The S3 remote-state bucket is maintained separately.

## Terraform Remote State

Part 3 uses an S3 backend with:

- State versioning enabled.
- AES256 encryption.
- Public access blocked.
- BucketOwnerEnforced ownership.
- S3 lockfile state locking.

## Security

- Keep `.env` files and credentials private.
- Use AWS Secrets Manager for sensitive values.
- Never commit Terraform state files or private keys.
- Review Terraform plans before applying or destroying resources.
- Remove unused AWS resources to reduce costs.

## Project Status

All deployment approaches were implemented and tested. The Part 3 ECS/Fargate application was successfully tested with MongoDB Atlas and subsequently destroyed to avoid ongoing AWS infrastructure charges.

The Terraform configuration and S3 remote state remain available for future deployment.
Jenkins CI/CD automatic deployment test - Tue Dec  8 16:04:32 UTC 2026
