<#
.SYNOPSIS
    Installs the orchestrator skill into global skill directories for any supported agentic platform.
#>
param(
    [ValidateSet("agents", "antigravity", "claude", "all")]
    [string]$Platform = "agents",
    [string]$TargetRoot = ""
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$SourceSkill = Join-Path $RepoRoot ".agents\skills\orchestrator"

if (-not (Test-Path $SourceSkill)) {
    Write-Error "Source skill not found at: $SourceSkill"
}

$Targets = @()
if ($TargetRoot) {
    $Targets += $TargetRoot
} else {
    switch ($Platform) {
        "agents"      { $Targets += (Join-Path $env:USERPROFILE ".agents\skills") }
        "antigravity" { $Targets += (Join-Path $env:USERPROFILE ".gemini\config\skills") }
        "claude"      { $Targets += (Join-Path $env:USERPROFILE ".claude\skills") }
        "all" {
            $Targets += (Join-Path $env:USERPROFILE ".agents\skills")
            $Targets += (Join-Path $env:USERPROFILE ".gemini\config\skills")
            $Targets += (Join-Path $env:USERPROFILE ".claude\skills")
        }
    }
}

foreach ($Root in $Targets) {
    $Dest = Join-Path $Root "orchestrator"
    if (-not (Test-Path $Root)) {
        New-Item -ItemType Directory -Path $Root -Force | Out-Null
    }
    if (Test-Path $Dest) {
        Remove-Item -Path $Dest -Recurse -Force
    }
    Copy-Item -Path $SourceSkill -Destination $Dest -Recurse -Force
    Write-Host "Installed orchestrator skill to: $Dest" -ForegroundColor Green
}
