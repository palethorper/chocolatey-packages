$ErrorActionPreference = 'Stop';

$packageName= 'metricbeat'

$toolsDir   = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
$url64      = 'https://artifacts.elastic.co/downloads/beats/metricbeat/metricbeat-7.15.1-windows-x86_64.zip'

$installationPath = $toolsDir

$folder = [io.path]::GetFileNameWithoutExtension($url64)

$packageArgs = @{
  packageName   = $packageName
  unzipLocation = $installationPath
  url64bit      = $url64
  checksum64    = 'f9ac22e1ef52feecc4534b8589aba0cbbe82e36a65aaa90484e4e785c7520ea19ae781b5554eef926b2a9200d3a23360c7b5127f3768fa063ba1e45e136e9417'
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
