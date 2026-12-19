$ErrorActionPreference = "Stop"

 $privateKey = "$HOME\.ssh\argocd-gitops"
if (-not (Test-Path -LiteralPath $privateKey -PathType Leaf)) {
    throw "SSH private key not found: $privateKey"
}

 $manifest = & kubectl create secret generic gitops-repository --namespace argocd --from-literal=type=git --from-literal=url=git@github.com:yulianakosenko/linux-administration-gitops.git "--from-file=sshPrivateKey=$privateKey" --dry-run=client -o yaml
if ($LASTEXITCODE -ne 0) {
    throw "Failed to generate Kubernetes Secret manifest."
}

 $manifest | & kubectl apply -f -
if ($LASTEXITCODE -ne 0) {
    throw "Failed to apply GitOps repository Secret."
}

 & kubectl label secret gitops-repository --namespace argocd argocd.argoproj.io/secret-type=repository --overwrite
if ($LASTEXITCODE -ne 0) {
    throw "Failed to label GitOps repository Secret."
}

Write-Host "Argo CD GitOps repository Secret configured successfully."
