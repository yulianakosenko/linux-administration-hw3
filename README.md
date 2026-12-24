# DevOps CI/CD Final Project — Yuliya Kostenko

## 1. Project Overview

This project implements an AWS-based CI/CD infrastructure for deploying a Django application to Amazon EKS.

Terraform is used for Infrastructure as Code. Jenkins builds and publishes Docker images to Amazon ECR. Argo CD deploys application updates from a separate GitOps repository. Prometheus and Grafana provide monitoring.

## 2. Architecture

| Component | Purpose |
|---|---|
| AWS VPC | Isolated network with public and private subnets |
| Amazon EKS | Kubernetes cluster |
| Amazon ECR | Container image registry |
| Amazon RDS PostgreSQL | Application database |
| Jenkins | CI pipeline orchestration |
| Kaniko | Container image build |
| Argo CD | GitOps-based continuous deployment |
| Helm | Kubernetes application packaging |
| Prometheus | Metrics collection |
| Grafana | Metrics visualization |
| Metrics Server | Resource metrics and HPA support |
| Terraform | Infrastructure as Code |

### CI/CD Workflow

1. Code is stored in the source GitHub repository.
2. Jenkins retrieves the Jenkinsfile and starts a Kubernetes agent.
3. Kaniko builds the Django container image.
4. The image is pushed to Amazon ECR and tagged with the Git commit SHA.
5. Jenkins updates the image tag in the GitOps repository.
6. Argo CD detects the GitOps change and synchronizes the application.
7. Kubernetes runs the updated Django application.

## 3. Repository Structure

```text
.
├── argocd/
│   ├── application.yaml
│   └── configure-repository.ps1
├── charts/
│   └── django-app/
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
│           ├── configmap.yaml
│           ├── deployment.yaml
│           ├── hpa.yaml
│           ├── service.yaml
│           └── _helpers.tpl
├── cluster-addons/
│   ├── backend.tf
│   ├── main.tf
│   ├── monitoring.tf
│   ├── outputs.tf
│   ├── provider.tf
│   ├── storage-class.tf
│   ├── variables.tf
│   └── versions.tf
├── Django/
│   ├── app/
│   ├── config/
│   ├── nginx/
│   ├── Dockerfile
│   ├── Jenkinsfile
│   ├── manage.py
│   └── requirements.txt
├── modules/
│   ├── argo_cd/
│   ├── ecr/
│   ├── eks/
│   ├── jenkins/
│   ├── rds/
│   ├── s3-backend/
│   └── vpc/
├── backend.tf
├── jenkins-iam.tf
├── main.tf
├── outputs.tf
├── provider.tf
├── variables.tf
├── versions.tf
├── .gitignore
├── .terraform.lock.hcl
└── README.md


````
## 4. Infrastructure Deployment

### Prerequisites

- AWS CLI configured with the required permissions.
- Terraform.
- kubectl.
- Helm.
- Access to the configured remote Terraform backend.

### Initialize and validate Terraform

Run these commands from the repository root:

```powershell
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
````

Review the Terraform plan before applying any changes.

### **Deploy infrastructure**

```
terraform apply
```

The root Terraform configuration provisions the VPC, EKS, ECR, RDS and related IAM resources.

### **Configure Kubernetes access**

```
aws eks update-kubeconfig --region eu-central-1 --name lesson-8-9-eks
kubectl get nodes
```

### **Deploy cluster add-ons**

Run from the `cluster-addons/` directory:

```
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
```

Review the plan before applying.

```
terraform apply
```

The add-ons configuration installs Jenkins, Argo CD, monitoring components, Metrics Server and the EBS CSI storage configuration.

## **5. Application Configuration**

The Django application source code is located in `Django/` and is packaged using its Dockerfile.

The Kubernetes application chart is located in `charts/django-app/`.

The application uses a Kubernetes Secret named `django-app-secret` for sensitive configuration, including the Django secret key and database password.

Sensitive values and private SSH keys must never be committed to Git.

## **6. Jenkins CI**

The Jenkins Pipeline job is named `django-ci`.

The job retrieves the Jenkinsfile from the source repository and starts a Kubernetes agent.

The GitOps SSH credential is configured in Jenkins as `jenkins-gitops-ssh`.

The pipeline:

- checks out the source code;
- builds the Django image using Kaniko;
- pushes the image to Amazon ECR;
- updates the image tag in the GitOps repository.

The Jenkins job and its SSH credential were configured through the Jenkins interface.

## **7. Argo CD Deployment**

Argo CD uses a separate GitOps repository:

`yulianakosenko/linux-administration-gitops`

The repository contains the Helm chart configuration and application deployment values.

Argo CD monitors the GitOps repository and synchronizes changes to the EKS cluster.

## **8. Monitoring and Autoscaling**

The `monitoring` namespace contains kube-prometheus-stack components, including Prometheus, Grafana, Node Exporter and kube-state-metrics.

Metrics Server provides resource metrics for Kubernetes workloads.

The Django application has a Horizontal Pod Autoscaler (HPA) configured with:

- minimum replicas: 2;
- maximum replicas: 6;
- CPU utilization target: 70%.

### **Grafana access**

```
kubectl port-forward svc/kube-prometheus-stack-grafana 3000:80 -n monitoring
```

Open `http://localhost:3000` in a browser.

### **Monitoring limitation**

At the time of project verification, Node Exporter was ready on 2 of the 3 EKS nodes. One Node Exporter Pod remained Pending because of node pod-capacity limits. Therefore, node-level metrics were available only for two nodes.

## **9. Verification Results**

The following results were verified in the deployed environment:

| Area           | Verification result                                |
| -------------- | -------------------------------------------------- |
| EKS            | 3 worker nodes in Ready state                      |
| Jenkins        | Pipeline build completed successfully              |
| ECR            | Django image successfully pushed                   |
| GitOps         | Jenkins successfully updated the GitOps repository |
| Argo CD        | Application status: Synced / Healthy               |
| Django         | 2 application Pods Running                         |
| PostgreSQL     | Database Pod Running                               |
| HPA            | Configured: 2–6 replicas, CPU target 70%           |
| Metrics Server | Pod CPU and memory metrics available               |
| Grafana        | Dashboards displaying monitoring metrics           |
| Node Exporter  | 2 of 3 nodes ready; 1 Pod Pending                  |

HPA configuration and metric availability were verified. Scaling behavior under load was not tested.

## **10. Security and State Management**

- Application and database resources are deployed within the configured VPC.
- RDS is configured as private and encrypted.
- Database access is restricted through security group rules.
- IAM roles are used for workload permissions.
- Terraform state is stored in the configured remote backend.
- Passwords, Terraform state files, plans, environment files and SSH private keys must not be committed to the repository.

The shared Terraform backend is also used by other Terraform states. Do not delete the backend bucket or lock table as part of this project's cleanup.

## **11. Cleanup**

Before removing project infrastructure, review all resources and their dependencies.

Do not run `terraform destroy` against shared infrastructure or the shared Terraform backend. Any cleanup must be planned so that resources used by other Terraform states are preserved.

```

```