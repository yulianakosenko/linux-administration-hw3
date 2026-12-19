$ErrorActionPreference = "Stop"

$privateKey = "$HOME\.ssh\argocd-gitops"

if (-not (Test-Path $privateKey)) {
    throw "SSH private key not found: $privateKey"
}

kubectl create secret generic gitops-repository `
  --namespace argocd `
  --from-literal=type=git `
  --from-literal=url=git@github.com:yulianakosenko/linux-administration-gitops.git `
  --from-file=sshPrivateKey=$privateKey `
  --dry-run=client -o yaml |
  kubectl apply -f -

kubectl label secret gitops-repository `
  --namespace argocd `
  argocd.argoproj.io/secret-type=repository `
  --overwrite
