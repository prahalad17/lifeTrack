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

function Get-SafeRemoteUrl {
    param([string]$Url)
    if ([string]::IsNullOrWhiteSpace($Url)) { return '' }
    if ($Url -match '^[A-Za-z][A-Za-z0-9+.-]*://') {
        try {
            $uri = [System.Uri]$Url
            $authority = $uri.Host
            if (-not $uri.IsDefaultPort) { $authority += ':' + $uri.Port }
            return $uri.Scheme + '://' + $authority + $uri.AbsolutePath.TrimEnd('/')
        } catch { return '' }
    }
    if ($Url -match '^([^@]+@)?([^:]+):(.+)$') { return $Matches[2] + ':' + $Matches[3] }
    return ''
}

$rootPrefix = $workspaceRoot.TrimEnd([char[]]@('\', '/')) + [System.IO.Path]::DirectorySeparatorChar
$eligible = New-Object System.Collections.ArrayList

foreach ($entry in $manifest.repositories) {
    if (-not $entry.syncEnabled -or [string]::IsNullOrWhiteSpace([string]$entry.branch)) {
        Write-Output ("{0}: SKIP: synchronization is disabled or branch is pending verification." -f $entry.name)
        continue
    }
    if ([System.IO.Path]::IsPathRooted([string]$entry.path)) {
        Write-Output ("{0}: SKIP: invalid absolute repository path." -f $entry.name)
        continue
    }
    $repoPath = [System.IO.Path]::GetFullPath((Join-Path $workspaceRoot ([string]$entry.path)))
    if (-not $repoPath.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        Write-Output ("{0}: SKIP: repository path escapes the workspace." -f $entry.name)
        continue
    }
    if (-not (Test-Path -LiteralPath $repoPath -PathType Container)) {
        Write-Output ("{0}: SKIP: repository is missing." -f $entry.name)
        continue
    }

    $gitRoot = (& git -C $repoPath rev-parse --show-toplevel 2>$null)
    $gitRootExit = $LASTEXITCODE
    if ($gitRootExit -ne 0 -or [string]::IsNullOrWhiteSpace([string]$gitRoot)) {
        Write-Output ("{0}: SKIP: path is not a Git repository." -f $entry.name)
        continue
    }
    $normalizedGitRoot = [System.IO.Path]::GetFullPath(([string]$gitRoot).Trim())
    if (-not $normalizedGitRoot.Equals($repoPath, [System.StringComparison]::OrdinalIgnoreCase)) {
        Write-Output ("{0}: SKIP: Git root does not match the configured path." -f $entry.name)
        continue
    }

    $head = (& git -C $repoPath rev-parse --verify --quiet HEAD 2>$null)
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace([string]$head)) {
        Write-Output ("{0}: SKIP: repository has no valid HEAD (unborn branch)." -f $entry.name)
        continue
    }
    $branch = (& git -C $repoPath symbolic-ref --quiet --short HEAD 2>$null)
    if ($LASTEXITCODE -ne 0 -or [string]$branch -ne [string]$entry.branch) {
        Write-Output ("{0}: SKIP: current branch does not match the configured branch." -f $entry.name)
        continue
    }
    $upstream = (& git -C $repoPath rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' 2>$null)
    if ($LASTEXITCODE -ne 0 -or [string]$upstream -ne [string]$entry.upstream) {
        Write-Output ("{0}: SKIP: configured upstream is missing or does not match the manifest." -f $entry.name)
        continue
    }
    $statusLines = @(& git -C $repoPath status --porcelain=v1 --untracked-files=all 2>$null)
    if ($LASTEXITCODE -ne 0) {
        Write-Output ("{0}: SKIP: working-tree status could not be read." -f $entry.name)
        continue
    }
    if ($statusLines.Count -gt 0) {
        Write-Output ("{0}: SKIP: working tree is dirty ({1} entries)." -f $entry.name, $statusLines.Count)
        continue
    }

    $urls = @(& git -C $repoPath remote get-url --all ([string]$entry.remoteName) 2>$null)
    $remoteExit = $LASTEXITCODE
    $remoteMatches = ($remoteExit -eq 0 -and $urls.Count -eq 1 -and (Get-SafeRemoteUrl ([string]$urls[0])) -eq (Get-SafeRemoteUrl ([string]$entry.remote)))
    if (-not $remoteMatches) {
        Write-Output ("{0}: SKIP: configured remote is missing or does not match the manifest (URL details suppressed)." -f $entry.name)
        continue
    }

    $null = $eligible.Add([pscustomobject]@{
        Name = [string]$entry.name
        Path = $repoPath
        RemoteName = [string]$entry.remoteName
        Branch = [string]$entry.branch
        Upstream = [string]$entry.upstream
    })
    if (-not $Apply) {
        Write-Output ("{0}: ELIGIBLE: clean, correct branch/upstream, and remote matches; report-only run would fetch and check for a fast-forward." -f $entry.name)
    }
}

if (-not $Apply) {
    Write-Output 'Report-only run completed; no fetch or branch updates were performed.'
    return
}

if ($eligible.Count -eq 0) {
    Write-Output 'No repositories passed the update preflight.'
    return
}

$fetchFailed = $false
foreach ($repo in $eligible) {
    $refspec = 'refs/heads/' + $repo.Branch + ':refs/remotes/' + $repo.RemoteName + '/' + $repo.Branch
    $null = & git -C $repo.Path fetch --no-tags $repo.RemoteName $refspec 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Output ("{0}: FETCH FAILED: no merge attempted for any repository; Git details suppressed." -f $repo.Name)
        $fetchFailed = $true
    } else {
        Write-Output ("{0}: FETCHED: configured branch metadata updated." -f $repo.Name)
    }
}
if ($fetchFailed) {
    Write-Output 'At least one fetch failed; no branch merges were attempted.'
    exit 1
}

foreach ($repo in $eligible) {
    $counts = (& git -C $repo.Path rev-list --left-right --count ("HEAD..." + $repo.Upstream) 2>$null)
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace([string]$counts)) {
        Write-Output ("{0}: SKIP: ahead/behind state is unavailable." -f $repo.Name)
        continue
    }
    $parts = ([string]$counts).Trim() -split '\s+'
    if ($parts.Count -lt 2) {
        Write-Output ("{0}: SKIP: ahead/behind result could not be parsed." -f $repo.Name)
        continue
    }
    $ahead = [int]$parts[0]
    $behind = [int]$parts[1]
    if ($ahead -gt 0 -and $behind -gt 0) {
        Write-Output ("{0}: DIVERGED: left unchanged; resolve branch divergence manually." -f $repo.Name)
        continue
    }
    if ($behind -eq 0) {
        if ($ahead -gt 0) { Write-Output ("{0}: UP TO DATE FOR SAFE SYNC: local branch is ahead; no merge needed." -f $repo.Name) }
        else { Write-Output ("{0}: UP TO DATE." -f $repo.Name) }
        continue
    }

    $null = & git -C $repo.Path merge --ff-only $repo.Upstream 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Output ("{0}: UPDATED: fast-forward completed." -f $repo.Name)
    } else {
        Write-Output ("{0}: UPDATE FAILED: fast-forward was not applied; Git details suppressed." -f $repo.Name)
    }
}
