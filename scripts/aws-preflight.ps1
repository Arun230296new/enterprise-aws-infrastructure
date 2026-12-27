$ErrorActionPreference = "Stop"

Write-Host "Checking AWS CLI..."
if (-not (Get-Command aws -ErrorAction SilentlyContinue)) {
    throw "AWS CLI is not installed."
}

Write-Host "Checking Terraform..."
if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    throw "Terraform is not installed."
}

Write-Host "`nTerraform version:"
terraform version

Write-Host "`nAWS identity:"
aws sts get-caller-identity

if ($LASTEXITCODE -ne 0) {
    throw "AWS authentication failed."
}

Write-Host "`nConfigured AWS region:"
aws configure get region

Write-Host "`nPreflight completed. No AWS resources were changed."
