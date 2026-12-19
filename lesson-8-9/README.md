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

- main.tf, backend.tf, provider.tf, versions.tf, outputs.tf — Terraform configuration.
- modules/s3-backend — S3 and DynamoDB backend resources.
- modules/vpc — VPC and networking.
- modules/ecr — Amazon ECR repository.
- modules/eks — EKS cluster and EBS CSI Driver.
- modules/jenkins — Jenkins Helm installation.
- modules/argo_cd — Argo CD Helm installation.
- cluster-addons — Kubernetes add-ons configuration.
- modules/argo_cd/charts/app-of-apps — Argo CD App-of-Apps Helm chart.
- charts/django-app — Django Helm chart.
- django-docker — Django application and Dockerfile.
- argocd — Argo CD configuration.
- Jenkinsfile — CI/CD pipeline.

GitOps repository:
https://github.com/yulianakosenko/linux-administration-gitops

## Prerequisites

- AWS CLI configured
- Terraform 1.10 or newer
- kubectl
- Helm
- Git
- Access to the GitHub repositories

## Infrastructure deployment

The S3 bucket and DynamoDB table configured as the Terraform backend already exist. Do not recreate them or run the backend bootstrap configuration without reconciling Terraform state ownership.

From the lesson-8-9 directory:

```powershell
terraform init
terraform validate
terraform plan
# Run apply only after reviewing the plan and approving the AWS costs.
terraform apply
```


After EKS deployment, configure kubectl:

aws eks update-kubeconfig --region eu-central-1 --name lesson-8-9-eks

Verify the cluster:

kubectl get nodes

Deploy the Kubernetes add-ons from the cluster-addons directory. Run these commands from the lesson-8-9 directory:

```powershell
cd .\cluster-addons
terraform init
terraform validate
$roleArn = (terraform -chdir=.. output -raw jenkins_kaniko_role_arn)
terraform plan "-var=jenkins_kaniko_role_arn=$roleArn"
terraform apply "-var=jenkins_kaniko_role_arn=$roleArn"
```

Review the plan and estimated AWS costs before approving terraform apply.

## Jenkins configuration

1. Open Jenkins.
2. Create a Pipeline job.
3. Configure the source repository and branch lesson-8-9.
4. Set the Script Path to lesson-8-9/Jenkinsfile.
5. Add an SSH private-key credential with ID jenkins-gitops-ssh. This key must have write access to the GitOps repository.
6. Run the pipeline.

The Jenkins SSH key is used to push image tag updates. Do not commit the private key to Git.

## Argo CD configuration

Configure access to the private GitOps repository using a separate Argo CD deploy key with read access. The private key must be available at $HOME\.ssh\argocd-gitops.

The Argo CD key is different from the Jenkins key. Do not commit either private key to Git.

Run the repository configuration script:

.\argocd\configure-repository.ps1


### Django Kubernetes Secret

Before the first Argo CD sync, create the application namespace and its Secret. Do not commit real credentials to Git.

The initial image tag in the GitOps values.yaml is v3. Ensure that this image already exists in ECR, or run the Jenkins pipeline first so it publishes an image and updates the GitOps tag.

```powershell
kubectl create namespace django-app
kubectl create secret generic django-app-secret --namespace django-app --from-literal=DJANGO_SECRET_KEY='<GENERATE_A_SECRET_KEY>' --from-literal=DB_PASSWORD='<STRONG_DATABASE_PASSWORD>'
```


Apply the Application manifest:

kubectl apply -f .\argocd\application.yaml

Check the application:

kubectl get applications -n argocd
kubectl get application django-app -n argocd -o jsonpath='{.status.sync.status}{" / "}{.status.health.status}'
kubectl get pods -n django-app
kubectl rollout status deployment/django-app-django-app -n django-app

## CI/CD verification

Verify that:

- Jenkins checks out the source code.
- Kaniko builds the Docker image.
- The image is pushed to ECR using the Git commit SHA as its tag.
- Jenkins updates the image tag in the GitOps repository.
- The change is pushed to the main branch.
- Argo CD detects and synchronizes the change.
- Django application resources appear in the django-app namespace.

## Cleanup

Review Terraform destroy plans before removing resources.

Remove application and add-on resources before the underlying infrastructure.

Do not destroy the shared Terraform backend bucket or DynamoDB lock table. They are used by other Terraform state files.
