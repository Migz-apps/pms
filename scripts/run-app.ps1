# Runs the app on the phone connected by USB, talking to the local API.
# Start the backend first (scripts/run-backend.ps1) in another terminal.
param(
    [string]$ApiBaseUrl = 'http://127.0.0.1:8000'
)
$ErrorActionPreference = 'Stop'
$apiPort = 8000

$adbList = adb devices
if ($adbList | Select-String -Pattern "`tunauthorized$") {
    Write-Host 'Phone found but not authorized. Unlock it and tap "Allow" on the "Allow USB debugging?" prompt, then run this again.'
    exit 1
}
if (-not ($adbList | Select-String -Pattern "`tdevice$")) {
    Write-Host 'No phone detected. Connect your phone by USB (USB debugging on), accept the prompt, then run this again.'
    exit 1
}

# Lets the phone reach the PC's 127.0.0.1:8000 over the USB cable.
adb reverse "tcp:$apiPort" "tcp:$apiPort" | Out-Null
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# Android builds compile SQLite from source (github.com, its usual source, is blocked here).
python (Join-Path $PSScriptRoot 'get_sqlite.py')
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# Push/Pop keeps the terminal in the folder it was started from.
Push-Location (Join-Path (Split-Path $PSScriptRoot -Parent) 'app')
try {
    $defines = @("--dart-define=API_BASE_URL=$ApiBaseUrl")
    # Firebase settings for push notifications (git-ignored, see README); without
    # them the app runs with its inbox only.
    if (Test-Path 'firebase.json') { $defines += '--dart-define-from-file=firebase.json' }
    flutter run @defines
}
finally {
    Pop-Location
}
exit $LASTEXITCODE
