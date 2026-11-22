# setup-device.ps1
# Configures centralized AI skills, helper tools, and Google Antigravity integration on a new Windows device.
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\.claude\skills\setup-device.ps1"
#   powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\.claude\skills\setup-device.ps1" -SyncWwwDocs

[CmdletBinding()]
param(
    [switch]$SyncWwwDocs = $false,
    [string]$WwwPath = 'C:\laragon\www'
)

$ErrorActionPreference = 'Stop'
$skillsRoot = $PSScriptRoot
$claudeToolsDir = Join-Path $HOME '.claude\tools'
$geminiConfigDir = Join-Path $HOME '.gemini\config'
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

Write-Host '=========================================='
Write-Host 'AI Dev Skills - Device Setup'
Write-Host "Skills Root: $skillsRoot"
Write-Host '=========================================='

# 1. Install helper scripts into ~/.claude/tools/
if (-not (Test-Path -LiteralPath $claudeToolsDir -PathType Container)) {
    New-Item -ItemType Directory -Path $claudeToolsDir -Force | Out-Null
}
$srcToolsDir = Join-Path $skillsRoot 'tools'
if (Test-Path -LiteralPath $srcToolsDir -PathType Container) {
    Copy-Item -Path (Join-Path $srcToolsDir '*.ps1') -Destination $claudeToolsDir -Force
    Write-Host "[OK] Installed helper tools to: $claudeToolsDir"
}

# 2. Configure Google Antigravity (~/.gemini/config/)
if (-not (Test-Path -LiteralPath $geminiConfigDir -PathType Container)) {
    New-Item -ItemType Directory -Path $geminiConfigDir -Force | Out-Null
}

$srcGeminiMd = Join-Path $skillsRoot 'config\GEMINI.md'
if (Test-Path -LiteralPath $srcGeminiMd -PathType Leaf) {
    Copy-Item -LiteralPath $srcGeminiMd -Destination (Join-Path $geminiConfigDir 'GEMINI.md') -Force
    Write-Host "[OK] Installed GEMINI.md to: $geminiConfigDir\GEMINI.md"
}

$skillsJsonPath = Join-Path $geminiConfigDir 'skills.json'
$normalizedSkillsPath = $skillsRoot.Replace('\', '/')
$skillsJsonContent = [PSCustomObject]@{
    entries = @(
        [PSCustomObject]@{
            path = $normalizedSkillsPath
        }
    )
} | ConvertTo-Json -Depth 4
[System.IO.File]::WriteAllText($skillsJsonPath, ($skillsJsonContent + "`r`n"), $utf8NoBom)
Write-Host "[OK] Registered skills path in: $skillsJsonPath -> $normalizedSkillsPath"

# 3. Optionally sync quick-reference docs to C:\laragon\www\
if ($SyncWwwDocs) {
    $srcDocsDir = Join-Path $skillsRoot 'docs'
    if ((Test-Path -LiteralPath $srcDocsDir -PathType Container) -and (Test-Path -LiteralPath $WwwPath -PathType Container)) {
        Copy-Item -Path (Join-Path $srcDocsDir '*') -Destination $WwwPath -Force
        Write-Host "[OK] Synced quick-reference docs to: $WwwPath"
    } else {
        Write-Host "[SKIP] Target WWW path or docs folder not found: $WwwPath"
    }
}

# 4. Validate all skills
$validatorPath = Join-Path $claudeToolsDir 'validate-skills.ps1'
if (Test-Path -LiteralPath $validatorPath -PathType Leaf) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File $validatorPath -TargetDir $skillsRoot
}
