# Copyright (c) 2026 Neil Colvin. MIT License; see LICENSE.
# Shared source: oznetmaster/BuildAutomation/PublicDriverPackaging.
[CmdletBinding()]
param([Parameter(Mandatory)][string[]]$Path, [string]$DriverLicensePath)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
$script:archiveCount = 0
$script:driverPackageCount = 0
$limit = 256MB
if (!$DriverLicensePath) {
    $DriverLicensePath = if ((Split-Path $PSScriptRoot -Leaf) -eq 'PublicDriverPackaging') {
        Join-Path $PSScriptRoot '../DriverPackaging/LICENSE'
    } else { Join-Path $PSScriptRoot '../LICENSE' }
}
$utf8 = [Text.UTF8Encoding]::new($false, $true)
$license = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $DriverLicensePath).Path, $utf8).ReplaceLineEndings("`n").Trim()
if ($license -notmatch '(?im)^Copyright\b.*\p{L}{2}' -or $license -notmatch 'Permission is hereby granted') {
    throw "Expected the reviewed driver copyright and MIT license terms in $DriverLicensePath."
}

function Assert-DriverNotice([IO.Compression.ZipArchive]$Archive, [string]$Label) {
    $name = 'THIRD-PARTY-NOTICES.txt'
    $found = @($Archive.Entries | Where-Object { $_.FullName -ieq $name })
    if ($found.Count -ne 1 -or $found[0].FullName -cne $name -or $found[0].Length -le 0 -or $found[0].Length -gt 16MB) {
        throw "Expected exactly one root $name (1 byte to 16 MiB) in $Label."
    }
    $inputStream = $found[0].Open()
    try {
        $bytes = [byte[]]::new($found[0].Length)
        $offset = 0
        while ($offset -lt $bytes.Length) {
            $read = $inputStream.Read($bytes, $offset, $bytes.Length - $offset)
            if (!$read) { throw "Truncated $name in $Label." }
            $offset += $read
        }
        if ($inputStream.ReadByte() -ne -1) { throw "Invalid $name size in $Label." }
    } finally { $inputStream.Dispose() }
    $notice = $utf8.GetString($bytes).ReplaceLineEndings("`n")
    if ($notice.Contains([char]0) -or !$notice.Contains($license)) {
        throw "Missing complete driver copyright and LICENSE text in $Label!$name. Stage the reviewed notices before packaging."
    }
}

function Test-Archive([IO.Stream]$Stream, [string]$Label, [int]$Depth) {
    if ($Depth -gt 6) { throw "Public artifact nesting exceeds the inspection limit: $Label" }
    $archive = [IO.Compression.ZipArchive]::new($Stream, [IO.Compression.ZipArchiveMode]::Read, $true)
    try {
        $script:archiveCount++
        if ($archive.Entries.Count -gt 100000) { throw "Public artifact has too many entries: $Label" }
        if ($Label.EndsWith('.pkg', [StringComparison]::OrdinalIgnoreCase)) { Assert-DriverNotice $archive $Label }
        foreach ($entry in $archive.Entries) {
            $name = $entry.FullName.Replace('\', '/')
            if ($name.EndsWith('/')) { continue }
            $extension = [IO.Path]::GetExtension($name).ToLowerInvariant()
            if ($extension -eq '.pdf') { throw "Submission-only PDF in public artifact: $Label!$name" }
            if ($extension -notin @('.pkg', '.nupkg', '.snupkg', '.zip')) { continue }
            if ($extension -eq '.pkg') { $script:driverPackageCount++ }
            if ($entry.Length -gt $limit) { throw "Nested public archive exceeds the inspection limit: $Label!$name" }
            $source = $entry.Open()
            $memory = [IO.MemoryStream]::new()
            try {
                $buffer = [byte[]]::new(65536)
                while (($count = $source.Read($buffer, 0, $buffer.Length)) -gt 0) {
                    if ($memory.Length + $count -gt $limit) { throw "Nested public archive exceeds the inspection limit: $Label!$name" }
                    $memory.Write($buffer, 0, $count)
                }
                $memory.Position = 0
                Test-Archive $memory "$Label!$name" ($Depth + 1)
            } finally { $memory.Dispose(); $source.Dispose() }
        }
    } finally { $archive.Dispose() }
}

$pathComparison = if ($IsWindows) { [StringComparer]::OrdinalIgnoreCase } else { [StringComparer]::Ordinal }
$files = [Collections.Generic.HashSet[string]]::new($pathComparison)
foreach ($selected in $Path) {
    $item = Get-Item -LiteralPath $selected -ErrorAction Stop
    if ($item.PSIsContainer) {
        foreach ($file in Get-ChildItem -LiteralPath $item.FullName -File -Recurse) { [void]$files.Add($file.FullName) }
    } else { [void]$files.Add($item.FullName) }
}
foreach ($file in $files) {
    $extension = [IO.Path]::GetExtension($file).ToLowerInvariant()
    if ($extension -eq '.pdf') { throw "Submission-only PDF among public release assets: $file" }
    if ($extension -notin @('.pkg', '.nupkg', '.snupkg', '.zip')) { continue }
    if ($extension -eq '.pkg') { $script:driverPackageCount++ }
    $stream = [IO.File]::OpenRead($file)
    try { Test-Archive $stream ([IO.Path]::GetFileName($file)) 0 }
    finally { $stream.Dispose() }
}
if ($script:archiveCount -eq 0) { throw 'No public package or archive was inspected. Select the actual release assets.' }
Write-Output "Public packaging verified: $($files.Count) files, $script:archiveCount archives, $script:driverPackageCount licensed driver payloads, no submission PDFs."
