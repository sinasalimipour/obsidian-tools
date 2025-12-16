
# === SETTINGS ===
$SourceFolder = "A:\sina"          # Folder to scan
$DuplicateFolder = "C:\Users\pc\Desktop\usb-a-dublicate"       # Where to move duplicates
$LogFile = "C:\Users\pc\Desktop\usb-a-dublicate\duplicate_log.txt"        # Log file path
# === SCRIPT START ===
if (!(Test-Path $DuplicateFolder)) {
    New-Item -ItemType Directory -Path $DuplicateFolder | Out-Null
}

"[$(Get-Date)] Starting duplicate check in $SourceFolder" | Out-File -FilePath $LogFile -Encoding UTF8

# Regex patterns for duplicates like:
# "file 1.png", "file (1).png", "file copy.png", "file 2.jpg", etc.
$duplicatePattern = '(\s\(\d+\)|\s\d+|\s?copy)$'

Get-ChildItem -Path $SourceFolder -Recurse -File | Where-Object {
    $_.BaseName -match $duplicatePattern
} | ForEach-Object {
    $originalBase = ($_.BaseName -replace $duplicatePattern, '').Trim()
    $dir = $_.DirectoryName

    $original = Get-ChildItem -Path $dir -File | Where-Object {
        $_.BaseName -eq $originalBase -and $_.Extension -eq $_.Extension
    }

    if ($original -and $_.Length -eq $original.Length) {
        $targetPath = Join-Path $DuplicateFolder $_.Name
        $count = 1

        # Avoid overwriting files in destination
        while (Test-Path $targetPath) {
            $name = [System.IO.Path]::GetFileNameWithoutExtension($_.Name)
            $ext = $_.Extension
            $targetPath = Join-Path $DuplicateFolder "$name-$count$ext"
            $count++
        }

        Move-Item $_.FullName $targetPath -Force
        "[$(Get-Date)] Moved duplicate: $($_.FullName) -> $targetPath" | Out-File -FilePath $LogFile -Append -Encoding UTF8
        Write-Host "Moved duplicate:" $_.FullName
    }
}

"[$(Get-Date)] Duplicate check completed." | Out-File -FilePath $LogFile -Append -Encoding UTF8
