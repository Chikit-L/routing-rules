$ErrorActionPreference = 'Stop'

$required = @(
  'README.md',
  'rule/AI/Muse/shared/Muse.list',
  'rule/AI.list',
  'clients/nextin/README.md',
  'clients/shadowrocket/README.md'
)

foreach ($path in $required) {
  if (-not (Test-Path -LiteralPath $path)) {
    throw "Missing required file: $path"
  }
}

$muse = Get-Content -LiteralPath 'rule/AI/Muse/shared/Muse.list'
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

$ruleFiles = @(Get-ChildItem -LiteralPath 'rule' -Recurse -File | Where-Object { $_.Name -ne 'README.md' })
foreach ($file in $ruleFiles) {
  if ($file.Length -eq 0) { throw "Empty rule file: $($file.FullName)" }
}
Write-Output ("Validated {0} non-empty rule files." -f $ruleFiles.Count)

Write-Output 'Rule repository validation passed.'

