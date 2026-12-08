param(
  [string]$ReferenceRoot = (Join-Path $env:TEMP 'kenzok8-ruleset-ref')
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$outputRoot = Join-Path $repoRoot 'upstream'
$manifestPath = Join-Path $repoRoot 'sources/upstream-manifest.csv'
$urlListPath = Join-Path $repoRoot 'sources/upstream-urls.txt'

if (-not (Test-Path -LiteralPath $ReferenceRoot)) {
  throw "Reference checkout not found: $ReferenceRoot"
}

$urls = Get-ChildItem -LiteralPath $ReferenceRoot -Recurse -File |
  Where-Object { $_.FullName -match '\\(clients|mihomo|dae|honk|sing-box)\\' } |
  ForEach-Object {
    $text = Get-Content -Raw -LiteralPath $_.FullName
    [regex]::Matches($text, 'https?://[^\s"''<>]+') | ForEach-Object {
      $url = $_.Value -replace '[),;"''`]+$', ''
      # A mirror URL is only a transport detail; keep the canonical source URL.
      $url = $url -replace '^https://ghfast\.top/https://', 'https://'
      $url
    }
  } |
  Where-Object {
    $_ -match '^https://raw\.githubusercontent\.com/' -and
    $_ -match '/(rule|geo|Clash|Shadowrocket)/' -and
    $_ -notmatch '/icon/'
  } |
  ForEach-Object { ($_ -split ',')[0] } |
  Sort-Object -Unique

$urls | Set-Content -LiteralPath $urlListPath -Encoding utf8
New-Item -ItemType Directory -Force -Path $outputRoot,(Split-Path -Parent $manifestPath) | Out-Null

$rows = [System.Collections.Generic.List[object]]::new()
foreach ($url in $urls) {
  $uri = [uri]$url
  $relative = $uri.AbsolutePath.TrimStart('/')
  $local = Join-Path $outputRoot (Join-Path $uri.Host $relative)
  $localDir = Split-Path -Parent $local
  New-Item -ItemType Directory -Force -Path $localDir | Out-Null

  $status = 'downloaded'
  try {
    Invoke-WebRequest -Uri $url -OutFile $local -UseBasicParsing
    $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $local).Hash.ToLowerInvariant()
    $bytes = (Get-Item -LiteralPath $local).Length
  } catch {
    $status = 'failed: ' + $_.Exception.Message
    $hash = ''
    $bytes = 0
  }

  $rows.Add([pscustomobject]@{
    url = $url
    local_path = $local.Substring($repoRoot.Length + 1).Replace('\','/')
    status = $status
    bytes = $bytes
    sha256 = $hash
    downloaded_at_utc = [DateTime]::UtcNow.ToString('o')
  })
}

$rows | Export-Csv -LiteralPath $manifestPath -NoTypeInformation -Encoding utf8
Write-Output ("Discovered {0} upstream rule URLs; manifest: {1}" -f $urls.Count, $manifestPath)
$rows | Group-Object status | Select-Object Name,Count | Format-Table -AutoSize

