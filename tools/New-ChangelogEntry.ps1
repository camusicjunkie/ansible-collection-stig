<#
.SYNOPSIS
    Drafts a CHANGELOG section for a release: the pins and each role's STIG version.
.DESCRIPTION
    Prints the section for pasting into CHANGELOG.md above the previous release. The changes
    themselves are written by hand.
#>
[CmdletBinding()]
param (
    [Parameter(Mandatory)]
    [string] $Version
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$conversion = Get-Content -Path (Join-Path $root 'conversion.json') -Raw | ConvertFrom-Json -AsHashtable

@(
    '## [{0}] - {1:yyyy-MM-dd}' -f $Version, (Get-Date)
    ''
    '### Changed'
    ''
    '- '
    ''
    '### Generated from'
    ''
    '- PowerStigConverter `{0}`' -f $conversion.converter
    '- PowerStig `{0}`' -f $conversion.powerstig
    ''
    '| Role | STIG | Version |'
    '| --- | --- | --- |'
    foreach ($roleName in $conversion.roles.Keys) {
        $role = $conversion.roles[$roleName]
        # PowerStig names a revision 2.8; DISA calls it V2R8.
        $major, $release = $role.stig_version -split '\.', 2
        '| `{0}` | {1} | V{2}R{3} |' -f $roleName, $role.stig, $major, $release
    }
) -join "`n"
