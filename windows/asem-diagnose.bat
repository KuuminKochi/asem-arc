<# :
@echo off
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath '%~f0')"
pause
exit /b
#>
# ASEM bot diagnostic: read-only. Writes booster-debug.txt to the Desktop.
$out = Join-Path ([Environment]::GetFolderPath('Desktop')) 'booster-debug.txt'
function Section($title, [scriptblock]$cmd) {
  Write-Host "Checking $title..."
  "`r`n===== $title =====" | Add-Content $out
  try { & $cmd 2>&1 | Out-String -Width 200 | Add-Content $out } catch { "ERROR: $_" | Add-Content $out }
}
"ASEM diagnostic $(Get-Date)" | Set-Content $out
Section 'Windows, CPU, RAM' {
  Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, @{n='TotalGB';e={[math]::Round($_.TotalVisibleMemorySize/1MB,1)}}, @{n='FreeGB';e={[math]::Round($_.FreePhysicalMemory/1MB,1)}} | Format-List
  Get-CimInstance Win32_Processor | Select-Object Name, NumberOfLogicalProcessors | Format-List
}
Section 'Disk' { Get-PSDrive -PSProvider FileSystem | Format-Table Name, Used, Free }
Section 'WSL' { $env:WSL_UTF8 = 1; wsl --status; wsl -l -v }
Section 'Docker version' { docker version }
Section 'Docker info' { docker info }
Section 'Images' { docker images }
Section 'Containers' { docker ps -a }
Section 'Usage' { docker stats --no-stream }
foreach ($c in (docker ps -a --format '{{.Names}}' 2>$null | Where-Object { $_ -match '(-k1|-t1|^agent-dev)' })) {
  Section "State of $c" { docker inspect --format '{{json .State}}' $c }
  Section "Processes in $c" { docker top $c }
  Section "Logs of $c" { docker logs --tail 150 $c }
}
Section 'Bot version' {
  $d = Join-Path $env:USERPROFILE 'asem-arc'
  if (Test-Path $d) { git -C $d log --oneline -3; git -C $d status --short } else { "No folder at $d" }
}
Section 'Booster log files (names only)' {
  Get-ChildItem $env:APPDATA, $env:LOCALAPPDATA -Directory -Filter '*booster*' -ErrorAction SilentlyContinue |
    ForEach-Object { Get-ChildItem $_.FullName -Recurse -Filter *.log -ErrorAction SilentlyContinue } |
    Sort-Object LastWriteTime -Descending | Select-Object -First 15 LastWriteTime, Length, FullName | Format-List
}
Write-Host "`nDone. Send this file: $out"
