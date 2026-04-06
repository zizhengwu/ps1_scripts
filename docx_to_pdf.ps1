param(
    [Parameter(Mandatory = $true, Position = 0, ValueFromRemainingArguments = $true)]
    [string[]]$InputPath
)

$wdFormatPDF = 17
$word = $null

try {
    $word = New-Object -ComObject Word.Application
    $word.Visible = $false
    $word.DisplayAlerts = 0

    foreach ($path in $InputPath) {
        $resolvedInput = (Resolve-Path $path).Path
        $outputPath = [System.IO.Path]::ChangeExtension($resolvedInput, ".pdf")

        $doc = $null
        try {
            $doc = $word.Documents.Open($resolvedInput, $false, $true)
            $doc.SaveAs([ref]$outputPath, [ref]$wdFormatPDF)
            Write-Host "PDF created: $outputPath"
        }
        finally {
            if ($doc -ne $null) {
                $doc.Close($false)
                [System.Runtime.Interopservices.Marshal]::ReleaseComObject($doc) | Out-Null
            }
        }
    }
}
catch {
    Write-Error "Conversion failed: $($_.Exception.Message)"
}
finally {
    if ($word -ne $null) {
        $word.Quit()
        [System.Runtime.Interopservices.Marshal]::ReleaseComObject($word) | Out-Null
    }

    [GC]::Collect()
    [GC]::WaitForPendingFinalizers()
}