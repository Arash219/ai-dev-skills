# generate-project-map.ps1
# Zero-Token Static Project Map Generator for AI Coding Agents
# Compatible with Windows PowerShell 5.1+ and PowerShell 7+

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectPath,

    [string]$OutputPath = '',

    [int]$LargeFileThreshold = 500,

    [switch]$Force = $false
)

$ErrorActionPreference = 'Stop'
$sw = [System.Diagnostics.Stopwatch]::StartNew()

if (-not (Test-Path -LiteralPath $ProjectPath -PathType Container)) {
    throw "ProjectPath does not exist or is not a directory: $ProjectPath"
}

$resolvedRoot = (Resolve-Path -LiteralPath $ProjectPath).Path.TrimEnd('\', '/')
$projectName = Split-Path -Leaf $resolvedRoot

if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $resolvedOutput = Join-Path $resolvedRoot 'MAP.md'
} else {
    $resolvedOutput = $OutputPath
}

$outputParent = Split-Path -Parent $resolvedOutput
if (-not [string]::IsNullOrWhiteSpace($outputParent) -and -not (Test-Path -LiteralPath $outputParent -PathType Container)) {
    New-Item -ItemType Directory -Path $outputParent -Force | Out-Null
}

# Directory and file exclusions (aligned with agent-token-efficiency & dokkan-map)
$excludedDirPattern = '(?i)(^|[\\/])(node_modules|vendor|assets[\\/]vendor|OwlCarousel[^\\/]*|\.git|\.svn|\.idea|\.vscode|\.claude|\.gemini|\.agents[^\\/]*|dist|build|coverage|backups|bk|IMGS|wp-admin|wp-includes)([\\/]|$)'
$allowedExtensions = @('.php', '.js', '.ts', '.tsx', '.css', '.scss')

