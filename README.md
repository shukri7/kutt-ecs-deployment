
# Kutt — AWS ECS Fargate Deployment

An end-to-end cloud infrastructure and CI/CD project deploying Kutt, an open-source URL shortener, on AWS ECS Fargate using Docker, Terraform and GitHub Actions.

The project focuses on infrastructure automation, secure networking, container optimization, reproducibility and automated application deployments.

## Project Objectives

- Deploy a containerized application on AWS ECS Fargate.
- Provision AWS infrastructure using modular Terraform.
- Implement automated CI/CD pipelines using GitHub Actions.
- Configure secure communication between application and database resources.
- Implement HTTPS using AWS Certificate Manager and a custom domain.
- Reduce operational overhead through managed AWS services.
- Implement monitoring and troubleshoot deployment failures.

## The Big Four

### 1. What is the application?

Kutt is an open-source URL shortening application built with Node.js. It allows users to create shortened URLs, manage links and access their accounts through a web interface.

The application uses PostgreSQL to persist user accounts and shortened URLs, allowing application containers to be replaced without losing application data.

### 2. Why did I choose this application?

I chose Kutt because it provides more realistic infrastructure challenges than a simple static website.

It requires application hosting, database connectivity, authentication, secrets management and persistent storage. This allowed me to work with multiple AWS services and understand how they operate together in a cloud environment.

### 3. Why ECS Fargate instead of EC2, Vercel or Netlify?

I chose ECS with Fargate to reduce operational overhead and focus on container orchestration and application deployment rather than managing underlying servers.

Hosting directly on EC2 would require additional responsibilities, including operating system maintenance, security patching and Docker installation.

Fargate removes the need to manage the underlying servers, while ECS manages the application containers and maintains the desired task count.

Although platforms such as Vercel and Netlify simplify application hosting, ECS allowed me to gain hands-on experience with AWS networking, container orchestration, infrastructure as code, security and CI/CD.

### 4. How many users am I expecting?

This project is currently a portfolio deployment designed for demonstration and testing rather than an application with an established production user base.

The ECS service is configured with one desired task to balance cost and resource requirements.

The architecture supports future horizontal scaling by increasing the ECS task count and distributing requests through the Application Load Balancer.

## Architecture

![Kutt ECS Architecture](docs/screenshots/kutt-ecs.drawio.png)

### Application Request Flow

1. A user accesses the application through its custom domain.
2. IONOS DNS resolves the domain to the Application Load Balancer.
3. The ALB receives incoming HTTPS traffic on port 443 using an ACM certificate.
4. The ALB forwards requests to healthy ECS tasks on port 3000.
5. The Kutt application communicates with PostgreSQL on port 5432 when retrieving or storing data.

The application and database communicate internally within the VPC without requiring public internet access.

## Technology Stack

| Category | Technology |
|---|---|
| Cloud Provider | AWS |
| Container Orchestration | Amazon ECS |
| Compute | AWS Fargate |
| Containerization | Docker |
| Container Registry | Amazon ECR |
| Infrastructure as Code | Terraform |
| CI/CD | GitHub Actions |
| Database | Amazon RDS PostgreSQL |
| Networking | VPC, Subnets, ALB, IGW, NAT Gateway |
| DNS | IONOS |
| TLS Certificate | AWS Certificate Manager |
| Secrets Management | AWS Secrets Manager |
| Access Management | AWS IAM and OIDC |
| Logging | Amazon CloudWatch |
| Remote State | Amazon S3 |
| Application | Kutt / Node.js |

## Infrastructure as Code

AWS infrastructure is managed using modular Terraform configurations.

Terraform enables reproducible and version-controlled infrastructure, reducing the need for manual resource provisioning through the AWS console.

The infrastructure includes:

- Custom VPC
- Two Availability Zones
- Public and private subnets
- Internet Gateway
- NAT Gateway
- Route tables
- Application Load Balancer
- ECS cluster, task definition and service
- RDS PostgreSQL database
- Security groups
- IAM roles and policies
- Secrets Manager
- CloudWatch log groups

### Terraform Remote State

Terraform state is stored remotely in Amazon S3.

Remote state provides:

- Persistent infrastructure state.
- Shared state access for authorized users and CI/CD workflows.
- Infrastructure management independent of a local machine.

State locking prevents simultaneous Terraform operations from modifying the same state and introducing conflicting changes.

## Networking

The infrastructure uses a custom VPC with public and private subnets distributed across two Availability Zones.

### Public Subnets

The public subnets provide internet connectivity for the Application Load Balancer and public NAT Gateway.

### Private Subnets

ECS tasks and the RDS database are deployed within private networking boundaries, reducing direct exposure to the internet.

The NAT Gateway provides outbound internet connectivity for private resources that require access to external endpoints.

Application traffic between the ALB, ECS and RDS remains within the VPC.

## Security

Security is implemented across the infrastructure, application and deployment workflows.

### Security Groups

| Resource | Permitted Application Traffic |
|---|---|
| ALB | HTTP 80 and HTTPS 443 from the internet |
| ECS | Port 3000 from the ALB security group |
| RDS | PostgreSQL port 5432 from the ECS security group |

