# Lesson 8–9 — CI/CD with Jenkins, Amazon ECR and Argo CD

## Project overview

This project implements an automated CI/CD pipeline for a Django application.

Workflow:
1. Jenkins checks out the Django source code.
2. Kaniko builds the Docker image inside a Kubernetes agent.
3. The image is pushed to Amazon ECR.
4. Jenkins updates the image tag in the separate GitOps repository.
5. Jenkins pushes the change to the main branch.
6. Argo CD detects the change and automatically synchronizes the application.

```mermaid
flowchart LR
    A["Developer pushes code"] --> B["GitHub source repository"]
    B --> C["Jenkins pipeline"]
    C --> D["Kaniko builds Docker image"]
    D --> E["Amazon ECR"]
    C --> F["Update image tag in GitOps repository"]
    F --> G["Argo CD detects Git change"]
    E --> H["Kubernetes pulls image"]
    G --> I["Helm chart synchronization"]
    I --> H
    H --> J["Django application on EKS"]
```

## Project structure

- `main.tf`, `backend.tf`, `provider.tf`, `versions.tf`, `outputs.tf` — Terraform configuration.
- `modules/s3-backend` — S3 and DynamoDB backend resources.
- `modules/vpc` — VPC and networking.
- `modules/ecr` — Amazon ECR repository.
- `modules/eks` — EKS cluster and EBS CSI Driver.
- `modules/jenkins` — Jenkins Helm installation and JCasC configuration.
- `modules/argo_cd` — Argo CD Helm installation and App-of-Apps Helm chart.
- `cluster-addons` — Kubernetes add-ons configuration.
- `charts/django-app` — Django Helm chart.
- `django-docker` — Django application and Dockerfile.
- `argocd` — Argo CD repository configuration script.
- `Jenkinsfile` — CI/CD pipeline.

GitOps repository:

https://github.com/yulianakosenko/linux-administration-gitops

## Prerequisites

- AWS CLI configured
- Terraform 1.10 or newer
- kubectl
- Helm
- Git
- Access to the GitHub repositories
- Jenkins SSH private key at `$HOME\.ssh\jenkins-gitops`
- Argo CD SSH private key at `$HOME\.ssh\argocd-gitops`

The Jenkins key must have write access to the GitOps repository.

The Argo CD key must have read access to the GitOps repository.

Use separate SSH keys for Jenkins and Argo CD.

Never commit private keys or real application credentials to Git.

## Infrastructure deployment

The S3 bucket and DynamoDB table configured as the Terraform backend already exist. Do not recreate them or run the backend bootstrap configuration without reconciling Terraform state ownership.

From the `lesson-8-9` directory:

```powershell
terraform init
terraform validate
terraform plan
```

Review the plan and estimated AWS costs. Apply only after approval:

```powershell
terraform apply
```

After EKS deployment, configure kubectl and verify the cluster:

```powershell
aws eks update-kubeconfig --region eu-central-1 --name lesson-8-9-eks
kubectl get nodes
```

## Prepare Kubernetes Secrets

Create the Jenkins namespace and SSH Secret before deploying the Kubernetes add-ons. This ensures the Jenkins Pod can start with its GitOps credential available. The private key is stored in Kubernetes Secret, not in Terraform configuration or state.

```powershell
kubectl create namespace jenkins --dry-run=client -o yaml | kubectl apply -f -

kubectl create secret generic jenkins-gitops-ssh `
  --namespace jenkins `
  --from-file=GITOPS_SSH_PRIVATE_KEY="$HOME\.ssh\jenkins-gitops" `
  --dry-run=client -o yaml | kubectl apply -f -

kubectl get secret jenkins-gitops-ssh -n jenkins
```

Prepare the Argo CD repository Secret before installing the App-of-Apps chart. Create the namespace and run the existing script while the EKS cluster is available:

```powershell
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
.\argocd\configure-repository.ps1
```

The script creates the `gitops-repository` Secret using the separate Argo CD private key at `$HOME\.ssh\argocd-gitops`. The key must have read access to the GitOps repository. Do not commit the private key.

Create the Django namespace and application Secret before Argo CD starts synchronizing the application:

```powershell
kubectl create namespace django-app --dry-run=client -o yaml | kubectl apply -f -

kubectl create secret generic django-app-secret `
  --namespace django-app `
  --from-literal=DJANGO_SECRET_KEY='<GENERATE_A_SECRET_KEY>' `
  --from-literal=DB_PASSWORD='<STRONG_DATABASE_PASSWORD>'
```

Replace both placeholders with actual secret values. Do not commit real credentials to Git.

## Kubernetes add-ons deployment

Run these commands from the `lesson-8-9` directory:

```powershell
Set-Location .\cluster-addons
terraform init
terraform validate

$roleArn = (terraform -chdir=.. output -raw jenkins_kaniko_role_arn)
terraform plan "-var=jenkins_kaniko_role_arn=$roleArn"
```

Review the plan and estimated AWS costs. Apply only after approval:

```powershell
terraform apply "-var=jenkins_kaniko_role_arn=$roleArn"
```

Terraform installs Jenkins, Argo CD, Metrics Server and the App-of-Apps Helm chart. The App-of-Apps chart creates the `django-app` Argo CD Application.

The repository Secret and Django namespace/Secret are prepared before this apply so that Argo CD can access the repository and the application can consume its Secret during synchronization.

## Jenkins configuration

The Jenkins Pipeline job `django-ci` and the SSH credential `jenkins-gitops-ssh` are configured automatically through Jenkins Configuration as Code (JCasC). No manual Pipeline job creation is required.

Port-forward Jenkins:

```powershell
kubectl port-forward svc/jenkins 8080:8080 -n jenkins
```

Open http://localhost:8080 and run the `django-ci` pipeline.

The Jenkins SSH key must have write access to the GitOps repository because the pipeline pushes image tag updates. Do not commit the private key to Git.

## Argo CD configuration

The App-of-Apps Helm chart and the `django-app` Application are deployed automatically through Terraform. Do not manually apply `argocd\application.yaml`.

Retrieve the initial Argo CD admin password:

```powershell
$encoded = kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}'
[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($encoded))
```

Port-forward the Argo CD UI:

```powershell
kubectl port-forward svc/argocd-server 8081:443 -n argocd
```

Open https://localhost:8081.

## CI/CD verification

Verify that:

- Jenkins checks out the source code.
- Kaniko builds the Docker image.
- The image is pushed to ECR using the Git commit SHA as its tag.
- Jenkins updates the image tag in the GitOps repository.
- The change is pushed to the main branch.
- Argo CD detects and synchronizes the change.
- The `django-app` Application reaches `Synced` and `Healthy` status.
- Django application resources appear in the `django-app` namespace.

Useful verification commands:

```powershell
kubectl get applications -n argocd
kubectl get application django-app -n argocd -o jsonpath='{.status.sync.status}{" / "}{.status.health.status}'
kubectl get pods -n django-app
kubectl rollout status deployment/django-app-django-app -n django-app
```

## Monitoring

Port-forward Grafana:

```powershell
kubectl port-forward svc/grafana 3000:80 -n monitoring
```

Open http://localhost:3000 and verify that metrics are available in the configured dashboards.

## Cleanup

Review Terraform destroy plans before removing resources.

Remove application and add-on resources before the underlying infrastructure.

Do not destroy the shared Terraform backend bucket or DynamoDB lock table. They are used by other Terraform state files.