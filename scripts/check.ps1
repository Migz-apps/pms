# Runs every check that CI runs. Everything must pass before a branch is pushed.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$script:failed = @()

function Invoke-Check {
    param([string]$Name, [string]$Directory, [scriptblock]$Command)
    Write-Host "==> $Name" -ForegroundColor Cyan
    Push-Location (Join-Path $root $Directory)
    try {
        & $Command
        if ($LASTEXITCODE -ne 0) { $script:failed += $Name }
    }
    finally {
        Pop-Location
    }
}

function Get-CodeFiles {
    $extensions = '.py', '.dart', '.ps1', '.yaml', '.yml', '.toml'
    # Generated code (*.g.dart, app/lib/l10n/generated) is exempt, like platform folders.
    $skip = '\\(\.git|\.venv|\.dart_tool|build|\.ruff_cache|\.pytest_cache)\\|\\app\\(android|ios|web)\\|\\app\\lib\\l10n\\generated\\|\.g\.dart$'
    Get-ChildItem -Path $root -Recurse -File -Force |
        Where-Object { $_.Extension -in $extensions -and $_.FullName -notmatch $skip } |
        ForEach-Object { $_.FullName }
}

Invoke-Check 'Secrets in uncommitted changes' '.' { gitleaks git --pre-commit --redact --no-banner }
Invoke-Check 'Secrets in branch commits' '.' { gitleaks git --redact --no-banner --log-opts="origin/main..HEAD" }
Invoke-Check 'Max 300 lines per code file' '.' { Get-CodeFiles | python scripts/hooks/check_file_length.py - }

Invoke-Check 'Backend lint (ruff)' 'backend' { uv run --frozen ruff check . }
Invoke-Check 'Backend format (ruff)' 'backend' { uv run --frozen ruff format --check . }
# CVE-2026-137940: Pillow ImageMath crash, no fixed release yet; the backend never uses ImageMath.
# Remove the exception when Pillow publishes a fix (same line in .github/workflows/backend.yml).
Invoke-Check 'Backend dependency audit (pip-audit)' 'backend' { uv run --frozen pip-audit --skip-editable --ignore-vuln CVE-2026-137940 }
Invoke-Check 'Backend tests (pytest)' 'backend' { uv run --frozen pytest -q }

Invoke-Check 'App format (dart)' 'app' { dart format --output=none --set-exit-if-changed lib test }
Invoke-Check 'App analysis (flutter analyze)' 'app' { flutter analyze }
Invoke-Check 'App tests (flutter test)' 'app' { flutter test }
# The platform console is a web app: code it uses must build for the web (no dart:io).
Invoke-Check 'Console web build' 'app' { flutter build web -t lib/main_console.dart }

if ($script:failed.Count -gt 0) {
    Write-Host "`nFAILED: $($script:failed -join ', ')" -ForegroundColor Red
    exit 1
}
Write-Host "`nAll checks passed." -ForegroundColor Green
