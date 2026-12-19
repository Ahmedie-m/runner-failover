# Dot-sourced before the command on Linux and macOS when written_for is windows. PowerShell 7 already runs the script;
# this only restores what differs on those systems.

# PowerShell drops aliases that clash with native commands on Linux and macOS, so a Windows script's `ls` or `cat`
# would call the native tool. Point them back at the cmdlets they mean on Windows.
$aliases = @{
  ls = 'Get-ChildItem'; dir = 'Get-ChildItem'; cp = 'Copy-Item'; mv = 'Move-Item'; rm = 'Remove-Item'
  cat = 'Get-Content'; ps = 'Get-Process'; kill = 'Stop-Process'; sort = 'Sort-Object'; diff = 'Compare-Object'
  tee = 'Tee-Object'; sleep = 'Start-Sleep'; write = 'Write-Output'; man = 'help'
}
foreach ($name in $aliases.Keys) {
  if (-not (Get-Alias $name -ErrorAction SilentlyContinue)) { Set-Alias -Name $name -Value $aliases[$name] -Scope Global }
}

# Windows environment variables scripts commonly read.
if (-not $env:USERPROFILE) { $env:USERPROFILE = $HOME }
if (-not $env:TEMP) { $env:TEMP = [System.IO.Path]::GetTempPath() }
if (-not $env:TMP) { $env:TMP = $env:TEMP }
if (-not $env:USERNAME) { $env:USERNAME = [Environment]::UserName }
if (-not $env:COMPUTERNAME) { $env:COMPUTERNAME = [Environment]::MachineName }
