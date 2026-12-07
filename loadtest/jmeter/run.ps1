<#
.SYNOPSIS  Run the Trebol JMeter load test in non-GUI mode and build the HTML report.
.EXAMPLE   .\run.ps1 -Url https://<service-url> -Users 200 -RampUp 30 -Duration 180 -Think 1000
#>
param(
  [Parameter(Mandatory)][string]$Url,
  [int]$Users    = 100,    # concurrent virtual users (threads)
  [int]$RampUp   = 60,     # seconds to reach all users (use 5 for an abrupt spike)
  [int]$Duration = 180,    # seconds to hold, counted from the start
  [int]$Think    = 1000,   # pause between requests per user, in ms
  [string]$Heap  = "-Xms1g -Xmx4g"
)
$ErrorActionPreference = "Stop"
$hostName = ([Uri]$Url).Host
$token = (& gcloud.cmd auth print-identity-token --audiences=$Url).Trim()
if (-not $token) { throw "No identity token. Run: gcloud auth login" }

$stamp  = Get-Date -Format "yyyyMMdd-HHmmss"
$outDir = Join-Path $PSScriptRoot "results\$stamp"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$env:HEAP = $Heap

& jmeter -n -t (Join-Path $PSScriptRoot "trebol-load.jmx") `
  -Jhost=$hostName -Jtoken=$token `
  -Jusers=$Users -Jrampup=$RampUp -Jduration=$Duration -Jthink=$Think `
  -l (Join-Path $outDir "results.jtl") -e -o (Join-Path $outDir "report")

Write-Host "Report: $outDir\report\index.html"
