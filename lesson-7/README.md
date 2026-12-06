# Lesson 7 — Kubernetes Deployment with Helm

## 1. Project Overview

The goal of this project is to deploy a Django application to Amazon Kubernetes Service (EKS) using Terraform, Docker, Amazon ECR, and Helm.

The infrastructure is provisioned with Terraform. The Django application is containerized with Docker, stored in Amazon ECR, and deployed to the Kubernetes cluster using a Helm chart.

## 2. Technologies Used

- AWS VPC
- Amazon EKS
- Amazon ECR
- Terraform
- Kubernetes
- Helm
- Docker
- Django
- PostgreSQL
- Metrics Server

## 3. Project Architecture

The infrastructure includes:

- Custom AWS VPC with CIDR `10.0.0.0/16`.
- Three public and three private subnets across three Availability Zones.
- Internet Gateway and NAT Gateway.
- Amazon EKS cluster with Kubernetes version 1.33.
- Managed Node Group with two `t3.small` worker nodes.
- Amazon ECR repository for the Django Docker image.
- Django application deployed using Helm.
- PostgreSQL database deployed inside Kubernetes.

## 4. Repository Structure

```text
lesson-7/
├── modules/
│   ├── vpc/
│   ├── ecr/
│   └── eks/
├── django-docker/
│   ├── config/
│   ├── nginx/
│   ├── Dockerfile
│   ├── docker-compose.yml
│   ├── requirements.txt
│   └── manage.py
├── charts/
│   └── django-app/
│       ├── templates/
│       │   ├── configmap.yaml
│       │   ├── deployment.yaml
│       │   ├── service.yaml
│       │   ├── hpa.yaml
│       │   ├── postgres-deployment.yaml
│       │   └── postgres-service.yaml
│       ├── Chart.yaml
│       └── values.yaml
├── backend.tf
├── main.tf
├── outputs.tf
├── provider.tf
└── versions.tf
```

## 5. Terraform Infrastructure

Terraform is used to provision the AWS infrastructure.

AWS Region: `eu-central-1`

EKS Cluster: `lesson-7-eks`

ECR Repository: `lesson-7-django`

VPC CIDR: `10.0.0.0/16`

### Terraform Commands

Initialize Terraform:

```powershell
terraform -chdir=lesson-7 init
```

Validate configuration:

```powershell
terraform -chdir=lesson-7 validate
```

Review the execution plan:

```powershell
terraform -chdir=lesson-7 plan
```

Apply infrastructure:

```powershell
terraform -chdir=lesson-7 apply
```

View Terraform outputs:

```powershell
terraform -chdir=lesson-7 output
```

## 6. Docker Image and Amazon ECR

The Django application is packaged into a Docker image and stored in Amazon ECR.

Authenticate Docker to ECR:

```powershell
aws ecr get-login-password --region eu-central-1 | docker login --username AWS --password-stdin 339262218427.dkr.ecr.eu-central-1.amazonaws.com
```

Build the Docker image:

```powershell
docker build -t lesson-7-django:v3 .\lesson-7\django-docker
```

Tag the image:

```powershell
docker tag lesson-7-django:v3 339262218427.dkr.ecr.eu-central-1.amazonaws.com/lesson-7-django:v3
```

Push the image to ECR:

```powershell
docker push 339262218427.dkr.ecr.eu-central-1.amazonaws.com/lesson-7-django:v3
```

## 7. Kubernetes Configuration

Connect kubectl to the EKS cluster:

```powershell
aws eks update-kubeconfig --region eu-central-1 --name lesson-7-eks
```

Verify the worker nodes:

```powershell
kubectl get nodes
```

Sensitive application values are stored in a Kubernetes Secret:

- `DJANGO_SECRET_KEY`
- `DB_PASSWORD`

These values are not stored in the Git repository.

## 8. Helm Chart

The Helm chart is located in:

`charts/django-app/`

It contains the following Kubernetes resources:

- **Deployment** — deploys the Django application.
- **Service** — exposes Django through a LoadBalancer.
- **ConfigMap** — stores non-sensitive environment variables.
- **Horizontal Pod Autoscaler** — automatically scales Django pods.
- **PostgreSQL Deployment** — runs the database.
- **PostgreSQL Service** — provides internal database access.

### Helm Configuration

- Service type: `LoadBalancer`
- Container port: `8000`
- Service port: `80`
- Initial replicas: `2`
- HPA minimum replicas: `2`
- HPA maximum replicas: `6`
- Target CPU utilization: `70%`

### Helm Commands

Validate the chart:

```powershell
helm lint .\lesson-7\charts\django-app
```

Install or upgrade the application:

```powershell
helm upgrade --install django-app .\lesson-7\charts\django-app --namespace default
```

Check deployed resources:

```powershell
kubectl get pods
kubectl get services
kubectl get hpa
```

Check resource metrics:

```powershell
kubectl top nodes
```

## 9. Database Initialization

Apply Django database migrations:

```powershell
kubectl exec deployment/django-app-django-app -- python manage.py migrate
```

Create a Django administrator:

```powershell
kubectl exec -it deployment/django-app-django-app -- python manage.py createsuperuser
```

## 10. Application Access

The Django application is exposed through an AWS LoadBalancer.

Django Admin:

`http://<LOAD_BALANCER_DNS>/admin/`

Get the LoadBalancer address:

```powershell
kubectl get service django-app-django-app
```

## 11. Verification

The deployment was verified using Kubernetes commands.

- EKS worker nodes are in `Ready` state.
- Django application pods are running.
- PostgreSQL pod is running.
- Django application is accessible through the LoadBalancer.
- Django Admin login works.
- HPA is configured with a CPU target of 70%.
- Metrics Server provides node and pod metrics.

## 12. Notes

- PostgreSQL uses `emptyDir` storage in this learning environment. Database data is not persistent if the pod is recreated.
- Sensitive credentials are stored in Kubernetes Secrets.
- The ECR repository uses immutable image tags. A new version tag must be used when pushing a new image.
- Metrics Server is installed in the Kubernetes cluster.

## 13. Cleanup

Uninstall the Helm release first:

```powershell
helm uninstall django-app --namespace default
```

Then destroy the Terraform-managed infrastructure:

```powershell
terraform -chdir=lesson-7 destroy
```
