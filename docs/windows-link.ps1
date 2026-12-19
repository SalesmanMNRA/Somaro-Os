$drive = Read-Host "Windows drive letter to share (e.g. D)"
$target = "D:\SharedData"
if (-not (Test-Path $target)) { New-Item -ItemType Directory -Path $target | Out-Null }
Write-Host "Shared folder ready at $target. Mount this drive in SoMaro via somaro-ntfs-share."
