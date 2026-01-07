param (
    [Parameter(Mandatory = $true)]
    [string]$Path
)

# Helper: normalize path for external programs
function Normalize-PathForExternal($Path) {
    if ($Path -match '^Microsoft\.PowerShell\.Core\\FileSystem::(.+)$') {
        $Path = $Matches[1]
    }
    if ($Path -like '\\?\*') {
        if ($Path -like '\\?\UNC\*') {
            $Path = '\\' + $Path.Substring(8)
        }
        else {
            $Path = $Path.Substring(4)
        }
    }
    return $Path
}

# Use raw input path (do NOT Resolve-Path)
$ResolvedPath = $Path
$ResolvedPath = Normalize-PathForExternal $ResolvedPath
$ResolvedPath = $ResolvedPath.TrimEnd('\')

Write-Host "Resolved path (normalized, no trailing slash):" -ForegroundColor Cyan
Write-Host $ResolvedPath
Write-Host

# Extract folder and file
$TargetFolder = Split-Path -Path $ResolvedPath -Parent
$TargetFile   = Split-Path -Path $ResolvedPath -Leaf

Write-Host "Target folder:" -ForegroundColor Cyan
Write-Host $TargetFolder
Write-Host

Write-Host "Target file:" -ForegroundColor Cyan
Write-Host $TargetFile
Write-Host

# Junction path
$JunctionPath = 'C:\PDF_Junction'

Write-Host "Junction path:" -ForegroundColor Cyan
Write-Host $JunctionPath
Write-Host

# Remove existing junction if it exists
if (Test-Path -LiteralPath $JunctionPath) {
    Write-Host "Removing existing junction..."
    cmd /c rmdir "$JunctionPath"
}

Write-Host "Creating junction..."
cmd /c mklink /J "$JunctionPath" "$TargetFolder"

# Open PDF via junction
Write-Host
Write-Host "Opening PDF..."
$JunctionPdf = Join-Path -Path $JunctionPath -ChildPath $TargetFile
Start-Process -FilePath $JunctionPdf

Write-Host
Write-Host "Script finished. Press ENTER to close."
Read-Host
