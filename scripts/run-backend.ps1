# Starts the Django development server on http://127.0.0.1:8000.
$ErrorActionPreference = 'Stop'

Push-Location (Join-Path (Split-Path $PSScriptRoot -Parent) 'backend')
try {
    uv run --frozen python manage.py runserver 127.0.0.1:8000
}
finally {
    Pop-Location
}
