param(
    [int]$Port = 8501
)

$ErrorActionPreference = "Stop"

# Move to the script directory
Set-Location -Path $PSScriptRoot

# Ensure virtual environment exists
$venvActivate = Join-Path $PSScriptRoot "venv\Scripts\Activate.ps1"
if (-not (Test-Path $venvActivate)) {
    Write-Host "Virtual environment not found. Creating one..." -ForegroundColor Yellow
    python -m venv venv
}

# Activate venv
. $venvActivate

# Stop any existing Streamlit process on the port
$tcp = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
if ($tcp) {
    try { Stop-Process -Id $tcp.OwningProcess -Force } catch {}
}

# Disable usage stats prompt
$env:STREAMLIT_BROWSER_GATHER_USAGE_STATS = "false"

# Start Streamlit
streamlit run app.py --server.headless true --server.port $Port --browser.gatherUsageStats false