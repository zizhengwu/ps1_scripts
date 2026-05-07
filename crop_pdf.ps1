param(
    [Parameter(Mandatory = $true, Position = 0, ValueFromRemainingArguments = $true)]
    [string[]]$FilePath
)

$exe = 'C:\Users\zizheng\Applications\pdfCropMargins\Scripts\pdf-crop-margins.exe'

if (-not (Test-Path -LiteralPath $exe)) {
    throw "EXE not found: $exe"
}

$hadError = $false

foreach ($path in $FilePath) {
    try {
        $resolvedPath = (Resolve-Path -LiteralPath $path -ErrorAction Stop).Path

        if ([System.IO.Path]::GetExtension($resolvedPath) -ne '.pdf') {
            Write-Warning "Skipping non-PDF file: $resolvedPath"
            continue
        }

        Write-Host "Processing: $resolvedPath"
        & $exe -c m -p 0 -t 254 -x 1200 -y 1200 -cs -a -0.1 -- $resolvedPath

        if ($LASTEXITCODE -ne 0) {
            Write-Error "pdf-crop-margins failed for: $resolvedPath"
            $hadError = $true
        }
    }
    catch {
        Write-Error "Could not resolve path: $path"
        $hadError = $true
    }
}

Write-Host "Finished. Press any key to close..."
[void][Console]::ReadKey($true)

if ($hadError) {
    exit 1
}