[CmdletBinding()]
param(
    [switch]$Apply
)

$ErrorActionPreference = 'Stop'
$workspaceRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$sourceInstructions = Join-Path $workspaceRoot 'config\codex\global-AGENTS.md'
$sourceSkillsRoot = Join-Path $workspaceRoot '.agents\skills'
$profilePath = [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::UserProfile)
$configuredCodexHome = [System.Environment]::GetEnvironmentVariable('CODEX_HOME')
if ([string]::IsNullOrWhiteSpace($configuredCodexHome)) {
    $codexHome = Join-Path $profilePath '.codex'
} else {
    $codexHome = [System.IO.Path]::GetFullPath($configuredCodexHome)
}
$targetInstructions = Join-Path $codexHome 'AGENTS.md'
$targetSkillsRoot = Join-Path $profilePath '.agents\skills'

if (-not (Test-Path -LiteralPath $sourceInstructions -PathType Leaf)) {
    throw 'Workspace global instructions are missing.'
}
if (-not (Test-Path -LiteralPath $sourceSkillsRoot -PathType Container)) {
    throw 'Workspace skill source directory is missing.'
}

function Get-TreeFileMap {
    param([Parameter(Mandatory = $true)][string]$Path)

    $root = [System.IO.Path]::GetFullPath($Path).TrimEnd([char[]]@('\', '/'))
    $items = @(Get-ChildItem -LiteralPath $root -Force -Recurse)
    foreach ($item in $items) {
        if (($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
            throw ("Reparse point is not allowed in a skill tree: {0}" -f $item.FullName)
        }
    }
    $map = @{}
    foreach ($file in ($items | Where-Object { -not $_.PSIsContainer })) {
        $relative = $file.FullName.Substring($root.Length).TrimStart([char[]]@('\', '/'))
        $map[$relative] = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
    }
    return $map
}

function Test-SameTree {
    param(
        [Parameter(Mandatory = $true)][string]$Source,
        [Parameter(Mandatory = $true)][string]$Destination
    )
    $sourceMap = Get-TreeFileMap -Path $Source
    $destinationMap = Get-TreeFileMap -Path $Destination
    if ($sourceMap.Count -ne $destinationMap.Count) { return $false }
    foreach ($relative in $sourceMap.Keys) {
        if (-not $destinationMap.ContainsKey($relative)) { return $false }
        if ($sourceMap[$relative] -ne $destinationMap[$relative]) { return $false }
    }
    return $true
}

function Copy-NewFile {
    param(
        [Parameter(Mandatory = $true)][string]$Source,
        [Parameter(Mandatory = $true)][string]$Destination
    )
    $parent = Split-Path -Parent $Destination
    if (Test-Path -LiteralPath $parent -PathType Leaf) {
        throw ("A file blocks the required directory: {0}" -f $parent)
    }
    [void][System.IO.Directory]::CreateDirectory($parent)
    $inputStream = [System.IO.File]::Open($Source, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::Read)
    try {
        $outputStream = [System.IO.File]::Open($Destination, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
        try { $inputStream.CopyTo($outputStream) } finally { $outputStream.Dispose() }
    } finally {
        $inputStream.Dispose()
    }
}

$conflicts = 0
$errors = 0
$globalAction = 'INSTALL'
if (Test-Path -LiteralPath $targetInstructions) {
    if (Test-Path -LiteralPath $targetInstructions -PathType Leaf) {
        $sourceHash = (Get-FileHash -LiteralPath $sourceInstructions -Algorithm SHA256).Hash
        $targetHash = (Get-FileHash -LiteralPath $targetInstructions -Algorithm SHA256).Hash
        if ($sourceHash -eq $targetHash) {
            $globalAction = 'IN SYNC'
        } else {
            $globalAction = 'CONFLICT: target differs; it will not be overwritten'
            $conflicts++
        }
    } else {
        $globalAction = 'CONFLICT: target path is not a file; it will not be changed'
        $conflicts++
    }
}
Write-Output ("Global instructions: {0} -> {1}" -f $globalAction, $targetInstructions)

$skills = @(Get-ChildItem -LiteralPath $sourceSkillsRoot -Directory -Force | Sort-Object Name)
foreach ($skill in $skills) {
    $sourceSkill = $skill.FullName
    $skillDoc = Join-Path $sourceSkill 'SKILL.md'
    $targetSkill = Join-Path $targetSkillsRoot $skill.Name
    if (($skill.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
        Write-Output ("Skill {0}: ERROR: source directory is a reparse point." -f $skill.Name)
        $errors++
        continue
    }
    if (-not (Test-Path -LiteralPath $skillDoc -PathType Leaf)) {
        Write-Output ("Skill {0}: ERROR: SKILL.md is missing." -f $skill.Name)
        $errors++
        continue
    }
    try {
        $null = Get-TreeFileMap -Path $sourceSkill
    } catch {
        Write-Output ("Skill {0}: ERROR: {1}" -f $skill.Name, $_.Exception.Message)
        $errors++
        continue
    }

    if (Test-Path -LiteralPath $targetSkill) {
        if ((Test-Path -LiteralPath $targetSkill -PathType Container) -and (Test-SameTree -Source $sourceSkill -Destination $targetSkill)) {
            Write-Output ("Skill {0}: IN SYNC: {1}" -f $skill.Name, $targetSkill)
        } else {
            Write-Output ("Skill {0}: CONFLICT: target exists with different content or type; it will not be overwritten: {1}" -f $skill.Name, $targetSkill)
            $conflicts++
        }
    } else {
        $skillAction = if ($Apply) { 'INSTALLING' } else { 'WOULD INSTALL' }
        Write-Output ("Skill {0}: {1}: {2}" -f $skill.Name, $skillAction, $targetSkill)
    }
}

if ($Apply) {
    if ($globalAction -eq 'INSTALL') {
        try {
            Copy-NewFile -Source $sourceInstructions -Destination $targetInstructions
            Write-Output 'Global instructions: INSTALLED.'
        } catch {
            Write-Output ("Global instructions: CONFLICT/ERROR; no overwrite performed: {0}" -f $_.Exception.Message)
            $conflicts++
        }
    }

    if (-not (Test-Path -LiteralPath $targetSkillsRoot -PathType Container)) {
        if (Test-Path -LiteralPath $targetSkillsRoot -PathType Leaf) {
            Write-Output ("Skills: CONFLICT: a file blocks the skill directory: {0}" -f $targetSkillsRoot)
            $conflicts++
        } else {
            [void][System.IO.Directory]::CreateDirectory($targetSkillsRoot)
        }
    }
    if (Test-Path -LiteralPath $targetSkillsRoot -PathType Container) {
        foreach ($skill in $skills) {
            $sourceSkill = $skill.FullName
            $targetSkill = Join-Path $targetSkillsRoot $skill.Name
            if (Test-Path -LiteralPath $targetSkill) { continue }
            $stagingRoot = Join-Path $targetSkillsRoot ('.codex-context-stage-' + [guid]::NewGuid().ToString('N'))
            try {
                [void][System.IO.Directory]::CreateDirectory($stagingRoot)
                $stagedSkill = Join-Path $stagingRoot $skill.Name
                Copy-Item -LiteralPath $sourceSkill -Destination $stagingRoot -Recurse
                [System.IO.Directory]::Move($stagedSkill, $targetSkill)
                [System.IO.Directory]::Delete($stagingRoot, $false)
                Write-Output ("Skill {0}: INSTALLED." -f $skill.Name)
            } catch {
                Write-Output ("Skill {0}: CONFLICT/ERROR; existing target was not overwritten. Review any staging folder at {1}. Details: {2}" -f $skill.Name, $stagingRoot, $_.Exception.Message)
                $conflicts++
            }
        }
    }
} else {
    Write-Output 'Report-only mode: no directories or files were created or changed.'
}

if ($conflicts -gt 0 -or $errors -gt 0) {
    Write-Output 'For each conflict, compare the workspace source with the installed target, manually merge or back up/rename the target based on the developer decision, then rerun. The installer never overwrites or deletes a conflicting target.'
    exit 1
}
if ($Apply) { Write-Output 'Codex context installation completed.' }