### Secrets Management

Sensitive application credentials are stored in AWS Secrets Manager rather than being hard-coded into the Docker image or source code.

These include:

- PostgreSQL database password.
- JWT signing secret.

ECS retrieves the configured secrets at task startup using the task execution role.

### IAM and OIDC

GitHub Actions authenticates with AWS using OpenID Connect (OIDC) and IAM roles.

This provides temporary AWS credentials without requiring permanent AWS access keys to be stored in GitHub.

ECS uses separate task and task execution roles to distinguish application permissions from container startup operations.

The principle of least privilege is applied to reduce unnecessary access.

### HTTPS

AWS Certificate Manager provides the TLS certificate attached to the ALB HTTPS listener, enabling encrypted communication between users and the load balancer.

## Docker Image Optimization

The application uses a multi-stage Dockerfile to separate dependency installation from the production runtime.

The builder stage uses a full Node.js Bookworm image, while the runtime stage uses a slimmer Node.js image.

Key optimizations include:

- Multi-stage Docker builds.
- Production-only dependency installation.
- A lightweight runtime base image.
- Non-root container execution.
- Reproducible dependency installation using npm ci.

These decisions reduced the Docker image size from approximately 725 MB to 608 MB, a reduction of approximately 16%.

Reducing unnecessary packages also minimizes the container's security attack surface.

## CI/CD Pipelines

The project uses three separate GitHub Actions workflows to distinguish application builds, infrastructure provisioning and application deployments.

### Pipeline 1 — Build and Push

Responsible for:

1. Checking out the application source code.
2. Authenticating with AWS using OIDC.
3. Building the Docker image.
4. Tagging the image using the Git commit SHA.
5. Pushing the image to Amazon ECR.

Commit-based image tags improve deployment traceability by associating container images with specific source code revisions.

### Pipeline 2 — Infrastructure

Responsible for managing AWS infrastructure through Terraform.

The workflow performs Terraform validation and planning, followed by an approval-controlled infrastructure deployment.

This allows infrastructure changes to be reviewed before being applied to AWS.

### Pipeline 3 — Application Deployment

Responsible for deploying new application versions to ECS.

The workflow updates the ECS task definition with the new container image and deploys the updated task definition to the ECS service.

Separating application deployment from infrastructure provisioning allows application updates without unnecessarily recreating AWS resources.

## Database and Data Persistence

Amazon RDS PostgreSQL provides persistent database storage independently of the ECS application containers.

ECS tasks can be stopped, replaced or redeployed without deleting application data stored in RDS.

Using a managed database also reduces operational overhead associated with database maintenance and backups.

## Monitoring and Troubleshooting

Amazon CloudWatch provides centralized container logging for the ECS deployment.

The Application Load Balancer performs health checks to determine whether application targets are healthy.

ECS maintains the configured desired task count and replaces failed service tasks.

### Troubleshooting Challenge — ECS Task Failures

During deployment, ECS tasks repeatedly stopped with an exit code of 1.

I investigated the issue using ECS service events, stopped task information and CloudWatch logs.

The investigation identified missing PostgreSQL database tables.

I resolved the issue by executing the database migration through a one-time ECS task.

After completing the migration, the ECS service successfully reached its desired task count, and the Application Load Balancer reported a healthy target.

This reinforced the importance of database initialization, application dependencies and using logs to identify the root cause of deployment failures.

## Deployment Outcome

The completed deployment achieved:

- A functioning containerized application on ECS Fargate.
- Automated AWS infrastructure provisioning using Terraform.
- Three successful CI/CD workflow implementations.
- Private application and database networking.
- Secure database credential management.
- Custom domain configuration with HTTPS.
- Healthy Application Load Balancer targets.
- Centralized application logging.
- Persistent PostgreSQL storage.
- Reduced Docker image size.

## Deployment Screenshots

Deployment verification screenshots are available in the [screenshots directory](docs/screenshots/).

These document the AWS infrastructure, ECS service, load balancer, CI/CD workflows and running application.

## Lessons Learned

Through this project, I developed a stronger understanding of:

- Designing secure AWS networking infrastructure.
- Separating application deployment from infrastructure provisioning.
- Managing infrastructure through Terraform modules and remote state.
- Container orchestration using ECS and Fargate.
- Optimizing Docker images for production.
- Implementing secure authentication between GitHub Actions and AWS.
- Managing persistent application data independently of containers.
- Troubleshooting container failures using logs and service events.

## Future Improvements

- Implement ECS Service Auto Scaling.
- Add CloudWatch alarms and automated notifications.
- Integrate automated container vulnerability scanning.
- Introduce additional application testing into CI/CD.
- Evaluate multi-AZ database deployment for increased availability.
- Further optimize infrastructure cost and resource utilization.

## Acknowledgements

This project was completed as part of the CoderCo ECS Accelerator.

The original Kutt application was developed by the Kutt open-source community.

My contributions focus on cloud infrastructure, containerization, infrastructure as code, security, CI/CD and application deployment.

Original application repository: https://github.com/thedevs-network/kutt

The original application's license is retained in this repository.
