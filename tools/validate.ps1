$ErrorActionPreference = 'Stop'

$required = @(
  'README.md',
  'rule/Muse.list',
  'rule/AI.list',
  'clients/nextin/README.md',
  'clients/shadowrocket/README.md'
)

foreach ($path in $required) {
  if (-not (Test-Path -LiteralPath $path)) {
    throw "Missing required file: $path"
  }
}

$muse = Get-Content -LiteralPath 'rule/Muse.list'
$expected = @(
  'DOMAIN-SUFFIX,muse.ai',
  'DOMAIN-SUFFIX,metaaivm.com',
  'DOMAIN,hatch-api.meta.ai',
  'DOMAIN,auth.meta.com',
  'DOMAIN,meta.graph.meta.com'
)

foreach ($line in $expected) {
  if ($muse -notcontains $line) {
    throw "Missing Muse rule: $line"
  }
}

$manifest = 'sources/upstream-manifest.csv'
if (Test-Path -LiteralPath $manifest) {
  $rows = Import-Csv -LiteralPath $manifest
  foreach ($row in $rows) {
    if ($row.status -ne 'downloaded') {
      throw "Upstream download failed: $($row.url)"
    }
    if (-not (Test-Path -LiteralPath $row.local_path)) {
      throw "Missing upstream file: $($row.local_path)"
    }
  }
  Write-Output ("Upstream manifest validation passed: {0} files." -f $rows.Count)
}

$registryPath = 'sources/registry.csv'
if (Test-Path -LiteralPath $registryPath) {
  $registryRows = Import-Csv -LiteralPath $registryPath
  foreach ($row in $registryRows) {
    if (-not (Test-Path -LiteralPath $row.path)) {
      throw "Missing registry path: $($row.path)"
    }
  }
  Write-Output ("Rule registry validation passed: {0} records." -f $registryRows.Count)
}

Write-Output 'Rule repository validation passed.'

