<#
.SYNOPSIS
    Renders the README's status table from conversion.json and verified.yml.
.DESCRIPTION
    A Linux role is partial whatever its lab record. A Windows role is lab-verified while
    verified.yml records a pass at its current STIG version, and generated otherwise.
#>
[CmdletBinding()]
param (
    # Fail if the README's table is out of date instead of rewriting it.
    [switch] $Check
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot

# The converter may already have loaded its own copy; a second one clashes on its aliases.
if (-not (Get-Module -Name powershell-yaml)) { Import-Module powershell-yaml }
$conversion = Get-Content -Path (Join-Path $root 'conversion.json') -Raw | ConvertFrom-Json -AsHashtable
$verified = (Get-Content -Path (Join-Path $root 'verified.yml') -Raw | ConvertFrom-Yaml).verified
if ($null -eq $verified) { $verified = @{} }

# PowerStig names a revision 2.8; DISA calls it V2R8.
function Format-StigVersion ([string] $Version) {
    $major, $release = $Version -split '\.', 2
    'V{0}R{1}' -f $major, $release
}

$rows = foreach ($roleName in $conversion.roles.Keys) {
    $role = $conversion.roles[$roleName]
    $pass = $verified[$roleName]

    $status = if ($role.platform -ne 'Windows') { 'partial' }
        elseif ($pass -and [string] $pass.stig_version -eq $role.stig_version) { 'lab-verified' }
        else { 'generated' }

    '| `{0}` | {1} | {2} | {3} of {4} | {5} |' -f $roleName, $role.stig, (Format-StigVersion $role.stig_version), $role.converted, $role.rules, $status
}

$table = @(
    '<!-- status:start -->'
    '| Role | STIG | Version | Rules converted | Status |'
    '| --- | --- | --- | --- | --- |'
    $rows
    '<!-- status:end -->'
) -join "`n"

$readmePath = Join-Path $root 'README.md'
$readme = Get-Content -Path $readmePath -Raw
$updated = [regex]::Replace($readme, '(?s)<!-- status:start -->.*?<!-- status:end -->', { $table })

if ($Check) {
    if ($updated -ne $readme) { throw 'The README status table is out of date. Run tools/Update-StatusTable.ps1.' }
    return
}

Set-Content -Path $readmePath -Value $updated -NoNewline -Encoding utf8NoBOM
