$ErrorActionPreference = "Stop"

$root = Join-Path $PSScriptRoot ".."
$terraformRoot = Join-Path $root "terraform"

$requiredFiles = @(
    "platform/shared/versions.tf",
    "platform/shared/providers.tf",
    "platform/shared/locals.tf",
    "platform/shared/variables.tf",
    "bootstrap/versions.tf",
    "bootstrap/variables.tf",
    "bootstrap/main.tf",
    "bootstrap/outputs.tf",
    "modules/networking/main.tf",
    "modules/networking/variables.tf",
    "modules/networking/outputs.tf",
    "modules/security/main.tf",
    "modules/security/variables.tf",
    "modules/security/outputs.tf",
    "modules/eks/main.tf",
    "modules/eks/variables.tf",
    "modules/eks/outputs.tf",
    "modules/iam/main.tf",
    "modules/iam/variables.tf",
    "modules/iam/outputs.tf",
    "modules/ecr/main.tf",
    "modules/ecr/variables.tf",
    "modules/ecr/outputs.tf",
    "modules/rds/main.tf",
    "modules/rds/variables.tf",
    "modules/rds/outputs.tf",
    "modules/secrets/main.tf",
    "modules/secrets/variables.tf",
    "modules/secrets/outputs.tf",
    "modules/cdn/main.tf",
    "modules/cdn/variables.tf",
    "modules/cdn/outputs.tf",
    "modules/monitoring/main.tf",
    "modules/monitoring/variables.tf",
    "modules/monitoring/outputs.tf"
)

$missing = @()

foreach ($file in $requiredFiles) {
    $path = Join-Path $terraformRoot $file

    if (-not (Test-Path $path)) {
        $missing += $file
    }
}

if ($missing.Count -gt 0) {
    Write-Host "Missing Terraform files:"
    $missing | ForEach-Object { Write-Host " - $_" }
    exit 1
}

Write-Host "All required Terraform module files are present."
