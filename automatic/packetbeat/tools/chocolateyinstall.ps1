$ErrorActionPreference = 'Stop';

$packageName= 'packetbeat'

$toolsDir   = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
$url64      = 'https://artifacts.elastic.co/downloads/beats/packetbeat/packetbeat-7.15.1-windows-x86_64.zip'

$installationPath = $toolsDir

$folder = [io.path]::GetFileNameWithoutExtension($url64)

$packageArgs = @{
  packageName   = $packageName
  unzipLocation = $installationPath
  url64bit      = $url64
  checksum64    = 'facb8d8e811897f25b70b2bf83e6c1e9f2f95888f57ff88a206087037165bf422969cdb862ca28cd25a268a594138283d63ecce0f1d73adb858bbe99b3e246bb'
  checksumType64= 'sha512'
  specificFolder = $folder
}

Install-ChocolateyZipPackage @packageArgs

# Move everything from the subfolder to the main tools directory
$subFolder = Join-Path $installationPath (Get-ChildItem $installationPath $folder | ?{ $_.PSIsContainer })
Get-ChildItem $subFolder -Recurse | ?{$_.PSIsContainer } | Move-Item -Destination $installationPath
Get-ChildItem $subFolder | ?{$_.PSIsContainer -eq $false } | Move-Item -Destination $installationPath
Remove-Item "$subFolder"

Invoke-Expression $(Join-Path $installationPath "install-service-$($packageName).ps1")
