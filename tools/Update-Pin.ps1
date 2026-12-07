<#
.SYNOPSIS
    Moves pins.yml to new converter and PowerStig refs.
.DESCRIPTION
    'latest' resolves to the newest release tag: vX.Y.Z for the converter, X.Y.Z-PSGallery for
    PowerStig. A converter with no release tag keeps its pin. Writes changed=true|false and a PR
    body to GITHUB_OUTPUT when run in Actions.
#>
[CmdletBinding()]
param (
    [string] $Converter = 'latest',
    [string] $PowerStig = 'latest'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$pinsPath = Join-Path $root 'pins.yml'

Import-Module powershell-yaml
$pins = Get-Content -Path $pinsPath -Raw | ConvertFrom-Yaml

function Get-LatestTag ([string] $Repository, [string] $Pattern) {
    $tags = git ls-remote --tags --refs $Repository | ForEach-Object { ($_ -split 'refs/tags/')[1] }
    if ($LASTEXITCODE -ne 0) { throw "git ls-remote $Repository exited with $LASTEXITCODE" }

    $tags | Where-Object { $_ -match $Pattern } |
        Sort-Object -Property { [version] ($_ -replace '^v' -replace '-.*$') } |
        Select-Object -Last 1
}

$wanted = [ordered] @{
    converter = if ($Converter -eq 'latest') { Get-LatestTag $pins.converter.repository '^v\d+\.\d+\.\d+$' } else { $Converter }
    powerstig = if ($PowerStig -eq 'latest') { Get-LatestTag $pins.powerstig.repository '^\d+\.\d+\.\d+-PSGallery$' } else { $PowerStig }
}

# Rewritten line by line so the file's comments survive.
$section = $null
$changes = [System.Collections.Generic.List[string]]::new()
$lines = foreach ($line in Get-Content -Path $pinsPath) {
    if ($line -match '^(\w+):\s*$') { $section = $matches[1] }

    $new = if ($section) { $wanted[$section] }
    if ($line -match '^(\s+ref:\s*)(\S+)\s*$' -and $new -and $new -ne $matches[2]) {
        $changes.Add(('- {0}: `{1}` to `{2}`' -f $section, $matches[2], $new))
        $line = $matches[1] + $new
    }
    $line
}

if (-not $wanted.converter) { Write-Warning 'The converter has no release tag yet, so its pin is unchanged.' }

if ($changes.Count) {
    Set-Content -Path $pinsPath -Value $lines -Encoding utf8NoBOM
    $changes | Write-Host
}

if ($env:GITHUB_OUTPUT) {
    $body = (@('Moves the pins and regenerates the roles from them.', '') + $changes) -join "`n"
    @(
        'changed={0}' -f ($changes.Count -gt 0).ToString().ToLower()
        'body<<EOF'
        $body
        'EOF'
    ) | Add-Content -Path $env:GITHUB_OUTPUT -Encoding utf8NoBOM
}
