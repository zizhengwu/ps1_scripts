$InputDir = "D:\no_backup_downloads" # Your torrent folder
$OutputDir = "D:\bms\pack" # Where you want to extract

# Test if 7z is available
$SevenZipAvailable = $null -ne (Get-Command 7z -ErrorAction SilentlyContinue)
if (-not $SevenZipAvailable) {
    Write-Host "7-Zip is not available. Please ensure it is installed and accessible from the command line."
    exit 1
}

# Get all immediate subdirectories that start with the specified prefix
$directories = Get-ChildItem -Path $InputDir -Directory |
               Where-Object { $_.Name -like "BeMusicSeeker difficulty tables BMS PACK*" } |
               Sort-Object Name

# List all directories and ask for confirmation
Write-Host "The following directories were found:"
$directories | ForEach-Object { Write-Host $_.FullName }
$confirmation = Read-Host "Do you want to proceed with extracting files from these directories? (Y/N)"

if ($confirmation -ne 'Y') {
	Write-Host "Extraction was canceled."
	exit 1
}

foreach ($dir in $directories) {
	# Find all .rar files in sorted order
	$rarFiles = Get-ChildItem -Path $dir.FullName -File -Recurse -Filter "*.rar" |
				Sort-Object FullName
	
	foreach ($rarFile in $rarFiles) {
		Write-Host "Extracting: $($rarFile.FullName)"
		& 7z x "$($rarFile.FullName)" -o"$OutputDir" -y
	}
}