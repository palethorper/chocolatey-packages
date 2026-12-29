$ErrorActionPreference = 'Stop';

$packageName= 'metricbeat'

$toolsDir   = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
$url64      = 'https://artifacts.elastic.co/downloads/beats/metricbeat/metricbeat-9.6.0-windows-x86_64.zip'

$installationPath = $toolsDir

$folder = [io.path]::GetFileNameWithoutExtension($url64)

$packageArgs = @{
  packageName   = $packageName
  unzipLocation = $installationPath
  url64bit      = $url64
  checksum64    = 'b503164ed4632a807caba84e2f689c8009537d52485b5356580ae3707f448feed1b59d9ffe20d83223724c54078272a8406eaed73e02dffec6afdb354e5e0af7'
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
