Write-Host "=== LOCAL DEV VALIDATION ==="

Write-Host "`n[Git]"
git status

Write-Host "`n[Docker]"
docker --version

Write-Host "`n[Kubernetes]"
kubectl version --client

Write-Host "`n[Helm]"
helm version

Write-Host "`n[Ollama]"
ollama list

Write-Host "`n[Node]"
node -v

Write-Host "`n[Python]"
python --version

Write-Host "`n[VS Code Extensions]"
code --list-extensions

Write-Host "`nValidation completed."