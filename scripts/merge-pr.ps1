# Merges a PR only when every CI check has passed (GitHub Free cannot enforce this
# on a private repo). Squash-merges, deletes the branch, then updates local main.
# Usage: scripts/merge-pr.ps1 -Number 12
param(
    [Parameter(Mandatory = $true)][int]$Number
)
$ErrorActionPreference = 'Stop'

$checks = gh pr checks $Number --json name,bucket | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
if (-not $checks) {
    Write-Host "PR #$Number has no CI checks yet. Refusing to merge."
    exit 1
}

$notPassing = @($checks | Where-Object { $_.bucket -notin @('pass', 'skipping') })
if ($notPassing.Count -gt 0) {
    Write-Host "Refusing to merge PR #${Number}: these checks are not green:"
    $notPassing | ForEach-Object { Write-Host "  - $($_.name): $($_.bucket)" }
    exit 1
}

gh pr merge $Number --squash --delete-branch
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

git switch main
git pull --ff-only
exit $LASTEXITCODE
