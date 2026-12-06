#Requires -Version 7.0
<#
.SYNOPSIS
Previews or quarantines the verified YQS Client files and optionally their download.
.DESCRIPTION
With no switch, reads local metadata and prints the plan. -Quarantine moves
files that match the accompanying inventory into a sibling folder. This
preserves project files and any files that differ from the original inventory.
A registered installation or an active reference requires its own uninstall.
-PurgeQuarantine takes the destination printed during quarantine and asks
before permanently deleting it.
#>
[CmdletBinding(DefaultParameterSetName = 'Client', SupportsShouldProcess, ConfirmImpact = 'Medium')]
param(
    [string] $ClientFolder = (Join-Path (Split-Path -Parent $PSScriptRoot) 'client'),
    [Parameter(ParameterSetName = 'Client')]
    [switch] $Quarantine,
    [Parameter(ParameterSetName = 'Client')]
    [switch] $IncludeDownloadedArchive,
    [Parameter(Mandatory, ParameterSetName = 'Purge')]
    [string] $PurgeQuarantine
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
function Confirm-FileIdentity([string] $Path, [string] $ExpectedSHA256) {
    $file = Get-Item -LiteralPath $Path -Force
    if ($file -isnot [IO.FileInfo] -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Expected a regular file at $Path."
    }
    if ((Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash -ine $ExpectedSHA256) {
        throw "The file differs from the inspected copy at $Path."
    }
    return $file
}

if ($PSCmdlet.ParameterSetName -eq 'Purge') {
    $expectedParent = [IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($ClientFolder))
    $target = Get-Item -LiteralPath $PurgeQuarantine -Force
    if ($target -isnot [IO.DirectoryInfo] -or $null -eq $target.Parent -or
        $target.Parent.FullName -ine $expectedParent -or
        $target.Name -notmatch '^YQS-Quarantine-\d{8}-\d{6}-[a-f0-9]{8}$') {
        throw 'Specify the exact YQS quarantine destination printed during quarantine.'
    }
    for ($ancestor = $target; $null -ne $ancestor; $ancestor = $ancestor.Parent) {
        if ($ancestor.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "A linked directory was found at $($ancestor.FullName)."
        }
    }
    $links = @(Get-ChildItem -LiteralPath $target.FullName -Force -Recurse -Attributes ReparsePoint)
    if ($links.Count) { throw 'The quarantine contains linked items. Review it before deleting it.' }
    $children = @(Get-ChildItem -LiteralPath $target.FullName -Force)
    foreach ($child in $children) {
        if (($child -is [IO.DirectoryInfo] -and $child.Name -ine 'yqsclient') -or
            ($child -is [IO.FileInfo] -and $child.Name -ine 'yqsclient.7z')) {
            throw "Unexpected top-level item $($child.FullName)."
        }
    }
    $null = Confirm-FileIdentity (Join-Path $target.FullName 'yqsclient\yqsclient.exe') '052c7018ad7f6b0cda1f0eab43fef0d48a517a0791bdc3a3c1132aa12730d58e'
    $null = Confirm-FileIdentity (Join-Path $target.FullName 'yqsclient\yqslauncher.exe') '751539c29d803a6729c21faa03b9d92b013d9f9161064aec8c4d34a2de2acaf0'
    $quarantinedArchive = Join-Path $target.FullName 'yqsclient.7z'
    if (Test-Path -LiteralPath $quarantinedArchive) {
        $null = Confirm-FileIdentity $quarantinedArchive '690f5f4aca20fff9bbee58c897a8d8966af0dc0b7e39188e26360f374e2f4b0b'
    }
    if ($PSCmdlet.ShouldProcess($target.FullName, 'Permanently delete the verified YQS quarantine')) {
        Remove-Item -LiteralPath $target.FullName -Recurse -Force -Confirm
    }
    return
}

$folder = Get-Item -LiteralPath $ClientFolder -Force
if ($folder -isnot [IO.DirectoryInfo] -or $folder.Name -notin @('client', 'yqsclient') -or $null -eq $folder.Parent) {
    throw 'Specify the YQS Client directory named client or yqsclient.'
}
for ($ancestor = $folder; $null -ne $ancestor; $ancestor = $ancestor.Parent) {
    if ($ancestor.Attributes -band [IO.FileAttributes]::ReparsePoint) {
        throw "Resolve the linked path before continuing. Linked directory found at $($ancestor.FullName)."
    }
}
$root = $folder.FullName
$prefix = $root + [IO.Path]::DirectorySeparatorChar

function Test-ClientPath([string] $PathOrCommand) {
    if ([string]::IsNullOrWhiteSpace($PathOrCommand)) { return $false }
    $expanded = [Environment]::ExpandEnvironmentVariables($PathOrCommand).Trim()
    if ($expanded -match '^"([^"]+)"') {
        $candidate = $Matches[1]
    } elseif ($expanded -match '^(.+?\.exe)(?:\s|$)') {
        $candidate = $Matches[1]
    } else {
        $candidate = $expanded
    }
    if (-not [IO.Path]::IsPathFullyQualified($candidate)) { return $false }
    try { $absolute = [IO.Path]::GetFullPath($candidate) } catch { return $false }
    return $absolute.Equals($root, [StringComparison]::OrdinalIgnoreCase) -or
        $absolute.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)
}

$null = Confirm-FileIdentity (Join-Path $root 'yqsclient.exe') '052c7018ad7f6b0cda1f0eab43fef0d48a517a0791bdc3a3c1132aa12730d58e'
$null = Confirm-FileIdentity (Join-Path $root 'yqslauncher.exe') '751539c29d803a6729c21faa03b9d92b013d9f9161064aec8c4d34a2de2acaf0'


$inventoryPath = Join-Path $PSScriptRoot 'YQS-file-inventory.csv'
$knownDirectories = @('commoditypic', 'face', 'files', 'images', 'locales', 'xml')
$knownRootExtensions = @('.bak', '.bin', '.bmp', '.dll', '.exe', '.gif', '.htm', '.html', '.ico', '.jpg', '.pak', '.png', '.save', '.xml')
$planned = [Collections.Generic.List[object]]::new()
$preserved = [Collections.Generic.List[string]]::new()
$seen = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
$missing = 0
foreach ($row in (Import-Csv -LiteralPath $inventoryPath | Where-Object Scope -eq 'install')) {
    $rel = $row.RelativePath
    $parts = @($rel -split '[\\/]')
    if ([string]::IsNullOrWhiteSpace($rel) -or [IO.Path]::IsPathRooted($rel) -or
        $parts -contains '..' -or $parts -contains '.' -or $parts -contains '' -or
        ($parts.Count -eq 1 -and [IO.Path]::GetExtension($rel) -notin $knownRootExtensions) -or
        ($parts.Count -gt 1 -and $parts[0] -notin $knownDirectories) -or
        $row.SHA256 -notmatch '^[0-9a-f]{64}$' -or -not $seen.Add(($parts -join '\'))) {
        throw "Invalid client inventory row for $rel."
    }
    $path = [IO.Path]::GetFullPath((Join-Path $root $rel))
    if (-not $path.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Inventory path is outside the client folder. $rel"
    }
    $linkedParent = $false
    for ($parent = [IO.Path]::GetDirectoryName($path); $parent -ine $root;
         $parent = [IO.Path]::GetDirectoryName($parent)) {
        if ((Test-Path -LiteralPath $parent) -and
            ((Get-Item -LiteralPath $parent -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            $linkedParent = $true
            break
        }
    }
    if ($linkedParent) {
        $preserved.Add("$rel has a linked parent directory")
        continue
    }
    if (-not (Test-Path -LiteralPath $path)) {
        $missing++
        continue
    }
    $file = Get-Item -LiteralPath $path -Force
    if ($file -isnot [IO.FileInfo] -or
        ($file.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
        (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ine $row.SHA256) {
        $preserved.Add("$rel differs from the inventory or is linked")
        continue
    }
    $planned.Add([pscustomobject]@{ Source = $path; Relative = (Join-Path 'yqsclient' $rel) })
}
if ($planned.Count -lt 2) {
    throw 'The inventory did not yield matching YQS Client files.'
}

$archive = $null
if ($IncludeDownloadedArchive) {
    $archivePath = Join-Path $env:USERPROFILE 'Downloads\yqsclient.7z'
    if (Test-Path -LiteralPath $archivePath -PathType Leaf) {
        $archive = Confirm-FileIdentity $archivePath '690f5f4aca20fff9bbee58c897a8d8966af0dc0b7e39188e26360f374e2f4b0b'
        for ($ancestor = $archive.Directory; $null -ne $ancestor; $ancestor = $ancestor.Parent) {
            if ($ancestor.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                throw "Resolve the linked archive directory before continuing. Linked directory found at $($ancestor.FullName)."
            }
        }
        if ([IO.Path]::GetPathRoot($archive.FullName) -ine [IO.Path]::GetPathRoot($root)) {
            throw 'The archive is on a different drive from the client quarantine location.'
        }
    } else {
        Write-Host "No downloaded archive at $archivePath."
    }
}

if ($null -ne $archive) {
    $planned.Add([pscustomobject]@{ Source = $archive.FullName; Relative = $archive.Name })
}

$references = [Collections.Generic.List[string]]::new()
$checksFailed = [Collections.Generic.List[string]]::new()

try {
    foreach ($process in (Get-CimInstance -ClassName Win32_Process)) {
        if (Test-ClientPath $process.ExecutablePath) {
            $references.Add("Running process $($process.Name) with PID $($process.ProcessId)")
        }
    }
    foreach ($service in (Get-CimInstance -ClassName Win32_Service)) {
        if (Test-ClientPath $service.PathName) {
            $references.Add("Registered service $($service.Name)")
        }
    }
} catch {
    $checksFailed.Add("Process or service inventory failed. $($_.Exception.Message)")
}

try {
    foreach ($task in (Get-ScheduledTask)) {
        foreach ($action in $task.Actions) {
            $execute = $action.PSObject.Properties['Execute']
            if ($null -ne $execute -and (Test-ClientPath $execute.Value)) {
                $references.Add("Scheduled task $($task.TaskPath)$($task.TaskName)")
                break
            }
        }
    }
} catch {
    $checksFailed.Add("Scheduled-task inventory failed. $($_.Exception.Message)")
}

$registryBases = @(
    'HKCU:\Software\Microsoft\Windows\CurrentVersion',
    'HKLM:\Software\Microsoft\Windows\CurrentVersion',
    'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion'
)
try {
    foreach ($base in $registryBases) {
        foreach ($subkey in @('Run', 'RunOnce')) {
            $keyPath = Join-Path $base $subkey
            if (-not (Test-Path -LiteralPath $keyPath)) { continue }
            $key = Get-Item -LiteralPath $keyPath
            foreach ($name in $key.GetValueNames()) {
                $value = $key.GetValue($name)
                if ($value -is [string] -and (Test-ClientPath $value)) {
                    $references.Add("Startup value $keyPath\$name")
                }
            }
        }
        $uninstall = Join-Path $base 'Uninstall'
        if (-not (Test-Path -LiteralPath $uninstall)) { continue }
        foreach ($key in (Get-ChildItem -LiteralPath $uninstall)) {
            $display = [string]$key.GetValue('DisplayName')
            $location = [string]$key.GetValue('InstallLocation')
            $command = [string]$key.GetValue('UninstallString')
            if ((Test-ClientPath $location) -or (Test-ClientPath $command) -or
                $display -match 'CoinRiver|YQS[\s_-]*Client|摇钱树.*(?:网吧|网咖|网管|客户端)') {
                $references.Add("Installed-app registration $display under $($key.Name)")
            }
        }
    }
} catch {
    $checksFailed.Add("Startup or installed-app inventory failed. $($_.Exception.Message)")
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$suffix = [guid]::NewGuid().ToString('N').Substring(0, 8)
$destination = [IO.Path]::GetFullPath((Join-Path $folder.Parent.FullName "YQS-Quarantine-$stamp-$suffix"))

Write-Host "Verified client folder  $root"
Write-Host "Quarantine destination  $destination"
Write-Host "Files eligible to move  $($planned.Count)"
Write-Host "Inventory files already absent  $missing"
foreach ($item in $preserved) { Write-Warning "Preserving $item." }
if ($null -ne $archive) { Write-Host "Verified downloaded archive  $($archive.FullName)" }
foreach ($ref in $references) { Write-Warning $ref }
foreach ($failure in $checksFailed) { Write-Warning $failure }
if (-not $Quarantine) {
    Write-Host 'Preview complete. No changes made.'
    return
}
if ($references.Count -or $checksFailed.Count) {
    throw 'Quarantine stopped. Close any listed running processes and resolve registered installation or startup entries before retrying.'
}
if ([IO.Path]::GetDirectoryName($destination) -ine $folder.Parent.FullName -or
    (Test-Path -LiteralPath $destination)) {
    throw 'The quarantine destination failed the path checks.'
}
$destinationPrefix = $destination + [IO.Path]::DirectorySeparatorChar
foreach ($file in $planned) {
    $targetPath = [IO.Path]::GetFullPath((Join-Path $destination $file.Relative))
    if (-not $targetPath.StartsWith($destinationPrefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Unsafe quarantine destination for $($file.Relative)."
    }
    $file | Add-Member -NotePropertyName Target -NotePropertyValue $targetPath
}
if (-not $PSCmdlet.ShouldProcess($root, "Move $($planned.Count) verified files to $destination")) { return }

$null = [IO.Directory]::CreateDirectory($destination)
$moved = [Collections.Generic.List[object]]::new()
try {
    foreach ($file in $planned) {
        $null = [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($file.Target))
        [IO.File]::Move($file.Source, $file.Target)
        $moved.Add($file)
    }
} catch {
    for ($index = $moved.Count - 1; $index -ge 0; $index--) {
        $item = $moved[$index]
        try {
            [IO.File]::Move($item.Target, $item.Source)
        } catch {
            Write-Warning "A file remains at $($item.Target). Restore it to $($item.Source) if needed."
        }
    }
    throw
}
Write-Host "Moved $($moved.Count) YQS files to $destination."
Write-Host 'Restore files by moving the contents of the quarantined yqsclient folder back to the source directory.'
if ($null -ne $archive) { Write-Host "The optional archive came from $($archive.FullName)." }