$allCandidateFiles = Get-ChildItem -LiteralPath $resolvedRoot -Recurse -File | Where-Object {
    $ext = $_.Extension.ToLowerInvariant()
    if ($allowedExtensions -notcontains $ext) { return $false }
    if ($_.Name -match '(?i)\.(min|bundle)\.(js|css)$') { return $false }
    $rel = $_.FullName.Substring($resolvedRoot.Length).TrimStart('\', '/')
    if ($rel -match $excludedDirPattern) { return $false }
    return $true
} | Sort-Object FullName

function Escape-MdCell([string]$text) {
    if ([string]::IsNullOrEmpty($text)) { return '—' }
    return $text.Replace('|', '\|').Trim()
}

function Infer-FileRole([string]$relPath, [string]$ext, [string]$headText, [bool]$isWidget) {
    if ($isWidget) { return 'Elementor Widget Class' }
    if ($ext -eq '.php' -and $headText -match 'Plugin Name:') { return 'Main Plugin Entry & Constants' }
    if ($ext -eq '.css' -or $ext -eq '.scss') {
        if ($relPath -match '(?i)^src/') { return 'CSS Source (Compile Required)' }
        if ($relPath -match '(?i)admin') { return 'Admin Stylesheet' }
        return 'Compiled / Frontend Stylesheet'
    }
    if ($ext -eq '.js' -or $ext -eq '.ts' -or $ext -eq '.tsx') {
        if ($relPath -match '(?i)admin') { return 'Admin JS' }
        return 'Frontend Script'
    }
    if ($relPath -match '(?i)^templates/') { return 'PHP Render Template' }
    if ($relPath -match '(?i)(helpers|functions)\.php$') { return 'Shared Helper Functions' }
    if ($relPath -match '(?i)(cpt|meta|settings)') { return 'CPT / Meta / Settings' }
    if ($relPath -match '(?i)(ajax|rest|api|endpoint)') { return 'AJAX / REST Endpoint Handler' }
    return 'PHP Module / Class'
}

$fileRecords = @()
$largeFiles = @()
$endpointRows = @()
$widgetCount = 0
$totalLinesScanned = 0

foreach ($f in $allCandidateFiles) {
    $relPath = $f.FullName.Substring($resolvedRoot.Length).TrimStart('\', '/').Replace('\', '/')
    $ext = $f.Extension.ToLowerInvariant()

    $lines = [System.IO.File]::ReadAllLines($f.FullName, [System.Text.Encoding]::UTF8)
    $lineCount = $lines.Count
    $totalLinesScanned += $lineCount

    $headSampleCount = [Math]::Min(40, $lineCount)
    $headText = if ($headSampleCount -gt 0) { ($lines[0..($headSampleCount - 1)] -join "`n") } else { '' }

    $classes = @()
    $functions = @()
    $isWidget = $false

    for ($i = 0; $i -lt $lineCount; $i++) {
        $ln = $lines[$i]
        $lineNum = $i + 1

        if ($ext -eq '.php') {
            if ($ln -match '^\s*(?:abstract\s+|final\s+)?class\s+([A-Za-z_]\w*)(?:\s+extends\s+([\\A-Za-z0-9_]+))?') {
                $clsName = $matches[1]
                $parentCls = $matches[2]
                if ($parentCls -and $parentCls -match 'Widget_Base') {
                    $isWidget = $true
                }
                $classes += "L${lineNum}: $clsName"
            }

            if ($ln -match '^\s*(?:(?:public|protected|private|static|final|abstract)\s+)*function\s+([A-Za-z_]\w*)\s*\(') {
                $fnName = $matches[1]
                if ($fnName -ne '__construct') {
                    $functions += "L${lineNum}: $fnName()"
                }
            }

            if ($ln -match "add_action\s*\(\s*['""](wp_ajax_(?:nopriv_)?[^'""]+)['""]") {
                $endpointRows += [PSCustomObject]@{
                    Type   = 'AJAX'
                    Target = $matches[1]
                    File   = $relPath
                    Line   = "L$lineNum"
                }
            }

            if ($ln -match "register_rest_route\s*\(\s*['""]([^'""]+)['""]\s*,\s*['""]([^'""]+)['""]") {
                $endpointRows += [PSCustomObject]@{
                    Type   = 'REST'
                    Target = ($matches[1].TrimEnd('/') + '/' + $matches[2].TrimStart('/'))
                    File   = $relPath
                    Line   = "L$lineNum"
                }
            }

            if ($ln -match "add_shortcode\s*\(\s*['""]([^'""]+)['""]") {
                $endpointRows += [PSCustomObject]@{
                    Type   = 'Shortcode'
                    Target = "[$($matches[1])]"
                    File   = $relPath
                    Line   = "L$lineNum"
                }
            }
        } elseif ($ext -eq '.js' -or $ext -eq '.ts' -or $ext -eq '.tsx') {
            if ($ln -match '^\s*(?:export\s+(?:async\s+)?)?function\s+([A-Za-z_$][\w$]*)\s*\(') {
                $functions += "L${lineNum}: $($matches[1])()"
            } elseif ($ln -match '^\s*(?:export\s+)?const\s+([A-Za-z_$][\w$]*)\s*=\s*(?:async\s*)?(?:\([^)]*\)|[A-Za-z_$][\w$]*)\s*=>') {
                $functions += "L${lineNum}: $($matches[1])=>"
            } elseif ($ln -match '^\s*(?:export\s+)?class\s+([A-Za-z_$][\w$]*)') {
                $classes += "L${lineNum}: $($matches[1])"
            }
        } elseif ($ext -eq '.css' -or $ext -eq '.scss') {
            if ($ln -match '^\s*/\*\s*[-=]{3,}\s*(.+?)\s*\*/' -or $ln -match '^\s*/\*\s*\[SECTION:\s*(.+?)\]\s*\*/') {
                $secLabel = ($matches[1] -replace '[-=]+$', '').Trim()
                if ($secLabel.Length -gt 1) {
                    $functions += "L${lineNum}: [$secLabel]"
                }
            } elseif ($ln -match '^\s*@utility\s+([A-Za-z0-9_-]+)') {
                $functions += "L${lineNum}: @utility $($matches[1])"
            }
        }
    }

    if ($isWidget) { $widgetCount++ }
    $role = Infer-FileRole -relPath $relPath -ext $ext -headText $headText -isWidget $isWidget

    $rec = [PSCustomObject]@{
        RelPath   = $relPath
        Ext       = $ext
        Lines     = $lineCount
        Role      = $role
        IsLarge   = ($lineCount -ge $LargeFileThreshold)
        IsWidget  = $isWidget
        Classes   = $classes
        Functions = $functions
    }
    $fileRecords += $rec

    if ($rec.IsLarge) {
        $grepHint = switch ($ext) {
            '.php'  { if ($isWidget) { 'function register_|start_controls_section|function render' } else { 'class |function \w+\(' } }
            '.js'   { 'function \w+|const \w+ =|addEventListener' }
            '.ts'   { 'function |export |class ' }
            '.tsx'  { 'function |export |class ' }
            default { '^\.[a-zA-Z_-]+|@theme|@utility' }
        }
        $anchorList = @()
        if ($classes.Count -gt 0) { $anchorList += $classes[0..([Math]::Min(2, $classes.Count - 1))] }
        if ($functions.Count -gt 0) { $anchorList += $functions[0..([Math]::Min(9, $functions.Count - 1))] }
        $anchorSummary = if ($anchorList.Count -gt 0) { ($anchorList -join ', ') } else { "Use grep: $grepHint" }

        $largeFiles += [PSCustomObject]@{
            RelPath = $relPath
            Lines   = $lineCount
            Grep    = $grepHint
            Anchors = $anchorSummary
        }
    }
}

$sw.Stop()
$elapsedMs = [Math]::Round($sw.Elapsed.TotalMilliseconds, 0)
$timestamp = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')

$sb = New-Object System.Text.StringBuilder
$null = $sb.AppendLine("## AUTO-GENERATED PROJECT INDEX ($projectName)")
$null = $sb.AppendLine('')
$null = $sb.AppendLine("- **Project Root:** ``$resolvedRoot``")
$null = $sb.AppendLine("- **Generated:** ``$timestamp`` (Scan time: ``${elapsedMs}ms``, Zero LLM Tokens)")
$null = $sb.AppendLine("- **Summary:** ``$($fileRecords.Count)`` source files scanned | ``$totalLinesScanned`` total lines | ``$($largeFiles.Count)`` large files (>=$LargeFileThreshold lines) | ``$widgetCount`` Elementor widgets | ``$($endpointRows.Count)`` hooks/endpoints")
$null = $sb.AppendLine('')
$null = $sb.AppendLine('## 1. Large Files (>=' + $LargeFileThreshold + ' Lines) — Never Read Full File (فایل‌های بزرگ — کل فایل را نخوان)')
$null = $sb.AppendLine('')
if ($largeFiles.Count -gt 0) {
    $null = $sb.AppendLine('| File | Lines | Grep Pattern | Key Line Anchors |')
    $null = $sb.AppendLine('|---|---:|---|---|')
    foreach ($lf in ($largeFiles | Sort-Object Lines -Descending)) {
        $null = $sb.AppendLine("| ``$($lf.RelPath)`` | $($lf.Lines) | ``$(Escape-MdCell $lf.Grep)`` | $(Escape-MdCell $lf.Anchors) |")
    }
} else {
    $null = $sb.AppendLine("_No source files >= $LargeFileThreshold lines detected._")
}
$null = $sb.AppendLine('')
$null = $sb.AppendLine('## 2. Module & File Index (مسیر فایل‌های اصلی)')
$null = $sb.AppendLine('')
$null = $sb.AppendLine('| File | Lines | Role | Key Symbols (Line Numbers) |')
$null = $sb.AppendLine('|---|---:|---|---|')
foreach ($fr in $fileRecords) {
    $syms = @()
    if ($fr.Classes.Count -gt 0) { $syms += $fr.Classes[0..([Math]::Min(1, $fr.Classes.Count - 1))] }
    if ($fr.Functions.Count -gt 0) {
        $maxFns = [Math]::Min(5, $fr.Functions.Count)
        $syms += $fr.Functions[0..($maxFns - 1)]
        if ($fr.Functions.Count -gt $maxFns) {
            $syms += "... (+$($fr.Functions.Count - $maxFns) more)"
        }
    }
    $symCell = if ($syms.Count -gt 0) { ($syms -join ', ') } else { '—' }
    $null = $sb.AppendLine("| ``$($fr.RelPath)`` | $($fr.Lines) | $(Escape-MdCell $fr.Role) | $(Escape-MdCell $symCell) |")
}
$null = $sb.AppendLine('')
$null = $sb.AppendLine('## 3. AJAX, REST Endpoints & Shortcodes (هوک‌ها و اندپوینت‌ها)')
$null = $sb.AppendLine('')
if ($endpointRows.Count -gt 0) {
    $null = $sb.AppendLine('| Type | Hook / Route / Tag | File | Line |')
    $null = $sb.AppendLine('|---|---|---|---|')
    foreach ($ep in $endpointRows) {
        $null = $sb.AppendLine("| $($ep.Type) | ``$(Escape-MdCell $ep.Target)`` | ``$($ep.File)`` | $($ep.Line) |")
    }
} else {
    $null = $sb.AppendLine('_No wp_ajax_, register_rest_route, or add_shortcode registrations detected._')
}
$null = $sb.AppendLine('')
$null = $sb.AppendLine('## 4. Ready Grep Patterns & Excluded Paths (الگوهای Grep و مسیرهای ممنوع)')
$null = $sb.AppendLine('')
$null = $sb.AppendLine('- **Locate function/method:** `function \w+\(` | **Locate classes:** `^\s*(abstract |final )?class \w+` | **Locate Elementor sections:** `start_controls_section\(`')
$null = $sb.AppendLine('- **Refresh command (0 AI tokens):** `powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\Arash\.claude\tools\generate-project-map.ps1" -ProjectPath "' + $resolvedRoot + '"`')
$null = $sb.AppendLine('- **Excluded from scan/reads:** `node_modules/`, `vendor/`, `assets/vendor/`, `OwlCarousel*/`, `dist/`, `build/`, `*.min.js`, `*.min.css`, `wp-admin/`, `wp-includes/`.')

$indexBody = $sb.ToString().TrimEnd()

$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
$actionTaken = ''

if (Test-Path -LiteralPath $resolvedOutput -PathType Leaf) {
    $existingText = [System.IO.File]::ReadAllText($resolvedOutput, [System.Text.Encoding]::UTF8)
    $isAutoFile = $existingText.StartsWith('<!-- AUTO-GENERATED-MAP -->')

    if ($Force -or $isAutoFile) {
        if (-not $isAutoFile) {
            Copy-Item -LiteralPath $resolvedOutput -Destination "$resolvedOutput.bak" -Force
        }
        $finalDoc = "<!-- AUTO-GENERATED-MAP -->`r`n# MAP.md — $projectName`r`n`r`n$indexBody`r`n"
        [System.IO.File]::WriteAllText($resolvedOutput, $finalDoc, $utf8NoBom)
        $actionTaken = if ($isAutoFile) { 'OVERWRITTEN_AUTO_MAP' } else { 'OVERWRITTEN_WITH_BACKUP' }
    } else {
        # Preserve hand-written top content and update or append <!-- AUTO-INDEX-START --> block
        Copy-Item -LiteralPath $resolvedOutput -Destination "$resolvedOutput.bak" -Force
        $block = "<!-- AUTO-INDEX-START -->`r`n$indexBody`r`n<!-- AUTO-INDEX-END -->"
        if ($existingText -match '(?s)<!-- AUTO-INDEX-START -->.*?<!-- AUTO-INDEX-END -->') {
            $updated = [regex]::Replace($existingText, '(?s)<!-- AUTO-INDEX-START -->.*?<!-- AUTO-INDEX-END -->', [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $block })
            $actionTaken = 'UPDATED_AUTO_INDEX_BLOCK'
        } else {
            $updated = $existingText.TrimEnd() + "`r`n`r`n---`r`n`r`n" + $block + "`r`n"
            $actionTaken = 'APPENDED_AUTO_INDEX_BLOCK'
        }
        [System.IO.File]::WriteAllText($resolvedOutput, $updated, $utf8NoBom)
    }
} else {
    $finalDoc = "<!-- AUTO-GENERATED-MAP -->`r`n# MAP.md — $projectName`r`n`r`n$indexBody`r`n"
    [System.IO.File]::WriteAllText($resolvedOutput, $finalDoc, $utf8NoBom)
    $actionTaken = 'CREATED_NEW_MAP'
}

Write-Output "MAP_GENERATOR_STATUS: PASS ($actionTaken)"
Write-Output "OutputPath: $resolvedOutput"
Write-Output "FilesScanned: $($fileRecords.Count) | TotalLines: $totalLinesScanned | LargeFiles: $($largeFiles.Count) | Widgets: $widgetCount | Endpoints: $($endpointRows.Count) | ElapsedMs: $elapsedMs"
