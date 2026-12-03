<#
  Publishes a new Inkwell release in one step:
    1. bumps the version in Inkwell\Inkwell.csproj and repo.json (they must match),
    2. commits everything that changed,
    3. pushes to GitHub, which builds and publishes the release automatically.

  Usage (from this folder):
    .\release.cmd                         -> next patch version, e.g. 0.17.0.0 -> 0.17.1.0
    .\release.cmd "Added outgoing tells"  -> same, with your own commit message
    .\release.cmd "Big update" 0.18.0     -> a specific version
#>
param(
    [string]$Message = "",
    [string]$Version = ""
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

$csproj = "Inkwell\Inkwell.csproj"
$repoJson = "repo.json"

$projText = Get-Content $csproj -Raw
if ($projText -notmatch '<Version>([\d\.]+)</Version>') { throw "Couldn't find <Version> in $csproj" }
$current = $Matches[1]

if ($Version -eq "") {
    $parts = $current.Split('.') + @('0','0','0','0') | Select-Object -First 4
    $parts[2] = [string]([int]$parts[2] + 1)
    $parts[3] = '0'
    $new = $parts -join '.'
} else {
    $parts = $Version.Split('.') + @('0','0','0','0') | Select-Object -First 4
    $new = $parts -join '.'
}

if ($Message -eq "") { $Message = "Release v$new" }

Write-Host "Version: $current -> $new" -ForegroundColor Cyan

$projText = $projText -replace '<Version>[\d\.]+</Version>', "<Version>$new</Version>"
[System.IO.File]::WriteAllText((Resolve-Path $csproj), $projText)

$jsonText = Get-Content $repoJson -Raw
$jsonText = $jsonText -replace '"AssemblyVersion":\s*"[\d\.]+"', "`"AssemblyVersion`": `"$new`""
[System.IO.File]::WriteAllText((Resolve-Path $repoJson), $jsonText)

git add -A
git commit -m "$Message (v$new)"
if ($LASTEXITCODE -ne 0) { throw "git commit failed" }
git push
if ($LASTEXITCODE -ne 0) { throw "git push failed" }

Write-Host ""
Write-Host "Pushed v$new. GitHub is building the release now (about 1-2 minutes):" -ForegroundColor Green
Write-Host "  https://github.com/Wyse2011/Inkwell/actions"
