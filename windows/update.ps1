# Fetch the latest S-version from GitHub and check it out.
#   update.ps1            -> latest sN tag
#   update.ps1 s1         -> that exact version (roll back)
#   update.ps1 -List      -> just list versions
param([string]$Version, [switch]$List)
$ErrorActionPreference = 'Continue'
$Dir = Split-Path -Parent $PSScriptRoot
Set-Location $Dir

git fetch origin --tags --force --prune
if ($LASTEXITCODE -ne 0) { throw 'Could not reach GitHub. Check the internet and retry.' }

$tags = git tag --list 's[0-9]*' | Sort-Object { [int]($_ -replace '^s(\d+).*','$1') }
if (-not $tags) { throw 'No S-versions published yet.' }
$current = (git tag --points-at HEAD --list "s[0-9]*" | Select-Object -First 1)

if ($List) {
  $tags | ForEach-Object { if ($_ -eq $current) { "$_  <- installed" } else { $_ } }
  return
}

$target = if ($Version) { $Version.ToLower() } else { @($tags)[-1] }
if ($tags -notcontains $target) { throw "No such version '$target'. Available: $($tags -join ', ')" }

if ($current -eq $target) { Write-Host "Already on $target." -ForegroundColor Green; return }

if (git status --porcelain) {
  $stash = "local-changes-$(Get-Date -Format yyyyMMdd-HHmmss)"
  git stash push -u -m $stash | Out-Null
  Write-Host "Local edits stashed as '$stash' (git stash list)." -ForegroundColor Yellow
}
git checkout -q $target 2>$null
if ($LASTEXITCODE -ne 0) { throw "Checkout of $target failed." }

$ver = (Select-String -Path agent.toml -Pattern '^version\s*=\s*"(.*)"').Matches.Groups[1].Value
$id  = (Select-String -Path agent.toml -Pattern '^id\s*=\s*"(.*)"').Matches.Groups[1].Value
Write-Host "Now on $target  ($id $ver)" -ForegroundColor Green
Write-Host 'In Booster Studio: reopen the project, then build > deploy > run.'
