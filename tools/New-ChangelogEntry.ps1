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
        '| `{0}` | {1} | {2} |' -f $roleName, $role.stig, $role.stig_version
    }
) -join "`n"
