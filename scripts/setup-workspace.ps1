[CmdletBinding()]
param(
    [switch]$Apply
)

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
$hadErrors = $false

foreach ($entry in $manifest.repositories) {
    if ([string]::IsNullOrWhiteSpace([string]$entry.name) -or [string]::IsNullOrWhiteSpace([string]$entry.path)) {
        Write-Output 'ERROR: manifest entry is missing a name or path.'
        $hadErrors = $true
        continue
    }
    if ([System.IO.Path]::IsPathRooted([string]$entry.path)) {
        Write-Output ("{0}: ERROR: absolute paths are not allowed." -f $entry.name)
        $hadErrors = $true
        continue
    }
    $repoPath = [System.IO.Path]::GetFullPath((Join-Path $workspaceRoot ([string]$entry.path)))
    if (-not $repoPath.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        Write-Output ("{0}: ERROR: path escapes the workspace." -f $entry.name)
        $hadErrors = $true
        continue
    }
    if (-not $entry.syncEnabled -or [string]::IsNullOrWhiteSpace([string]$entry.branch)) {
        Write-Output ("{0}: SKIP: synchronization is disabled or branch is pending verification." -f $entry.name)
        continue
    }
    if ([string]::IsNullOrWhiteSpace([string]$entry.remote) -or [string]::IsNullOrWhiteSpace([string]$entry.remoteName)) {
        Write-Output ("{0}: ERROR: remote or remoteName is missing." -f $entry.name)
        $hadErrors = $true
        continue
    }
    if (Test-Path -LiteralPath $repoPath) {
        $gitRoot = (& git -C $repoPath rev-parse --show-toplevel 2>$null)
        $gitRootExit = $LASTEXITCODE
        if ($gitRootExit -eq 0 -and -not [string]::IsNullOrWhiteSpace([string]$gitRoot)) {
            Write-Output ("{0}: PRESENT: existing Git repository; no clone attempted." -f $entry.name)
        } else {
            Write-Output ("{0}: SKIP: target path already exists and is not a Git repository; it was not inspected or changed." -f $entry.name)
        }
        continue
    }

    if (-not $Apply) {
        Write-Output ("{0}: REPORT ONLY: would verify remote branch '{1}' before cloning to the missing path." -f $entry.name, $entry.branch)
        continue
    }

    $expectedRef = 'refs/heads/' + [string]$entry.branch
    $remoteRows = @(& git ls-remote --exit-code --heads ([string]$entry.remote) $expectedRef 2>$null)
    $remoteExit = $LASTEXITCODE
    $branchFound = $false
    if ($remoteExit -eq 0) {
        foreach ($row in $remoteRows) {
            if ($row -match ('\s' + [regex]::Escape($expectedRef) + '$')) { $branchFound = $true; break }
        }
    }
    if (-not $branchFound) {
        Write-Output ("{0}: SKIP: remote branch verification failed; no clone attempted (remote details suppressed)." -f $entry.name)
        $hadErrors = $true
        continue
    }

    $null = & git clone --branch ([string]$entry.branch) --single-branch ([string]$entry.remote) $repoPath 2>$null
    $cloneExit = $LASTEXITCODE
    if ($cloneExit -eq 0) {
        Write-Output ("{0}: CLONED: configured branch was verified and cloned." -f $entry.name)
    } else {
        Write-Output ("{0}: ERROR: clone failed; Git details suppressed." -f $entry.name)
        $hadErrors = $true
    }
}

if ($hadErrors) { exit 1 }
if ($Apply) { Write-Output 'Setup apply completed.' } else { Write-Output 'Report-only run completed; no repositories were cloned.' }
