$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$ruleRoot = Join-Path $repoRoot 'rule'
$manifestPath = Join-Path $repoRoot 'sources/upstream-manifest.csv'
$registryPath = Join-Path $repoRoot 'sources/registry.csv'

function Get-Source([string]$url) {
  if ($url -match 'ACL4SSR') { return 'ACL4SSR' }
  if ($url -match 'blackmatrix7') { return 'blackmatrix7' }
  if ($url -match 'MetaCubeX') { return 'MetaCubeX' }
  if ($url -match 'kenzok8') { return 'kenzok8' }
  return ([uri]$url).Host
}

function Get-Service([string]$url) {
  $p = ($url -replace '^https://raw\.githubusercontent\.com/', '').ToLowerInvariant()
  $map = @(
    @{ Pattern = 'openai'; Name = 'OpenAI' }, @{ Pattern = 'claude'; Name = 'Claude' },
    @{ Pattern = 'muse'; Name = 'Muse' }, @{ Pattern = 'gemini'; Name = 'Gemini' },
    @{ Pattern = 'apple'; Name = 'Apple' }, @{ Pattern = 'microsoft|onedrive'; Name = 'Microsoft' },
    @{ Pattern = 'github'; Name = 'GitHub' }, @{ Pattern = 'telegram'; Name = 'Telegram' },
    @{ Pattern = 'twitter'; Name = 'Twitter' }, @{ Pattern = 'tiktok'; Name = 'TikTok' },
    @{ Pattern = 'youtube'; Name = 'YouTube' }, @{ Pattern = 'netflix'; Name = 'Netflix' },
    @{ Pattern = 'chinamedia|proxymedia'; Name = 'Media' },
    @{ Pattern = 'disney'; Name = 'Disney' }, @{ Pattern = 'hulu'; Name = 'Hulu' },
    @{ Pattern = 'hbo'; Name = 'HBO' }, @{ Pattern = 'google'; Name = 'Google' },
    @{ Pattern = 'paypal'; Name = 'PayPal' }, @{ Pattern = 'amazon'; Name = 'Amazon' },
    @{ Pattern = 'steam'; Name = 'Steam' }, @{ Pattern = 'banad|banprogramad'; Name = 'Ads' },
    @{ Pattern = 'download'; Name = 'Download' },
    @{ Pattern = 'fakeip'; Name = 'FakeIP' },
    @{ Pattern = 'direct'; Name = 'Direct' },
    @{ Pattern = 'china(companyip|domain|ip|max)?|(^|/)cn(\.|/)'; Name = 'China' },
    @{ Pattern = 'proxy|global|geolocation|proxylite'; Name = 'Global' }
  )
  foreach ($item in $map) { if ($p -match $item.Pattern) { return $item.Name } }
  return [IO.Path]::GetFileNameWithoutExtension(([uri]$url).AbsolutePath)
}

function Get-Category([string]$url) {
  $p = ($url -replace '^https://raw\.githubusercontent\.com/', '').ToLowerInvariant()
  if ($p -match 'openai|claude|muse|gemini') { return 'AI' }
  if ($p -match 'github|telegram|twitter|tiktok') { return 'Social' }
  if ($p -match 'youtube|netflix|disney|hulu|hbo|chinamedia|proxymedia') { return 'Media' }
  if ($p -match 'google') { return 'Google' }
  if ($p -match 'apple') { return 'Apple' }
  if ($p -match 'microsoft|onedrive') { return 'Microsoft' }
  if ($p -match 'steam') { return 'Games' }
  if ($p -match 'banad|banprogramad') { return 'Ads' }
  if ($p -match 'paypal|amazon') { return 'Commerce' }
  if ($p -match 'download') { return 'Download' }
  if ($p -match 'private|localareanetwork|unban') { return 'Privacy-Direct' }
  if ($p -match 'geolocation-!cn|proxy|global|proxylite') { return 'Proxy' }
  if ($p -match 'china|direct|fakeip|/(cn\.|cn/|cn$)') { return 'China-Direct' }
  return 'Misc'
}

function Get-Client([string]$url, [string]$extension) {
  $p = $url.ToLowerInvariant()
  if ($p -match '/shadowrocket/') { return 'shadowrocket' }
  if ($extension -eq '.srs' -or $p -match '/sing/') { return 'sing-box' }
  if ($extension -eq '.mrs' -or $extension -eq '.yaml' -or $p -match '/clash/' -or $p -match '/meta/') { return 'mihomo' }
  if ($extension -eq '.json') { return 'sing-box' }
  return 'shared'
}

function Get-Format([string]$extension) {
  switch ($extension.ToLowerInvariant()) {
    '.list' { return 'text' }; '.yaml' { return 'yaml' }; '.mrs' { return 'mrs' }
    '.srs' { return 'srs' }; '.json' { return 'json' }; default { return $extension.TrimStart('.') }
  }
}

$rows = Import-Csv -LiteralPath $manifestPath
$registry = [System.Collections.Generic.List[object]]::new()
foreach ($row in $rows) {
  $sourcePath = Join-Path $repoRoot ($row.local_path -replace '/', '\')
  $url = [uri]$row.url
  $extension = [IO.Path]::GetExtension($url.AbsolutePath)
  $category = Get-Category $row.url
  $source = Get-Source $row.url
  $service = Get-Service $row.url
  $client = Get-Client $row.url $extension
  $format = Get-Format $extension
  $kind = if ($url.AbsolutePath -match '/geoip/') { '-geoip' } elseif ($url.AbsolutePath -match '/geosite/') { '-geosite' } else { '' }

  if ($row.local_path -eq 'rule/AI.list' -or $row.local_path -eq 'rule/Muse.list') {
    $destinationRelative = $row.local_path
  } else {
    if (-not (Test-Path -LiteralPath $sourcePath)) { throw "Missing source file: $sourcePath" }
    $fileName = [IO.Path]::GetFileNameWithoutExtension($url.AbsolutePath) + $kind + $extension
    $destinationRelative = ('rule/{0}/{1}/{2}/{3}/{4}' -f $category, $service, $client, $source, $fileName)
    $destination = Join-Path $repoRoot ($destinationRelative -replace '/', '\')
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $destination) | Out-Null
    Move-Item -LiteralPath $sourcePath -Destination $destination -Force
  }

  $row.local_path = $destinationRelative

  $finalPath = Join-Path $repoRoot ($destinationRelative -replace '/', '\')
  $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $finalPath).Hash.ToLowerInvariant()
  $bytes = (Get-Item -LiteralPath $finalPath).Length
  $registry.Add([pscustomobject]@{
    name = [IO.Path]::GetFileNameWithoutExtension($url.AbsolutePath); category = $category
    service = $service; client = $client; format = $format; source = $source
    source_url = $row.url; path = $destinationRelative; bytes = $bytes; sha256 = $hash
  })
}

$registry | Sort-Object category,service,client,source_url | Export-Csv -LiteralPath $registryPath -NoTypeInformation -Encoding utf8
$rows | Export-Csv -LiteralPath $manifestPath -NoTypeInformation -Encoding utf8
Get-ChildItem -LiteralPath $ruleRoot -Recurse -Directory | Sort-Object FullName -Descending |
  Where-Object { -not (Get-ChildItem -LiteralPath $_.FullName -Force) } | Remove-Item -Force
Write-Output ("Reorganized {0} source records into rule/<category>/<service>/<client>/<source>/" -f $registry.Count)

