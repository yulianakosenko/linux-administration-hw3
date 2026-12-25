# DevOps CI/CD Final Project — Yuliya Kostenko

## 1. Project Overview

This project implements an AWS-based CI/CD infrastructure for deploying
a Django application to Amazon EKS.

Terraform is used for Infrastructure as Code. Jenkins builds and
publishes Docker images to Amazon ECR. Argo CD deploys application
updates from a separate GitOps repository. Prometheus and Grafana
provide monitoring.

## 2. Architecture

``` mermaid
flowchart TB
    Dev[Developer] --> Source[Source GitHub repository]
    Source --> Jenkins[Jenkins on EKS]
    Jenkins --> Kaniko[Kaniko build]
    Kaniko --> ECR[Amazon ECR]
    Jenkins --> GitOps[GitOps GitHub repository]
    GitOps --> Argo[Argo CD on EKS]
    Argo --> App[Django application Pods]
    App --> RDS[(Amazon RDS PostgreSQL)]
    EKS[Amazon EKS] --> Prom[Prometheus]
    Prom --> Grafana[Grafana]
    Metrics[Metrics Server] --> HPA[Horizontal Pod Autoscaler]
    HPA --> App
```

| Component             | Purpose                                          |
|-----------------------|--------------------------------------------------|
| AWS VPC               | Isolated network with public and private subnets |
| Amazon EKS            | Kubernetes cluster                               |
| Amazon ECR            | Container image registry                         |
| Amazon RDS PostgreSQL | Application database                             |
| Jenkins               | CI pipeline orchestration                        |
| Kaniko                | Container image build                            |
| Argo CD               | GitOps-based continuous deployment               |
| Helm                  | Kubernetes application packaging                 |
| Prometheus            | Metrics collection                               |
| Grafana               | Metrics visualization                            |
| Metrics Server        | Resource metrics and HPA support                 |
| Terraform             | Infrastructure as Code                           |

### CI/CD Workflow

1.  Code is stored in the source GitHub repository.
2.  Jenkins retrieves the Jenkinsfile and starts a Kubernetes agent.
3.  Kaniko builds the Django container image.
4.  The image is pushed to Amazon ECR and tagged with the Git commit
    SHA.
5.  Jenkins updates the image tag in the GitOps repository.
6.  Argo CD detects the GitOps change and synchronizes the application.
7.  Kubernetes runs the updated Django application.

## 3. Repository Structure

``` text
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
```

## 4. Infrastructure Deployment

### Prerequisites

- AWS CLI configured with the required permissions.
- Terraform.
- kubectl.
- Helm.
- Access to the configured remote Terraform backend.

### Terraform backend

The root project and `cluster-addons` use separate state keys in the
same remote backend:

- S3 bucket: `terraform-iac-state-09143383`
- DynamoDB lock table: `terraform-iac-locks`
- Region: `eu-central-1`
- Root state key: `lesson-8-9/terraform.tfstate`
- Cluster add-ons state key:
  `lesson-8-9/cluster-addons/terraform.tfstate`

The `modules/s3-backend` module exists in the repository but is not
called by the root configuration. Therefore, the backend resources must
be created before running `terraform init`.

For a new environment, create the S3 bucket and DynamoDB table first.
Use the same names and region as the backend configuration, and run
these commands only if the resources do not already exist:

``` powershell
aws s3api create-bucket --bucket terraform-iac-state-09143383 --region eu-central-1 --create-bucket-configuration LocationConstraint=eu-central-1

aws s3api put-public-access-block --bucket terraform-iac-state-09143383 --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

aws s3api put-bucket-versioning --bucket terraform-iac-state-09143383 --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption --bucket terraform-iac-state-09143383 --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

aws dynamodb create-table --table-name terraform-iac-locks --attribute-definitions AttributeName=LockID,AttributeType=S --key-schema AttributeName=LockID,KeyType=HASH --billing-mode PAY_PER_REQUEST --region eu-central-1

aws dynamodb wait table-exists --table-name terraform-iac-locks --region eu-central-1
```

If the bucket or table already exists, verify that it is the intended
backend resource. Do not delete or recreate existing shared backend
resources.

### Initialize and validate Terraform

Run these commands from the repository root.

The RDS master password is supplied through the sensitive Terraform
variable `TF_VAR_db_master_password`. Enter the password locally; do not
put it in source control.

``` powershell
$securePassword = Read-Host "RDS master password" -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
try {
    $env:TF_VAR_db_master_password = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
} finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
}

terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
```

Review the Terraform plan before applying.

``` powershell
terraform apply
```

The root Terraform configuration provisions the VPC, EKS, ECR, RDS and
related IAM resources.

After deployment, read the outputs required by the application and
cluster add-ons:

``` powershell
$rdsEndpoint = terraform output -raw rds_endpoint
$jenkinsRoleArn = terraform output -raw jenkins_kaniko_role_arn
```

