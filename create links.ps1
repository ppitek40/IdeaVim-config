<#
.SYNOPSIS
Creates a hard link from a file in the current directory to the current user's home directory.

.DESCRIPTION
This script attempts to create a hard link for 'file.txt' located in the same directory
as the script. The link is placed in the user's profile directory ($env:USERPROFILE).
If 'file.txt' does not exist, it creates a placeholder file first.

Hard links allow two file paths to point to the exact same data on the disk.
Changes to one file are reflected in the other.
#>

# Define file names and paths
$SourceFileName = ".ideavimrc"
$SourceFile = Join-Path -Path $PSScriptRoot -ChildPath $SourceFileName

# The destination for the hard link is the user's home directory ($env:USERPROFILE)
$DestinationLink = Join-Path -Path $env:USERPROFILE -ChildPath $SourceFileName

Write-Host "--- Hard Link Creation Utility ---"
Write-Host "Source Directory: $(Split-Path $SourceFile)"
Write-Host "Destination Directory: $(Split-Path $DestinationLink)"
Write-Host ""

# 1. Ensure the source file exists
if (-not (Test-Path -Path $SourceFile -PathType Leaf)) {
    Write-Host "Source file '$SourceFileName' not found. Creating a placeholder file..." -ForegroundColor Yellow
    try {
        "This is the initial content of $SourceFileName. Hard link successful!" | Out-File -FilePath $SourceFile -Encoding UTF8
        Write-Host "Placeholder file created successfully at $SourceFile" -ForegroundColor Green
    }
    catch {
        Write-Error "Failed to create source file: $_"
        exit 1
    }
} else {
    Write-Host "Source file '$SourceFileName' found." -ForegroundColor Green
}

# 2. Check if the destination link already exists and remove it if necessary
if (Test-Path -Path $DestinationLink -PathType Leaf) {
    Write-Host "Warning: A file/link already exists at the destination path. Removing the old one..." -ForegroundColor Yellow
    Remove-Item -Path $DestinationLink -Force
}

# 3. Create the hard link
Write-Host "Creating hard link from '$SourceFile' to '$DestinationLink'..."

try {
    New-Item -Path $DestinationLink -ItemType HardLink -Target $SourceFile -Force
    Write-Host ""
    Write-Host "SUCCESS: Hard link created." -ForegroundColor Green
    Write-Host "You can now edit $SourceFile or $DestinationLink, and the changes will appear in both."
    Write-Host "Verify the link creation by checking your user folder: $env:USERPROFILE"
}
catch {
    Write-Error "Failed to create hard link. Ensure you have the necessary permissions: $_"
    # This often fails if the user does not have SeCreateSymbolicLinkPrivilege (run as Administrator required)
    Write-Host "NOTE: Creating hard links often requires the PowerShell session to be run 'As Administrator'." -ForegroundColor Red
}

Write-Host "----------------------------------"
