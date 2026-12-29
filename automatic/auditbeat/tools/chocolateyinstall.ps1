$ErrorActionPreference = 'Stop';

$packageName= 'auditbeat'

$toolsDir   = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
$url64      = 'https://artifacts.elastic.co/downloads/beats/auditbeat/auditbeat-9.6.0-windows-x86_64.zip'

$installationPath = $toolsDir

$folder = [io.path]::GetFileNameWithoutExtension($url64)

$packageArgs = @{
  packageName   = $packageName
  unzipLocation = $installationPath
  url64bit      = $url64
  checksum64    = 'fcf28e85a8af157de97eb794c9a4fd2c83261f382de7342f519701338a61aae4a37ea5e4c152e648c50a4da44576e98e6fb47bd760543d9bb6826dc4a9169289'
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
