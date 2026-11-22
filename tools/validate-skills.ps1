# validate-skills.ps1
# Strict Windows PowerShell 5.1 compatibility, pure ASCII-only source code
# 16-Control Independent Skills Validator

param(
    [Parameter(Mandatory=$true)]
    [string]$TargetDir,
    [string]$ReportPath = '',
    [switch]$Detailed = $false
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $TargetDir -PathType Container)) {
    throw "Target directory does not exist: $TargetDir"
}

function Test-Utf8Strict([string]$filePath) {
    try {
        $bytes = [System.IO.File]::ReadAllBytes($filePath)
        $strictUtf8 = [System.Text.UTF8Encoding]::new($false, $true)
        $null = $strictUtf8.GetString($bytes)
        return $true
    } catch {
        return $false
    }
}

function Test-JsonValid([string]$filePath) {
    try {
        $text = [System.IO.File]::ReadAllText($filePath, [System.Text.Encoding]::UTF8)
        $null = $text | ConvertFrom-Json -ErrorAction Stop
        return $true
    } catch {
        return $false
    }
}

function Scan-SecretsInFile([string]$filePath, [string[]]$lines) {
    $findings = @()
    $patterns = @{
        'GOOGLE_API_KEY' = 'AIza[0-9A-Za-z-_]{35}'
        'AWS_KEY'        = 'AKIA[0-9A-Z]{16}'
        'GENERIC_SECRET' = '(?i)(api[_-]?key|secret[_-]?token|bearer)\s*[:=]\s*[''"][0-9a-zA-Z]{16,}[''"]'
    }

    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        foreach ($cat in $patterns.Keys) {
            $p = $patterns[$cat]
            if ($line -match $p) {
                $findings += [PSCustomObject]@{
                    LineNumber = $i + 1
                    Category   = $cat
                }
            }
        }
    }
    return $findings
}

$Issues = @()

function Add-Issue([string]$skill, [string]$file, [string]$control, [string]$severity, [string]$message, [int]$line = 0) {
    $script:Issues += [PSCustomObject]@{
        Skill    = $skill
        File     = $file
        Control  = $control
        Severity = $severity
        Message  = $message
        Line     = $line
    }
}

# Discover all candidate skill folders
$skillFolders = @()
$allDirs = Get-ChildItem -LiteralPath $TargetDir -Recurse -Directory
foreach ($d in $allDirs) {
    $skillFile = Join-Path $d.FullName 'SKILL.md'
    if (Test-Path -LiteralPath $skillFile -PathType Leaf) {
        $skillFolders += $d
    }
}

if (Test-Path -LiteralPath (Join-Path $TargetDir 'SKILL.md') -PathType Leaf) {
    $skillFolders += (Get-Item -LiteralPath $TargetDir)
}

$globalSkillNames = @{}

