# Starts the Django development server on http://127.0.0.1:8000, with the push
# notification sender running beside it (every minute, as in production).
$ErrorActionPreference = 'Stop'

Push-Location (Join-Path (Split-Path $PSScriptRoot -Parent) 'backend')
try {
    $sender = Start-Process -NoNewWindow -PassThru -FilePath 'uv' `
        -ArgumentList 'run', '--frozen', 'python', 'manage.py', 'send_notifications', '--loop'
    uv run --frozen python manage.py runserver 127.0.0.1:8000
}
finally {
    # The whole tree: uv starts Python as a child process.
    if ($sender -and -not $sender.HasExited) { taskkill /PID $sender.Id /T /F | Out-Null }
    Pop-Location
}
