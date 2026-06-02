# Install GDS Way skills + agent into your local Copilot CLI config.
# Usage: .\install.ps1

$ErrorActionPreference = "Stop"

$skillsDest = Join-Path $HOME ".copilot\skills"
$agentsDest = Join-Path $HOME ".copilot\agents"

New-Item -ItemType Directory -Force -Path $skillsDest, $agentsDest | Out-Null

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "Installing GDS Way skills to $skillsDest" -ForegroundColor Cyan
Copy-Item -Recurse -Force (Join-Path $repoRoot "skills\gds-way-*") $skillsDest

Write-Host "Installing GDS Way engineering agent to $agentsDest" -ForegroundColor Cyan
Copy-Item -Force (Join-Path $repoRoot "agents\gds-engineering.agent.md") $agentsDest

Write-Host ""
Write-Host "Done. Launch a GDS-Way-flavoured session with:" -ForegroundColor Green
Write-Host '  copilot --agent gds-engineering' -ForegroundColor Yellow
