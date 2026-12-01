# ASEM ARC 2026 - one-shot Windows setup.
# Run in PowerShell:  irm https://raw.githubusercontent.com/KuuminKochi/asem-arc/main/windows/setup.ps1 | iex
# Installs Git + Docker Desktop, pulls the simulator image, clones the repo, checks out the latest S-version,
# and puts an "Update ASEM bot" shortcut on the Desktop.
$ErrorActionPreference = 'Continue'
$Repo  = 'https://github.com/KuuminKochi/asem-arc.git'
$Dir   = Join-Path $env:USERPROFILE 'asem-arc'
$Image = 'virtual-robot:0.9.10-alpha-humble'

function Step($m) { Write-Host "`n==> $m" -ForegroundColor Cyan }
function Have($c) { [bool](Get-Command $c -ErrorAction SilentlyContinue) }
function RefreshPath {
  $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
}

Step 'Checking winget'
if (-not (Have winget)) { throw 'winget not found. Update "App Installer" from the Microsoft Store, then rerun.' }

Step 'Git'
if (-not (Have git)) {
  winget install -e --id Git.Git --silent --accept-package-agreements --accept-source-agreements
  RefreshPath
}

Step 'Docker Desktop'
if ($env:ASEM_SKIP_DOCKER) { Write-Host 'skipped (ASEM_SKIP_DOCKER)' }
elseif (-not (Have docker)) {
  winget install -e --id Docker.DockerDesktop --silent --accept-package-agreements --accept-source-agreements
  RefreshPath
  Write-Host 'Docker Desktop was just installed. Reboot if it asks, open Docker Desktop once and accept the terms, then rerun this script.' -ForegroundColor Yellow
  if (-not (Have docker)) { exit 0 }
}
if (-not $env:ASEM_SKIP_DOCKER) { docker info *> $null }
if (-not $env:ASEM_SKIP_DOCKER -and $LASTEXITCODE -ne 0) {
  Write-Host 'Starting Docker Desktop...'
  $dd = "$env:ProgramFiles\Docker\Docker\Docker Desktop.exe"
  if (Test-Path $dd) { Start-Process $dd }
  for ($i = 0; $i -lt 60; $i++) { Start-Sleep 5; docker info *> $null; if ($LASTEXITCODE -eq 0) { break } }
  if ($LASTEXITCODE -ne 0) { throw 'Docker is not running. Open Docker Desktop, wait until it says "running", then rerun.' }
}

Step "Simulator image ($Image)"
if ($env:ASEM_SKIP_DOCKER) { Write-Host 'skipped' } else { docker pull $Image }
if (-not $env:ASEM_SKIP_DOCKER -and $LASTEXITCODE -ne 0) { Write-Host "Could not pull $Image. Follow Booster's Docker guide in Booster Studio (it may need a login), then rerun." -ForegroundColor Yellow }

Step 'Bot code'
if (Test-Path (Join-Path $Dir '.git')) { Write-Host "Already cloned at $Dir" }
else { git clone $Repo $Dir }

Step 'Latest S-version'
& (Join-Path $Dir 'windows\update.ps1')

Step 'Desktop shortcut'
$ws  = New-Object -ComObject WScript.Shell
$lnk = $ws.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'Update ASEM bot.lnk'))
$lnk.TargetPath  = 'powershell.exe'
$lnk.Arguments   = "-NoProfile -ExecutionPolicy Bypass -NoExit -File `"$Dir\windows\update.ps1`""
$lnk.WorkingDirectory = $Dir
$lnk.Save()

Step 'Booster Studio'
$studio = Get-ChildItem "$env:LOCALAPPDATA\Programs","$env:ProgramFiles" -Filter '*Booster*Studio*' -ErrorAction SilentlyContinue | Select-Object -First 1
if ($studio) { Write-Host "Found: $($studio.FullName)" }
elseif ($env:ASEM_SKIP_DOCKER) { Write-Host 'skipped' }
else {
  Write-Host 'Booster Studio is not installed. Opening the download page - install it, sign in, then continue below.' -ForegroundColor Yellow
  Start-Process 'https://studio.booster.tech/'
}

Write-Host "`nDone. Code is in $Dir" -ForegroundColor Green
Write-Host 'In Booster Studio: open that folder as a project, pick Booster T1 or K1, then activate > build > deploy > run.'
Write-Host 'When a new S-version is announced, double-click "Update ASEM bot" on the Desktop.'
