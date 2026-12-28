[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$workspaceRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$manifestPath = Join-Path $workspaceRoot 'config\repositories.json'

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw 'Git is not available on PATH.'
}
if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
    throw 'Repository manifest is missing.'
}

try {
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
} catch {
    throw 'Repository manifest is not valid JSON.'
}
if ($manifest.schemaVersion -ne 1 -or $null -eq $manifest.repositories) {
    throw 'Repository manifest schemaVersion or repositories collection is invalid.'
}

$rootPrefix = $workspaceRoot.TrimEnd([char[]]@('\', '/')) + [System.IO.Path]::DirectorySeparatorChar

foreach ($entry in $manifest.repositories) {
    if ([string]::IsNullOrWhiteSpace([string]$entry.name) -or [string]::IsNullOrWhiteSpace([string]$entry.path)) {
        Write-Output 'INVALID_ENTRY: name or path is missing.'
        continue
    }
    if ([System.IO.Path]::IsPathRooted([string]$entry.path)) {
        Write-Output ("{0}: INVALID_PATH (absolute paths are not allowed)" -f $entry.name)
        continue
    }
    $repoPath = [System.IO.Path]::GetFullPath((Join-Path $workspaceRoot ([string]$entry.path)))
    if (-not $repoPath.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        Write-Output ("{0}: INVALID_PATH (path escapes workspace)" -f $entry.name)
        continue
    }
    if (-not (Test-Path -LiteralPath $repoPath -PathType Container)) {
        $syncState = if ($entry.syncEnabled) { 'enabled' } else { 'disabled' }
        Write-Output ("{0}: branch=(not present); HEAD=no; upstream=(none); worktree=MISSING; sync={1}" -f $entry.name, $syncState)
        continue
    }

    $gitRoot = (& git -C $repoPath rev-parse --show-toplevel 2>$null)
    $gitRootExit = $LASTEXITCODE
    if ($gitRootExit -ne 0 -or [string]::IsNullOrWhiteSpace([string]$gitRoot)) {
        Write-Output ("{0}: branch=(not a repository); HEAD=no; upstream=(none); worktree=NOT_GIT; sync=disabled" -f $entry.name)
        continue
    }

    $branch = (& git -C $repoPath symbolic-ref --quiet --short HEAD 2>$null)
    if ($LASTEXITCODE -ne 0) { $branch = '(detached)' }
    $head = (& git -C $repoPath rev-parse --verify --quiet HEAD 2>$null)
    $hasHead = ($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace([string]$head))
    $upstream = (& git -C $repoPath rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' 2>$null)
    if ($LASTEXITCODE -ne 0) { $upstream = '(none)' }

    $statusLines = @(& git -C $repoPath status --porcelain=v1 --untracked-files=all 2>$null)
    $statusExit = $LASTEXITCODE
    if ($statusExit -ne 0) {
        $worktree = 'STATUS_UNAVAILABLE'
    } elseif ($statusLines.Count -eq 0) {
        $worktree = 'clean'
    } else {
        $modified = 0
        $deleted = 0
        $untracked = 0
        $staged = 0
        $other = 0
        foreach ($line in $statusLines) {
            if ($line.Length -lt 2) { continue }
            $x = $line.Substring(0, 1)
            $y = $line.Substring(1, 1)
            if ($x -eq '?' -and $y -eq '?') { $untracked++; continue }
            if ($x -ne ' ') { $staged++ }
            if ($x -eq 'M' -or $y -eq 'M') { $modified++ }
            elseif ($x -eq 'D' -or $y -eq 'D') { $deleted++ }
            else { $other++ }
        }
        $worktree = "dirty ($($statusLines.Count) entries; modified=$modified, deleted=$deleted, untracked=$untracked, staged=$staged, other=$other)"
    }

    if (-not $hasHead) { $headState = 'no' } else { $headState = 'yes' }
    if ($entry.syncEnabled -and -not [string]::IsNullOrWhiteSpace([string]$entry.branch)) { $syncState = 'enabled' } else { $syncState = 'disabled/pending' }
    Write-Output ("{0}: branch={1}; HEAD={2}; upstream={3}; worktree={4}; sync={5}" -f $entry.name, $branch, $headState, $upstream, $worktree, $syncState)
}
