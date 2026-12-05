# Installs the local git hooks from .pre-commit-config.yaml (pre-commit and pre-push).
# Run once after cloning, and again whenever .pre-commit-config.yaml changes.
$ErrorActionPreference = 'Stop'

Push-Location (Split-Path $PSScriptRoot -Parent)
try {
    pre-commit install
    if ($LASTEXITCODE -eq 0) { pre-commit install-hooks }
}
finally {
    Pop-Location
}
exit $LASTEXITCODE
