# mv_and_junk.ps1 C:\Path\To\Folder D:\New\Location
param(
    [Parameter(Mandatory, Position=0)]
    [string]$Source,
    [Parameter(Mandatory, Position=1)]
    [string]$Destination
)

$src = (Resolve-Path $Source -ErrorAction Stop).ProviderPath.TrimEnd('\\')
$dst = [IO.Path]::GetFullPath($Destination).TrimEnd('\\')

if (Test-Path $dst) { throw "Destination '$dst' already exists." }
if ($src -eq $dst) { throw 'Source and destination are the same.' }

# Ensure destination parent exists
$null = New-Item -ItemType Directory -Path (Split-Path $dst) -Force

# Move contents; show robocopy output for troubleshooting
& robocopy $src $dst /E /MOVE /COPYALL /R:3 /W:2 /TEE /NFL /NDL /NJH /NJS
$code = $LASTEXITCODE
if ($code -gt 1) { throw "Robocopy failed with code $code (see above)." }

# Create junction and report
New-Item -ItemType Junction -Path $src -Target $dst | Out-Null
Write-Host "Junction created:`n$src -> $dst"