<#
.SYNOPSIS
    Regenerates roles/ from the converter and PowerStig revisions pins.yml names.
.DESCRIPTION
    Builds the pinned converter, fetches the pinned PowerStig data, converts every STIG stigs.yml
    lists into roles/, records what each conversion did in conversion.json and refreshes the
    README's status table. Runs on Windows only, as the converter does.
#>
[CmdletBinding()]
param (
    # A converter module manifest to use instead of building the pinned ref, for trying a local change.
    [string] $ConverterModule,

    # Where the pinned repositories are cloned.
    [string] $WorkPath = (Join-Path (Split-Path $PSScriptRoot) '.work')
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot

Import-Module powershell-yaml
$pins = Get-Content -Path (Join-Path $root 'pins.yml') -Raw | ConvertFrom-Yaml
$stigs = (Get-Content -Path (Join-Path $root 'stigs.yml') -Raw | ConvertFrom-Yaml -Ordered).stigs

function Invoke-Git {
    git @args
    if ($LASTEXITCODE -ne 0) { throw "git $args exited with $LASTEXITCODE" }
}

function Get-PinnedRepository {
    param ($Pin, [string] $Path, [string[]] $SparsePath)

    if (Test-Path -Path $Path) { Remove-Item -Path $Path -Recurse -Force }
    Invoke-Git clone --quiet --filter=blob:none --no-checkout $Pin.repository $Path
    if ($SparsePath) { Invoke-Git -C $Path sparse-checkout set --no-cone @SparsePath }
    Invoke-Git -C $Path -c advice.detachedHead=false checkout --quiet $Pin.ref
}

$null = New-Item -Path $WorkPath -ItemType Directory -Force

if (-not $ConverterModule) {
    $converterPath = Join-Path $WorkPath 'PowerStigConverter'
    Get-PinnedRepository -Pin $pins.converter -Path $converterPath

    # DevBuild versions the module 0.0.0, so the build needs no GitVersion. The build resolves
    # its paths against the current directory.
    Push-Location -Path $converterPath
    try { & pwsh -NoProfile -File ./build.ps1 -ResolveDependency -Task DevBuild }
    finally { Pop-Location }
    if ($LASTEXITCODE -ne 0) { throw "The converter build exited with $LASTEXITCODE" }

    # The build installs the converter's own RequiredModules here.
    $env:PSModulePath = (Join-Path $converterPath 'build/modules') + [IO.Path]::PathSeparator + $env:PSModulePath
    $ConverterModule = Join-Path $converterPath 'build/PowerStigConverter/0.0.0/PowerStigConverter.psd1'
}
Import-Module -Name $ConverterModule -Force

$powerStigPath = Join-Path $WorkPath 'PowerStig'
Get-PinnedRepository -Pin $pins.powerstig -Path $powerStigPath -SparsePath 'source/StigData/Processed'

$rolesPath = Join-Path $root 'roles'

# A role whose STIG left stigs.yml goes with it, so roles/ never ships one nothing regenerates.
foreach ($stale in Get-ChildItem -Path $rolesPath -Directory -ErrorAction Ignore) {
    if ($stale.Name -notin $stigs.Values) {
        Write-Warning "Removing roles/$($stale.Name): stigs.yml no longer lists it."
        Remove-Item -Path $stale.FullName -Recurse -Force
    }
}

$roles = [ordered] @{}
foreach ($stigName in $stigs.Keys) {
    $roleName = $stigs[$stigName]
    Write-Host "Converting $stigName to $roleName"

    # Values DISA leaves blank stay blank and keep their asserts; a site answers them in inventory.
    $summary = New-AnsiblePlaybook -StigName $stigName -Path $powerStigPath -OutputPath $rolesPath -RoleName $roleName -AllowIncompleteOrganizationValue -PassThru 6>$null

    $meta = Get-Content -Path (Join-Path $summary.Role.Path 'meta/main.yml') -Raw | ConvertFrom-Yaml
    $skipped = [ordered] @{}
    foreach ($group in $summary.Skipped) { $skipped[$group.Reason] = @($group.RuleId).Count }

    $roles[$roleName] = [ordered] @{
        stig = $stigName
        stig_version = $summary.StigVersion
        platform = $meta.galaxy_info.platforms[0].name
        variable_prefix = $summary.VariablePrefix
        rules = $summary.RuleCount
        converted = @($summary.Converted).Count
        skipped = $skipped
        unanswered = @($summary.Unanswered | ForEach-Object { $_.Name })
    }
}

$conversion = [ordered] @{
    converter = $pins.converter.ref
    powerstig = $pins.powerstig.ref
    roles = $roles
}
$conversion | ConvertTo-Json -Depth 5 | Set-Content -Path (Join-Path $root 'conversion.json') -Encoding utf8NoBOM

& (Join-Path $PSScriptRoot 'Update-StatusTable.ps1')
