<#
.SYNOPSIS
  Builds the Stormy Night VSIX from StormyNight.pkgdef.
.DESCRIPTION
  Uses Visual Studio's MSBuild, found with vswhere: the VSSDK targets that make the VSIX's manifest.json and
  catalog.json don't run under the dotnet CLI. Regenerate the pkgdef first with `nvim -l scripts/extras.lua`.
  The VSIX lands in bin/<Configuration>/net472/.
#>
param([string]$Configuration = 'Release')
$ErrorActionPreference = 'Stop'

$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
if (-not (Test-Path $vswhere)) { throw "vswhere.exe not found at $vswhere - is Visual Studio installed?" }
$msbuild = & $vswhere -latest -prerelease -requires Microsoft.Component.MSBuild -find 'MSBuild\**\Bin\MSBuild.exe' |
  Select-Object -First 1
if (-not $msbuild) { throw 'MSBuild not found in any Visual Studio install.' }

& $msbuild (Join-Path $PSScriptRoot 'StormyNight.csproj') -restore "-p:Configuration=$Configuration" -v:minimal -nologo
if ($LASTEXITCODE) { exit $LASTEXITCODE }
Get-ChildItem (Join-Path $PSScriptRoot "bin\$Configuration") -Recurse -Filter *.vsix | ForEach-Object FullName
