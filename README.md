
# Kutt — AWS ECS Fargate Deployment

Deployed [Kutt](https://github.com/thedevs-network/kutt), an open-source Node.js URL shortener, on AWS ECS Fargate using Docker, Terraform and GitHub Actions.

I built the cloud infrastructure, container configuration and CI/CD workflows, with a focus on security, automation, reliability and maintainability.

## Deployment Outcomes

- Reduced Docker image size by **16.1% (725 MB to 608 MB)** using multi-stage builds and a slim Node.js runtime image.
- Implemented **3 GitHub Actions CI/CD workflows** for container builds, infrastructure changes and application releases.
- Validated a **36-resource Terraform plan** across four subnets and two Availability Zones.
- Completed an automated ECS deployment workflow in **9 minutes and 4 seconds**.
- Verified a healthy ECS service, successful ALB health checks and application access over HTTPS.

## Architecture

![Kutt AWS ECS Fargate Architecture](docs/screenshots/kutt-final-ecs.drawio.png)

### Application Request Flow

1. Users access the application through a custom domain.
2. IONOS DNS directs traffic to the Application Load Balancer.
3. The ALB terminates HTTPS using an ACM certificate.
4. Requests are forwarded to healthy ECS tasks on port 3000.
5. The application communicates with RDS PostgreSQL on port 5432.

ECS tasks and RDS remain within private subnets without direct public exposure.

## Design Decisions

### What is the application?

Kutt is an open-source URL shortening application built with Node.js, using PostgreSQL for persistent user and link data.

### Why Kutt?

Kutt provides realistic infrastructure challenges involving database connectivity, authentication, persistent storage, secrets management and container orchestration.

### Why ECS Fargate?

Fargate eliminates the need to manage underlying servers, reducing operational overhead while maintaining control over networking, security and container deployments.

Unlike simpler application hosting platforms, ECS provides greater control over infrastructure and deployment configurations.

### Expected Users

The application is designed as a portfolio deployment rather than a service with an established production user base.

One desired ECS task balances cost and resource requirements. The architecture supports future horizontal scaling through additional ECS tasks behind the ALB.

## Infrastructure and Engineering Best Practices

| Practice | Implementation |
|---|---|
| Infrastructure as Code | Modular Terraform with S3 remote state and state locking |
| Network Isolation | Custom VPC with public and private subnets across two Availability Zones |
| Access Management | Least-privilege IAM and separate ECS task and execution roles |
| Authentication | GitHub Actions OIDC with temporary AWS credentials |
| Secrets Management | AWS Secrets Manager for database credentials and JWT secret |
| Secure Communication | HTTPS through ACM and custom DNS |
| Container Optimization | Multi-stage Docker builds, slim runtime image and non-root execution |
| Observability | Centralized CloudWatch container logs |
| Reliability | ALB health checks and ECS desired task count reconciliation |
| Data Persistence | Amazon RDS PostgreSQL |

### Security Groups

| Resource | Allowed Source | Port |
|---|---|---|
| ALB | Internet | 80, 443 |
| ECS | ALB Security Group | 3000 |
| RDS | ECS Security Group | 5432 |

Security groups restrict inbound application traffic to the required sources, reducing unnecessary network exposure.

## CI/CD Workflows

Three independent GitHub Actions workflows separate infrastructure provisioning from application deployments.

### 1. Build and Push

- Authenticate with AWS using OIDC.
- Build the Docker image.
- Tag the image using the Git commit SHA.
- Push the image to Amazon ECR.

Commit SHA tagging enables traceability between application images and source code revisions.

### 2. Infrastructure Deployment

- Validate Terraform configurations.
- Generate a Terraform plan.
- Require approval before applying infrastructure changes.

This provides visibility and control over infrastructure modifications.

### 3. ECS Application Deployment

- Update the ECS task definition with the new container image.
- Deploy the updated task definition.
- Wait for ECS service stability.

Separating application releases from infrastructure provisioning allows application updates without unnecessarily recreating AWS resources.

### Successful Deployment Pipeline

![Successful GitHub Actions ECS Deployment](docs/screenshots/github-actions-ecs-success.png)

## Troubleshooting and Root Cause Analysis

During deployment, ECS tasks repeatedly stopped with exit code 1.

I investigated ECS service events, stopped task details and CloudWatch logs, identifying missing PostgreSQL database tables as the root cause.

I resolved the issue by executing `npm run migrate` through a standalone ECS task.

Following the migration, the ECS service reached its desired task count, the ALB reported a healthy target and the application became accessible over HTTPS.

This separated database initialization from the normal application startup process.

## Deployment Verification

The application was successfully deployed and verified at `kutt.shukriigal.com` over HTTPS, with a valid ACM certificate and healthy ECS service at the time of deployment.

![Kutt Application Running Over HTTPS](docs/screenshots/kutt-live-https.png)

## Future Improvements

- ECS Service Auto Scaling
- CloudWatch alarms and automated notifications
- Automated container vulnerability scanning
- Application testing within CI/CD
- Multi-AZ RDS deployment
- Infrastructure cost optimization

## Acknowledgements

Kutt is an open-source application developed by the [Kutt community](https://github.com/thedevs-network/kutt).

My contributions focus on cloud infrastructure, containerization, infrastructure as code, security, CI/CD and deployment troubleshooting.

The original application license is retained in this repository.
