$ErrorActionPreference = 'Stop'
$backendPath = Join-Path $PSScriptRoot '..\backend'
$pythonPath = Join-Path $backendPath '.venv\Scripts\python.exe'
if (-not (Test-Path -LiteralPath $pythonPath)) {
    throw 'The backend Python environment is missing. Complete backend setup first.'
}
Push-Location $backendPath
try {
    New-Item -ItemType Directory -Force logs | Out-Null
    & $pythonPath manage.py check
    if ($LASTEXITCODE -ne 0) { throw 'Django configuration check failed.' }
    & $pythonPath manage.py migrate --check
    if ($LASTEXITCODE -ne 0) { throw 'Database migrations are pending. Review and apply them before starting.' }
    & $pythonPath manage.py runserver 127.0.0.1:8000 --noreload
} finally {
    Pop-Location
}