foreach ($dir in $skillFolders) {
    $folderName = $dir.Name
    $skillFilePath = Join-Path $dir.FullName 'SKILL.md'
    $refDir = Join-Path $dir.FullName 'references'

    # Control 1: Strict UTF-8
    if (-not (Test-Utf8Strict $skillFilePath)) {
        Add-Issue $folderName 'SKILL.md' 'CONTROL-01-UTF8' 'ERROR' 'Invalid UTF-8 byte sequence in SKILL.md'
        continue
    }

    $rawLines = [System.IO.File]::ReadAllLines($skillFilePath, [System.Text.Encoding]::UTF8)

    # Control 7: Line count
    if ($rawLines.Count -gt 500) {
        Add-Issue $folderName 'SKILL.md' 'CONTROL-07-LINECOUNT' 'ERROR' "SKILL.md exceeds 500 lines ($($rawLines.Count) lines)"
    }

    # Control 15: Secret scan
    $secHits = Scan-SecretsInFile $skillFilePath $rawLines
    foreach ($sh in $secHits) {
        Add-Issue $folderName 'SKILL.md' 'CONTROL-15-SECRET' 'ERROR' "Secret detected: PatternCategory=$($sh.Category)" $sh.LineNumber
    }

    # Control 3: Frontmatter bounds
    if ($rawLines.Count -lt 2 -or $rawLines[0].Trim() -ne '---') {
        Add-Issue $folderName 'SKILL.md' 'CONTROL-03-FRONTMATTER-BOUNDS' 'ERROR' 'Missing opening --- delimiter at line 1'
        continue
    }

    $closingIdx = -1
    for ($i = 1; $i -lt $rawLines.Count; $i++) {
        if ($rawLines[$i].Trim() -eq '---') {
            $closingIdx = $i
            break
        }
    }

    if ($closingIdx -eq -1) {
        Add-Issue $folderName 'SKILL.md' 'CONTROL-03-FRONTMATTER-BOUNDS' 'ERROR' 'Missing closing --- delimiter'
        continue
    }

    # Control 4: Constrained YAML parser
    $fmLines = $rawLines[1..($closingIdx - 1)]
    $fmKeys = @{}
    $yamlFailed = $false

    for ($fi = 0; $fi -lt $fmLines.Count; $fi++) {
        $fLine = $fmLines[$fi]
        $lineNum = $fi + 2

        if ($fLine -match "`t") {
            Add-Issue $folderName 'SKILL.md' 'CONTROL-04-YAML-SYNTAX' 'ERROR' 'Tab indentation detected in frontmatter' $lineNum
            $yamlFailed = $true
            break
        }

        if ($fLine.Trim().StartsWith('#') -or [string]::IsNullOrWhiteSpace($fLine)) {
            continue
        }

        if ($fLine -match '^(  +|\t+)[a-zA-Z0-9_-]+\s*:') {
            Add-Issue $folderName 'SKILL.md' 'CONTROL-04-YAML-SYNTAX' 'ERROR' 'Unsupported nested mapping detected in frontmatter' $lineNum
            $yamlFailed = $true
            break
        }

        if ($fLine -match '^([a-zA-Z0-9_-]+)\s*:\s*(.*)$') {
            $k = $matches[1]
            $v = $matches[2].Trim()

            if ($fmKeys.ContainsKey($k)) {
                Add-Issue $folderName 'SKILL.md' 'CONTROL-04-YAML-SYNTAX' 'ERROR' "Duplicate key '$k' in frontmatter" $lineNum
                $yamlFailed = $true
                break
            }

            if ($v -eq '>' -or $v -eq '|') {
                $scalarLines = @()
                $nextIdx = $fi + 1
                while ($nextIdx -lt $fmLines.Count -and ($fmLines[$nextIdx] -match '^  ' -or [string]::IsNullOrWhiteSpace($fmLines[$nextIdx]))) {
                    $scalarLines += $fmLines[$nextIdx].Trim()
                    $nextIdx++
                }
                $v = ($scalarLines -join ' ').Trim()
                $fi = $nextIdx - 1
            }

            if ($v.StartsWith("'") -and $v.EndsWith("'") -and $v.Length -ge 2) {
                $v = $v.Substring(1, $v.Length - 2).Replace("''", "'")
            } elseif ($v.StartsWith('"') -and $v.EndsWith('"') -and $v.Length -ge 2) {
                $v = $v.Substring(1, $v.Length - 2).Replace('\"', '"')
            }

            $fmKeys[$k] = $v
        }
    }

    if ($yamlFailed) {
        continue
    }

    if (-not $fmKeys.ContainsKey('name')) {
        Add-Issue $folderName 'SKILL.md' 'CONTROL-04-YAML-SYNTAX' 'ERROR' "Missing mandatory 'name' key in frontmatter"
    }
    if (-not $fmKeys.ContainsKey('description')) {
        Add-Issue $folderName 'SKILL.md' 'CONTROL-04-YAML-SYNTAX' 'ERROR' "Missing mandatory 'description' key in frontmatter"
    }

    $skillName = if ($fmKeys.ContainsKey('name')) { $fmKeys['name'] } else { '' }
    $skillDesc = if ($fmKeys.ContainsKey('description')) { $fmKeys['description'] } else { '' }

    # Control 5: Kebab-case naming
    if ($skillName -ne $folderName) {
        Add-Issue $folderName 'SKILL.md' 'CONTROL-05-NAME-MISMATCH' 'ERROR' "Skill name '$skillName' does not match folder name '$folderName'"
    }
    if ($skillName.Length -gt 64) {
        Add-Issue $folderName 'SKILL.md' 'CONTROL-05-NAME-MISMATCH' 'ERROR' 'Skill name exceeds 64 characters'
    }
    if ($skillName -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$') {
        Add-Issue $folderName 'SKILL.md' 'CONTROL-05-NAME-MISMATCH' 'ERROR' "Skill name '$skillName' is not strictly kebab-case"
    }

    # Control 16: Duplicate name across repository
    if (-not [string]::IsNullOrEmpty($skillName)) {
        if ($globalSkillNames.ContainsKey($skillName)) {
            Add-Issue $folderName 'SKILL.md' 'CONTROL-16-DUPLICATE-NAME' 'ERROR' "Duplicate skill name '$skillName' already declared in folder '$($globalSkillNames[$skillName])'"
        } else {
            $globalSkillNames[$skillName] = $folderName
        }
    }

    # Control 6: Description hygiene
    if ([string]::IsNullOrWhiteSpace($skillDesc)) {
        Add-Issue $folderName 'SKILL.md' 'CONTROL-06-DESC-HYGIENE' 'ERROR' 'Skill description is empty'
    } elseif ($skillDesc.Length -gt 1024) {
        Add-Issue $folderName 'SKILL.md' 'CONTROL-06-DESC-HYGIENE' 'ERROR' "Skill description exceeds 1024 characters ($($skillDesc.Length) chars)"
    }

    # Body links
    $bodyLines = $rawLines[($closingIdx + 1)..($rawLines.Count - 1)]
    $inCodeBlock = $false
    $linkedRefs = @()

    for ($b = 0; $b -lt $bodyLines.Count; $b++) {
        $bLine = $bodyLines[$b]
        $actualLineNum = $closingIdx + 1 + $b + 1

        if ($bLine.Trim().StartsWith('```')) {
            $inCodeBlock = -not $inCodeBlock
            continue
        }
        if ($inCodeBlock) {
            continue
        }

        $linkMatches = [regex]::Matches($bLine, '\[([^\]]+)\]\(([^)]+)\)')
        foreach ($lm in $linkMatches) {
            $linkText = $lm.Groups[1].Value
            $linkTarget = $lm.Groups[2].Value.Trim()

            if ($linkTarget -match '^(https?://|mailto:)') {
                continue
            }

            $targetFilePart = $linkTarget
            $anchorPart = ''
            if ($linkTarget.Contains('#')) {
                $parts = $linkTarget.Split('#')
                $targetFilePart = $parts[0]
                $anchorPart = $parts[1]
            }

            $resolvedTarget = ''
            if ([string]::IsNullOrWhiteSpace($targetFilePart)) {
                $resolvedTarget = $skillFilePath
            } else {
                $normPath = $targetFilePart.Replace('/', '\')
                $resolvedTarget = [System.IO.Path]::GetFullPath((Join-Path $dir.FullName $normPath))
            }

            # Control 9: Link target
            if (-not (Test-Path -LiteralPath $resolvedTarget -PathType Leaf)) {
                Add-Issue $folderName 'SKILL.md' 'CONTROL-09-LINK-TARGET' 'ERROR' "Broken link target '$linkTarget' (resolved: $resolvedTarget)" $actualLineNum
            } else {
                # Control 10: Anchor
                if (-not [string]::IsNullOrWhiteSpace($anchorPart)) {
                    if ($anchorPart -match '[^\x00-\x7F]') {
                        Add-Issue $folderName 'SKILL.md' 'CONTROL-10-ANCHOR' 'WARN' "Non-ASCII / Persian anchor '#$anchorPart' flagged" $actualLineNum
                    } else {
                        $targetLines = [System.IO.File]::ReadAllLines($resolvedTarget, [System.Text.Encoding]::UTF8)
                        $foundAnchor = $false
                        $slugAnchor = $anchorPart.ToLower().Replace(' ', '-')
                        foreach ($tl in $targetLines) {
                            if ($tl -match '^#+\s+(.*)$') {
                                $headerSlug = $matches[1].ToLower().Trim() -replace '[^\w\s-]', '' -replace '\s+', '-'
                                if ($headerSlug -eq $slugAnchor) {
                                    $foundAnchor = $true
                                    break
                                }
                            }
                        }
                        if (-not $foundAnchor) {
                            Add-Issue $folderName 'SKILL.md' 'CONTROL-10-ANCHOR' 'ERROR' "Anchor '#$anchorPart' not found in $targetFilePart" $actualLineNum
                        }
                    }
                }

                # Control 11: Semantic link
                $targetFileName = [System.IO.Path]::GetFileNameWithoutExtension($targetFilePart)
                if ($linkText.Length -ge 4 -and $targetFileName.Length -ge 4) {
                    if ($linkText -match '(?i)(generic|link|file|here)' -and -not ($linkText -match "(?i)$targetFileName")) {
                        Add-Issue $folderName 'SKILL.md' 'CONTROL-11-SEMANTIC-LINK' 'WARN' "Generic or mismatch link text '[$linkText]' for target '$targetFilePart'" $actualLineNum
                    }
                }

                if ($resolvedTarget.StartsWith((Join-Path $dir.FullName 'references'), [System.StringComparison]::OrdinalIgnoreCase)) {
                    $linkedRefs += $resolvedTarget

                    # Control 14: When to read
                    $hasWhenToRead = $false
                    $contextLines = @()
                    if ($b -gt 0) { $contextLines += $bodyLines[$b - 1] }
                    $contextLines += $bLine
                    if ($b + 1 -lt $bodyLines.Count) { $contextLines += $bodyLines[$b + 1] }
                    if ($b + 2 -lt $bodyLines.Count) { $contextLines += $bodyLines[$b + 2] }

                    foreach ($cl in $contextLines) {
                        if ($cl -match '(?i)(when to read|read when|مطالعه هنگام)') {
                            $hasWhenToRead = $true
                            break
                        }
                    }
                    if (-not $hasWhenToRead) {
                        Add-Issue $folderName 'SKILL.md' 'CONTROL-14-WHEN-TO-READ' 'ERROR' "Reference link '$targetFilePart' lacks adjacent 'When to read' guidance line" $actualLineNum
                    }
                }
            }
        }
    }

    # Inspect references
    if (Test-Path -LiteralPath $refDir -PathType Container) {
        $refFiles = Get-ChildItem -LiteralPath $refDir -File
        foreach ($rf in $refFiles) {
            $rfRel = 'references\' + $rf.Name

            # Control 1: UTF-8 on reference
            if (-not (Test-Utf8Strict $rf.FullName)) {
                Add-Issue $folderName $rfRel 'CONTROL-01-UTF8' 'ERROR' 'Invalid UTF-8 byte sequence in reference file'
                continue
            }

            # Control 2: JSON syntax
            if ($rf.Extension -eq '.json') {
                if (-not (Test-JsonValid $rf.FullName)) {
                    Add-Issue $folderName $rfRel 'CONTROL-02-JSON-SYNTAX' 'ERROR' 'Invalid JSON syntax in reference file'
                }
            }

            $rfLines = [System.IO.File]::ReadAllLines($rf.FullName, [System.Text.Encoding]::UTF8)

            # Control 15: Secret scan on reference
            $rfSecHits = Scan-SecretsInFile $rf.FullName $rfLines
            foreach ($sh in $rfSecHits) {
                Add-Issue $folderName $rfRel 'CONTROL-15-SECRET' 'ERROR' "Secret detected: PatternCategory=$($sh.Category)" $sh.LineNumber
            }

            # Control 8: TOC on > 100 lines
            if ($rfLines.Count -gt 100) {
                $hasToc = $false
                for ($ti = 0; $ti -lt [Math]::Min(30, $rfLines.Count); $ti++) {
                    if ($rfLines[$ti] -match '(?i)(table of contents|^##\s+فهرست|^##\s+contents|^##\s+toc)') {
                        $hasToc = $true
                        break
                    }
                }
                if (-not $hasToc) {
                    Add-Issue $folderName $rfRel 'CONTROL-08-REF-TOC' 'ERROR' "Reference file exceeds 100 lines ($($rfLines.Count) lines) but lacks Table of Contents"
                }
            }

            # Control 12: Reference depth
            for ($rfi = 0; $rfi -lt $rfLines.Count; $rfi++) {
                $rLine = $rfLines[$rfi]
                $rfLinkMatches = [regex]::Matches($rLine, '\[([^\]]+)\]\(([^)]+)\)')
                foreach ($rlm in $rfLinkMatches) {
                    $rTarget = $rlm.Groups[2].Value.Trim()
                    if ($rTarget -match '(?i)(\.md|\.json)' -and -not ($rTarget -match '^(https?://|mailto:)')) {
                        Add-Issue $folderName $rfRel 'CONTROL-12-REF-DEPTH' 'ERROR' "Reference file links to another reference ($rTarget); depth exceeds 1" ($rfi + 1)
                    }
                }
            }

            # Control 13: Orphan reference
            $isLinked = $false
            foreach ($lr in $linkedRefs) {
                if ([System.IO.Path]::GetFullPath($lr) -eq [System.IO.Path]::GetFullPath($rf.FullName)) {
                    $isLinked = $true
                    break
                }
            }
            if (-not $isLinked) {
                Add-Issue $folderName $rfRel 'CONTROL-13-ORPHAN-REF' 'ERROR' "Orphan reference file '$($rf.Name)' is never linked in SKILL.md"
            }
        }
    }
}

$errorCount = ($Issues | Where-Object { $_.Severity -eq 'ERROR' }).Count
$warnCount  = ($Issues | Where-Object { $_.Severity -eq 'WARN' }).Count

Write-Host '=========================================='
Write-Host 'Skills Validation Report'
Write-Host "Target Directory: $TargetDir"
Write-Host "Total Skills Inspected: $($skillFolders.Count)"
Write-Host "Total Errors: $errorCount"
Write-Host "Total Warnings: $warnCount"
Write-Host '=========================================='

if ($Issues.Count -gt 0) {
    $Issues | Format-Table -Property Skill, File, Control, Severity, Message, Line -AutoSize
}

if (-not [string]::IsNullOrWhiteSpace($ReportPath)) {
    $reportDir = [System.IO.Path]::GetDirectoryName($ReportPath)
    if (-not (Test-Path -LiteralPath $reportDir)) {
        [System.IO.Directory]::CreateDirectory($reportDir) | Out-Null
    }
    $reportJson = [PSCustomObject]@{
        TargetDirectory = $TargetDir
        TimestampUtc    = (Get-Date).ToUniversalTime().ToString('o')
        SkillCount      = $skillFolders.Count
        ErrorCount      = $errorCount
        WarningCount    = $warnCount
        Issues          = $Issues
    } | ConvertTo-Json -Depth 5
    [System.IO.File]::WriteAllText($ReportPath, $reportJson, [System.Text.Encoding]::UTF8)
    Write-Host "Report written to: $ReportPath"
}

if ($errorCount -gt 0) {
    exit 1
} else {
    exit 0
}
