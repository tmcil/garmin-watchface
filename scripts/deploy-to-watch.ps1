# Copies the built watch face (bin\garminwatchface.prg) to the vivoactive 6 over MTP.
# The watch appears under "This PC", not as a drive letter, so Copy-Item cannot reach it.
# Run from any folder; the repository root is found from this script's location.

$repo = Split-Path -Parent $PSScriptRoot
$prg = Join-Path $repo "bin\garminwatchface.prg"

if (-not (Test-Path $prg)) {
    throw "Build output not found: $prg. Build the watch face first."
}

$shell = New-Object -ComObject Shell.Application
$thisPc = $shell.NameSpace(0x11)
$watch = $thisPc.Items() | Where-Object { $_.Name -like "*voactive 6" } | Select-Object -First 1
if (-not $watch) { throw "Watch not found under This PC. Check it is connected and unlocked." }

$storage = $watch.GetFolder.Items() | Where-Object { $_.Name -eq "Internal Storage" } | Select-Object -First 1
$garmin = $storage.GetFolder.Items() | Where-Object { $_.Name -eq "GARMIN" } | Select-Object -First 1
$apps = $garmin.GetFolder.Items() | Where-Object { $_.Name -eq "APPS" } | Select-Object -First 1
if (-not $apps) { throw "No APPS folder under GARMIN. Create it on the watch first." }

$apps.GetFolder.CopyHere($prg, 16)

# CopyHere runs asynchronously, so wait briefly, then list the folder to confirm.
Start-Sleep -Seconds 5
# The watch lists apps without the .prg extension, so accept either name.
$copied = $apps.GetFolder.Items() | Where-Object { $_.Name -eq "garminwatchface" -or $_.Name -eq "garminwatchface.prg" }
if ($copied) {
    Write-Output "Copied garminwatchface.prg to the watch's GARMIN\APPS folder."
} else {
    Write-Output "garminwatchface.prg is not listed yet. Wait for the copy to finish, then check the watch's APPS folder."
}