`rds_endpoint` is the PostgreSQL RDS hostname (without the port). The
application must receive this value as `DB_HOST`; the PostgreSQL port is
`5432`.

### Configure Kubernetes access

``` powershell
aws eks update-kubeconfig --region eu-central-1 --name lesson-8-9-eks
kubectl get nodes
```

### Deploy cluster add-ons

The `cluster-addons` Terraform state requires the IAM role ARN created
by the root state. Pass it through `TF_VAR_jenkins_kaniko_role_arn`:

``` powershell
$env:TF_VAR_jenkins_kaniko_role_arn = $jenkinsRoleArn

Set-Location .\cluster-addons
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
```

Review the plan before applying:

``` powershell
terraform apply
```

The add-ons configuration installs Jenkins, Argo CD, monitoring
components, Metrics Server and the EBS CSI storage configuration.

After deployment, clear the environment variable and return to the
repository root:

``` powershell
Remove-Item Env:TF_VAR_jenkins_kaniko_role_arn -ErrorAction SilentlyContinue
Set-Location ..
```

## 5. Application Configuration

The Django application source code is located in `Django/` and is
packaged using its Dockerfile.

The Kubernetes application chart is located in `charts/django-app/`.

### RDS endpoint configuration

The root Terraform state exports the database hostname:

``` powershell
$rdsEndpoint = terraform output -raw rds_endpoint
```

The source chart’s `charts/django-app/values.yaml` contains
`CHANGE_ME_RDS_ENDPOINT` as a placeholder. The deployed application
values are maintained in the separate GitOps repository:

`yulianakosenko/linux-administration-gitops`

In the GitOps repository, set `env.DB_HOST` in the deployed chart values
to the exact value returned by `terraform output -raw rds_endpoint`. The
relevant values are:

``` yaml
env:
  DB_NAME: django_db
  DB_USER: django_app
  DB_HOST: <rds_endpoint output>
  DB_PORT: "5432"
```

The chart template `charts/django-app/templates/configmap.yaml` maps
`.Values.env.DB_HOST` to the container environment variable `DB_HOST`.
The value flow is:

`Terraform output rds_endpoint` → GitOps Helm values `env.DB_HOST` →
Helm ConfigMap → Django application Pod.

Commit and push the updated GitOps values. Argo CD then detects the
change and synchronizes the application. Do not commit database
passwords or other secrets to Git.

The application uses the restricted database user `django_app`. It does
not use the RDS master account `dbadmin`.

### Create the Kubernetes Secret

The application uses a Kubernetes Secret named `django-app-secret` for
the Django secret key and database password.

Create the namespace if it does not exist:

``` powershell
kubectl create namespace django-app --dry-run=client -o yaml | kubectl apply -f -
```

Generate the Django secret key and enter the password of the restricted
PostgreSQL user `django_app`:

``` powershell
$djangoSecretKey = python -c "import secrets; print(secrets.token_urlsafe(50))"
$secureDbPassword = Read-Host "Password for PostgreSQL user django_app" -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureDbPassword)
try {
    $plainDbPassword = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
    kubectl create secret generic django-app-secret --namespace django-app --from-literal=DJANGO_SECRET_KEY=$djangoSecretKey --from-literal=DB_PASSWORD=$plainDbPassword --dry-run=client -o yaml | kubectl apply -f -
} finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
    Remove-Variable plainDbPassword -ErrorAction SilentlyContinue
    Remove-Variable secureDbPassword -ErrorAction SilentlyContinue
}
```

The Secret contains `DJANGO_SECRET_KEY` and `DB_PASSWORD`. Never commit
these values to Git.

## 6. Jenkins CI

The Jenkins Pipeline job is named `django-ci`.

Configure the job through the Jenkins interface with the following
settings:

| Setting          | Value                                                            |
|------------------|------------------------------------------------------------------|
| Item name        | `django-ci`                                                      |
| Type             | Pipeline                                                         |
| Definition       | Pipeline script from SCM                                         |
| SCM              | Git                                                              |
| Repository URL   | `https://github.com/yulianakosenko/linux-administration-hw3.git` |
| Credentials      | `- none -` (source repository is public)                         |
| Branch specifier | `*/final-project`                                                |
| Script Path      | `Django/Jenkinsfile`                                             |

The GitOps SSH credential is configured separately in Jenkins:

- Kind: SSH Username with private key
- ID: `jenkins-gitops-ssh`
- Username: `git`
- Scope: Global

The pipeline checks out the source code, builds the Django image using
Kaniko, pushes the image to Amazon ECR using the `jenkins-kaniko`
service account and IRSA role, and updates the image tag in the GitOps
repository.

### Jenkins initial administrator password

If the initial Jenkins administrator password is required, retrieve it
from the Jenkins controller:

``` powershell
kubectl exec --namespace jenkins -it svc/jenkins -c jenkins -- /bin/cat /run/secrets/additional/chart-admin-password
```

