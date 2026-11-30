# Copyright (c) 2026 Neil Colvin. MIT License with Commons Clause; see LICENSE.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$PackagePath,
    [Parameter(Mandatory)][string]$Version,
    [Parameter(Mandatory)][string]$OutputDirectory,
    [Parameter(Mandatory)][string]$ReleaseNotesPath,
    [string]$DisplayName,
    [switch]$EmitGitHubOutput
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$config = Get-Content -LiteralPath "$root/build/driver-release.json" -Raw | ConvertFrom-Json
if (@($config.packages).Count -ne 1) { throw 'Expected one Kasa/Tapo release package configuration.' }
$package = $config.packages[0]
if (!$DisplayName) { $DisplayName = $package.displayName }
$output = [IO.Path]::GetFullPath($OutputDirectory, $root)
$null = [IO.Directory]::CreateDirectory($output)
if (Get-ChildItem -LiteralPath $output -Filter '*.nupkg' -File) { throw 'Choose a staging directory without any NuGet packages.' }
$staging = Join-Path $output ('.nuget-' + [guid]::NewGuid().ToString('N'))
$null = [IO.Directory]::CreateDirectory($staging)
$packEnvironment = @{
    DRIVER_REPOSITORY = $root
    DRIVER_PROJECT = $package.project
    DRIVER_PACKAGE = $PackagePath
    DRIVER_VERSION = $Version
    DRIVER_NUGET_ID = $package.id
    DRIVER_DISPLAY_NAME = $DisplayName
    DRIVER_VENDOR = $package.vendor
    DRIVER_CATEGORY = $package.category
    DRIVER_NOTES = $ReleaseNotesPath
    DRIVER_MANIFEST_NAME = 'crestron-driver-package.json'
    DRIVER_INCLUDE_PAYLOAD_SHA256 = 'false'
    RUNNER_TEMP = $staging
    GITHUB_OUTPUT = $null
}
$previousEnvironment = @{}
$wrapperName = "$($package.id).$Version.nupkg"
try {
    foreach ($entry in $packEnvironment.GetEnumerator()) {
        $previousEnvironment[$entry.Key] = [Environment]::GetEnvironmentVariable($entry.Key)
        [Environment]::SetEnvironmentVariable($entry.Key, $entry.Value)
    }
    & "$root/build/Invoke.ps1" -Task pack-driver-nuget -SharedDriverPackaging
    $wrappers = @(Get-ChildItem -LiteralPath (Join-Path $staging 'nuget-package') -Filter '*.nupkg' -File)
    if ($wrappers.Count -ne 1 -or $wrappers[0].Name -cne $wrapperName) { throw 'Expected exactly one matching NuGet package.' }
    & "$PSScriptRoot/Test-NuGetDocumentation.ps1" -PackagePath $wrappers[0].FullName
    Move-Item -LiteralPath $wrappers[0].FullName -Destination $output
} finally {
    foreach ($entry in $previousEnvironment.GetEnumerator()) {
        [Environment]::SetEnvironmentVariable($entry.Key, $entry.Value)
    }
    $resolvedStaging = (Resolve-Path -LiteralPath $staging).Path
    if ([IO.Path]::GetDirectoryName($resolvedStaging) -eq [IO.Path]::TrimEndingDirectorySeparator($output)) {
        Remove-Item -LiteralPath $resolvedStaging -Recurse -Force
    }
}
if ($EmitGitHubOutput -and $env:GITHUB_OUTPUT) {
    "nupkg_path=$(Join-Path $output $wrapperName)" >> $env:GITHUB_OUTPUT
}
