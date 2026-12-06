# Build the Ice Bath watch app.
#   .\build.ps1                     -> bin\IceBath-vivoactive4.prg
#   .\build.ps1 -Device fenix7      -> bin\IceBath-fenix7.prg (copy to GARMIN\APPS on the watch)
#   .\build.ps1 -Device vivoactive4 -Run   -> also starts it in the simulator
#   .\build.ps1 -Device fenix7 -Config $HOME\.garmin\neighbour.json -Suffix -neighbour
param(
    [string]$Device = 'vivoactive4',
    [string]$Config = '',     # personal defaults file, see below
    [string]$Suffix = '',     # added to the output name, e.g. -neighbour
    [switch]$Run
)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$key = Join-Path $env:USERPROFILE '.garmin\developer_key.der'

# SDK chosen in the SDK Manager ("Use this SDK"), else the newest one installed
$sdk = $null
$cfg = Join-Path $env:APPDATA 'Garmin\ConnectIQ\current-sdk.cfg'
if (Test-Path $cfg) { $sdk = (Get-Content $cfg -Raw).Trim() }
if (-not $sdk -or -not (Test-Path $sdk)) {
    $sdk = Get-ChildItem (Join-Path $env:APPDATA 'Garmin\ConnectIQ\Sdks') -Directory |
        Sort-Object Name | Select-Object -Last 1 -ExpandProperty FullName
}
if (-not $sdk) { throw 'No Connect IQ SDK found: download one in the SDK Manager.' }
$bin = Join-Path $sdk 'bin'

if (-not $env:JAVA_HOME) {
    $jdk = Get-ChildItem 'C:\Program Files\Eclipse Adoptium' -Directory -ErrorAction SilentlyContinue |
        Sort-Object Name | Select-Object -Last 1 -ExpandProperty FullName
    if ($jdk) { $env:JAVA_HOME = $jdk; $env:PATH = "$jdk\bin;$env:PATH" }
}

New-Item -ItemType Directory -Force (Join-Path $here 'bin') | Out-Null
$out = Join-Path $here "bin\IceBath-$Device$Suffix.prg"

# Personal defaults (name, club server + watch key) for a copy installed over USB, where the
# Garmin Connect app cannot show settings. They live outside the repo, e.g.
#   %USERPROFILE%\.garmin\icebath.json  = output of "sudo icebath key <person> watch" on the server:
#   { "name": "Ann", "server": "https://example.org/api", "keyId": "k...", "keySecret": "<64 hex>" }
# and are written only into a temporary copy of the project.
$project = $here
if (-not $Config) { $Config = Join-Path $env:USERPROFILE '.garmin\icebath.json' }
if (Test-Path $Config) {
    $c = Get-Content $Config -Raw | ConvertFrom-Json
    $project = Join-Path $env:TEMP 'icebath-build'
    Remove-Item $project -Recurse -Force -ErrorAction SilentlyContinue
    Copy-Item $here $project -Recurse -Exclude bin
    $pf = Join-Path $project 'resources\settings\properties.xml'
    $px = [xml](Get-Content $pf -Raw)
    foreach ($k in 'name', 'server', 'keyId', 'keySecret', 'prepSec', 'targetSec') {
        if ($c.$k -ne $null) { ($px.properties.property | Where-Object id -eq $k).InnerText = [string]$c.$k }
    }
    $px.Save($pf)
    Write-Host "Using personal defaults from $Config"
}
$ErrorActionPreference = 'Continue'   # compiler warnings go to stderr; judge by exit code
&(Join-Path $bin 'monkeyc.bat') -o $out -f (Join-Path $project 'monkey.jungle') -y $key -d $Device -w
if ($LASTEXITCODE -ne 0) { throw "Build failed ($LASTEXITCODE)" }
Write-Host "Built $out"
if ($project -ne $here) { Remove-Item $project -Recurse -Force }   # drop the copy holding personal values

if ($Run) {
    if (-not (Get-Process simulator -ErrorAction SilentlyContinue)) {
        Start-Process (Join-Path $bin 'connectiq.bat')
        Start-Sleep 6
    }
    & (Join-Path $bin 'monkeydo.bat') $out $Device
}