## 7. Argo CD Deployment

Argo CD uses a separate GitOps repository:

`yulianakosenko/linux-administration-gitops`

The repository contains the Helm chart configuration and application
deployment values.

The Argo CD repository uses a dedicated SSH deploy key. The private key
is expected at:

`$HOME\.ssh\argocd-gitops`

Add the corresponding public key to the GitOps GitHub repository as a
read-only deploy key.

After Argo CD is installed and the `argocd` namespace exists, run the
repository configuration script from the project root:

``` powershell
.\argocd\configure-repository.ps1
```

The script creates and labels the Kubernetes repository Secret
`gitops-repository`. The private key is read from the local file and is
not stored in the repository.

Argo CD monitors the GitOps repository and synchronizes changes to the
EKS cluster.

## 8. Monitoring and Autoscaling

The `monitoring` namespace contains kube-prometheus-stack components,
including Prometheus, Grafana, Node Exporter and kube-state-metrics.

Metrics Server provides resource metrics for Kubernetes workloads.

The Django application has a Horizontal Pod Autoscaler (HPA) configured
with:

- minimum replicas: 2;
- maximum replicas: 6;
- CPU utilization target: 70%.

### Check Kubernetes resources

``` powershell
kubectl get all -n jenkins
kubectl get all -n argocd
kubectl get all -n monitoring
```

### Jenkins access

``` powershell
kubectl port-forward svc/jenkins 8080:8080 -n jenkins
```

Open `http://localhost:8080`.

### Argo CD access

``` powershell
kubectl port-forward svc/argocd-server 8081:443 -n argocd
```

Open `https://localhost:8081`.

### Grafana access

``` powershell
kubectl port-forward svc/kube-prometheus-stack-grafana 3000:80 -n monitoring
```

Open `http://localhost:3000` in a browser.

### Monitoring limitation

At the time of project verification, Node Exporter was ready on 2 of the
3 EKS nodes. One Node Exporter Pod remained Pending because of node
pod-capacity limits. Therefore, node-level metrics were available only
for two nodes.

## 9. Verification Results

The following results were verified in the deployed environment:

| Area           | Verification result                                                 |
|----------------|---------------------------------------------------------------------|
| EKS            | 3 worker nodes in Ready state                                       |
| Jenkins        | Pipeline build completed successfully                               |
| ECR            | Django image successfully pushed                                    |
| GitOps         | Jenkins successfully updated the GitOps repository                  |
| Argo CD        | Application status: Synced / Healthy                                |
| Django         | 2 application Pods Running                                          |
| PostgreSQL     | Amazon RDS PostgreSQL database; it does not run as a Kubernetes Pod |
| HPA            | Configured: 2–6 replicas, CPU target 70%                            |
| Metrics Server | Pod CPU and memory metrics available                                |
| Grafana        | Dashboards displaying monitoring metrics                            |
| Node Exporter  | 2 of 3 nodes ready; 1 Pod Pending                                   |

HPA configuration and metric availability were verified. Scaling
behavior under load was not tested.

## 10. Security and State Management

- Application and database resources are deployed within the configured
  VPC.
- RDS is configured as private and encrypted.
- Database access is restricted through security group rules.
- IAM roles are used for workload permissions.
- Terraform state is stored in the configured remote backend.
- Passwords, Terraform state files, plans, environment files and SSH
  private keys must not be committed to the repository.

The shared Terraform backend is also used by other Terraform states. Do
not delete the backend bucket or lock table as part of this project’s
cleanup.

## 11. Cleanup

Before removing project infrastructure, review all resources and their
dependencies.

The intended Terraform cleanup order is:

1.  From `cluster-addons/`, review and destroy the cluster add-ons
    first. This removes Jenkins, Argo CD and monitoring resources from
    the EKS cluster.
2.  Prepare the RDS instance for deletion. Its current configuration has
    deletion protection enabled and requires a final snapshot. Before
    destroying the root infrastructure, deletion protection must be
    disabled and a unique `final_snapshot_identifier` must be
    configured. Review and apply this RDS configuration change
    deliberately, and confirm the final snapshot requirements.
3.  From the repository root, review the destroy plan and destroy the
    root infrastructure only after the RDS snapshot and dependencies
    have been handled.
4.  Preserve the shared S3 backend bucket `terraform-iac-state-09143383`
    and DynamoDB lock table `terraform-iac-locks`. They are used by both
    Terraform states and must not be deleted during project cleanup.

Commands for planning destruction (do not run without reviewing and
approving the plans):

``` powershell
# First: cluster add-ons
Set-Location .\cluster-addons
terraform plan -destroy

# Then, only after RDS deletion protection and final snapshot settings
# have been handled: root infrastructure
Set-Location ..
terraform plan -destroy
```

Do not destroy the shared Terraform backend resources.
