import-module au

$url = 'https://www.elastic.co/downloads/beats/filebeat'
$packageName = 'filebeat'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^\s*[$]packageName\s*=\s*)(['""].*['""])"      = "`$1'$($packageName)'"
            "(^\s*[$]url64\s*=\s*)(['""].*['""])"      = "`$1'$($Latest.URL64)'"
            "(^\s*[$]*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
            "(^\s*[$]*checksumType64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64Type)'"
        };
        'tools\chocolateyUnInstall.ps1' = @{
            "(^\s*[$]packageName\s*=\s*)(['""].*['""])"      = "`$1'$($packageName)'"
        };
        "$($packageName).nuspec" = @{
            "(<projectSourceUrl.*?)(\d+\.\d+)(.*?projectSourceUrl>)"    = "`${1}$([regex]::match($Latest.Version, "\d+\.\d+").Value)`${3}"
        };
     }
}

function global:au_GetLatest {
    # Filebeat is now published from https://github.com/mikecole/chocolatey-packages, so skip it here.
    # Remove this line to resume automatic updates.
    return 'ignore'

    $download_page = Invoke-WebRequest -Uri $url -UseBasicParsing -DisableKeepAlive

    # The Windows links are not always rendered as anchors, so search the raw page (which embeds
    # the release list as JSON) and take the highest stable version. Elastic only ships 64-bit since 8.0.
    $reUrl = "https://artifacts\.elastic\.co/downloads/beats/$packageName/$packageName-(\d+\.\d+\.\d+)-windows-x86_64\.zip"
    $version = [regex]::Matches($download_page.Content, $reUrl) | % { [version]$_.Groups[1].Value } | sort -Descending | select -First 1
    if (!$version) { throw "No Windows x86_64 zip found for $packageName on $url" }

    $url64 = "https://artifacts.elastic.co/downloads/beats/$packageName/$packageName-$version-windows-x86_64.zip"

    $response = Invoke-WebRequest -Uri "$url64.sha512" -UseBasicParsing -DisableKeepAlive
    $content = if ($response.Content -is [byte[]]) { [System.Text.Encoding]::ASCII.GetString($response.Content) } else { $response.Content }
    if ($content -notmatch '^([0-9a-f]{128})\s') { throw "Unexpected checksum content at $url64.sha512" }

    return @{ URL64 = $url64; Version = "$version"; Checksum64 = $Matches[1]; Checksum64Type = 'sha512' }
}

update -ChecksumFor none
