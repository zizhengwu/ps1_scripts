# Fix-NvidiaFrameView.ps1
# Run this script as Administrator

# --- Admin check ---
$principal = New-Object Security.Principal.WindowsPrincipal(
    [Security.Principal.WindowsIdentity]::GetCurrent()
)

if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "This script must be run as Administrator."
    exit 1
}

Write-Host "Looking for NVIDIA FrameView SDK service..." -ForegroundColor Cyan

# Try the most likely internal service name first
$service = Get-Service -Name "FvSvc" -ErrorAction SilentlyContinue

# Fall back to searching by display name if needed
if (-not $service) {
    $cimService = Get-CimInstance Win32_Service |
        Where-Object {
            $_.Name -eq "FvSvc" -or
            $_.DisplayName -like "*NVIDIA*FrameView*SDK*"
        } |
        Select-Object -First 1

    if ($cimService) {
        $service = Get-Service -Name $cimService.Name -ErrorAction SilentlyContinue
    }
}

if (-not $service) {
    Write-Error "NVIDIA FrameView SDK service was not found. You may need to reinstall/update the NVIDIA app or driver."
    exit 2
}

Write-Host "Found service:" $service.DisplayName "(`$($service.Name)`)" -ForegroundColor Green

try {
    # Set startup type to Automatic
    Set-Service -Name $service.Name -StartupType Automatic
    Write-Host "Startup type set to Automatic." -ForegroundColor Green
}
catch {
    Write-Error "Failed to set startup type to Automatic. $_"
    exit 3
}

try {
    if ($service.Status -eq 'Running') {
        Write-Host "Service is running. Restarting it..." -ForegroundColor Yellow
        Restart-Service -Name $service.Name -Force -ErrorAction Stop
    }
    else {
        Write-Host "Service is not running. Starting it..." -ForegroundColor Yellow
        Start-Service -Name $service.Name -ErrorAction Stop
    }

    Start-Sleep -Seconds 2

    $updatedService = Get-Service -Name $service.Name
    Write-Host "Done. Current status: $($updatedService.Status)" -ForegroundColor Green
}
catch {
    Write-Error "Failed to restart/start the service. $_"
    exit 4
}