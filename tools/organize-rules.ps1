$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$upstreamRoot = Join-Path $repoRoot 'upstream'
$ruleRoot = Join-Path $repoRoot 'rule'
$manifestPath = Join-Path $repoRoot 'sources/upstream-manifest.csv'

function Get-Category([string]$value) {
  $s = ($value -replace '\\','/').ToLowerInvariant()
  $s = $s -replace '^raw\.githubusercontent\.com/', ''
  if ($s -match 'muse|openai|claude|gemini|ai\.list') { return 'AI' }
  if ($s -match 'twitter|github|telegram|tiktok|social') { return 'Social' }
  if ($s -match 'youtube|netflix|disney|hulu|hbo|proxymedia|media') { return 'Media' }
  if ($s -match 'google|googlecn|googlefcm') { return 'Google' }
  if ($s -match 'apple') { return 'Apple' }
  if ($s -match 'microsoft|onedrive') { return 'Microsoft' }
  if ($s -match 'steam|game') { return 'Games' }
  if ($s -match 'banad|banprogramad') { return 'Ads' }
  if ($s -match 'private|localareanetwork|unban') { return 'Privacy-Direct' }
  if ($s -match 'china|cn\.mrs|cn\.srs|cn\.list|direct\.list|fakeip') { return 'China-Direct' }
  if ($s -match 'proxy|geolocation-!cn|global') { return 'Proxy' }
  if ($s -match 'paypal|amazon') { return 'Commerce' }
  if ($s -match 'download') { return 'Download' }
  return 'Misc'
}

if (Test-Path -LiteralPath $upstreamRoot) {
  Get-ChildItem -LiteralPath $upstreamRoot -Recurse -File |
    Where-Object { $_.Name -ne 'README.md' } |
    ForEach-Object {
      $relative = $_.FullName.Substring($upstreamRoot.Length + 1)
      $category = Get-Category $relative
      $destination = Join-Path $ruleRoot (Join-Path $category $relative)
      New-Item -ItemType Directory -Force -Path (Split-Path -Parent $destination) | Out-Null
      Move-Item -LiteralPath $_.FullName -Destination $destination -Force
    }
}

if (Test-Path -LiteralPath $manifestPath) {
  $rows = Import-Csv -LiteralPath $manifestPath
  foreach ($row in $rows) {
    $uri = [uri]$row.url
    $relative = $uri.AbsolutePath.TrimStart('/')
    if ($uri.AbsolutePath -match '/rule/(AI|Muse)\.list$') {
      $row.local_path = ('rule/{0}.list' -f $Matches[1])
    } else {
      $category = Get-Category ($uri.Host + '/' + $uri.AbsolutePath.TrimStart('/'))
      $row.local_path = ('rule/{0}/{1}/{2}' -f $category, $uri.Host, $relative)
    }
  }
  $rows | Export-Csv -LiteralPath $manifestPath -NoTypeInformation -Encoding utf8
}

Remove-Item -LiteralPath (Join-Path $upstreamRoot 'README.md') -Force -ErrorAction SilentlyContinue
if (Test-Path -LiteralPath $upstreamRoot) {
  Get-ChildItem -LiteralPath $upstreamRoot -Recurse -Directory |
    Sort-Object FullName -Descending |
    Where-Object { -not (Get-ChildItem -LiteralPath $_.FullName -Force) } |
    Remove-Item -Force
  if (-not (Get-ChildItem -LiteralPath $upstreamRoot -Force -ErrorAction SilentlyContinue)) {
    Remove-Item -LiteralPath $upstreamRoot -Force
  }
}

Write-Output 'All upstream rules moved under rule/<category>/.'.Replace('<category>', '{category}')

