#Requires -Version 5.1
<#
.SYNOPSIS
Records a point-in-time state snapshot inside the disposable YQS test guest.
.DESCRIPTION
The script writes one JSON report per run. The client is started and operated
separately. Exported records use process, connection, registry-name and file
metadata. Run from a 64-bit PowerShell session inside the guest.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9_-]{0,39}$')]
    [string] $Phase,
    [string] $ClientFolder = 'C:\YQSLab\client',
    [string] $OutputDirectory = 'C:\YQSLab\evidence'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$profilePath = $env:USERPROFILE
$warnings = [Collections.Generic.List[string]]::new()
$started = [DateTime]::UtcNow

function Format-LabPath([string] $Path) {
    if ([string]::IsNullOrEmpty($Path) -or [string]::IsNullOrEmpty($profilePath)) {
        return $Path
    }
    if ($Path.Equals($profilePath, [StringComparison]::OrdinalIgnoreCase)) {
        return '%USERPROFILE%'
    }
    if ($Path.StartsWith($profilePath + '\', [StringComparison]::OrdinalIgnoreCase)) {
        return '%USERPROFILE%' + $Path.Substring($profilePath.Length)
    }
    return $Path
}

function Read-LabSection([string] $Name, [scriptblock] $Read) {
    try {
        & $Read
    } catch {
        $warnings.Add("$Name unavailable. $($_.Exception.GetType().Name)")
    }
}

function Read-FileMetadata([IO.FileInfo] $File) {
    [pscustomobject]@{
        Path = Format-LabPath $File.FullName
        Length = $File.Length
        ModifiedUtc = $File.LastWriteTimeUtc.ToString('o')
    }
}

function Read-FileTree([string] $Root) {
    if (-not (Test-Path -LiteralPath $Root -PathType Container)) { return }
    $pending = [Collections.Generic.Stack[IO.DirectoryInfo]]::new()
    $pending.Push((Get-Item -LiteralPath $Root -Force))
    while ($pending.Count) {
        $directory = $pending.Pop()
        if ($directory.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
        $children = @(Read-LabSection 'File metadata' {
            Get-ChildItem -LiteralPath $directory.FullName -Force
        })
        foreach ($child in $children) {
            if ($child.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
            if ($child -is [IO.DirectoryInfo]) {
                $pending.Push($child)
            } elseif ($child -is [IO.FileInfo]) {
                Read-FileMetadata $child
            }
        }
    }
}

$registryVersion = 'Software\Microsoft\Windows\CurrentVersion'
$registryPaths = @(
    "HKCU:\$registryVersion\Run"
    "HKCU:\$registryVersion\RunOnce"
    "HKLM:\$registryVersion\Run"
    "HKLM:\$registryVersion\RunOnce"
    'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run'
    'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\RunOnce'
    'HKLM:\Software\Microsoft\Windows NT\CurrentVersion\Winlogon'
    'HKLM:\Software\Lychee\barclient'
    'HKLM:\Software\WOW6432Node\Lychee\barclient'
    'HKCU:\Software\Lychee\barclient'
)

$snapshot = [ordered]@{
    FormatVersion = 1
    Phase = $Phase
    StartedUtc = $started.ToString('o')
    Captured64Bit = [Environment]::Is64BitProcess
    WindowsBuild = [Environment]::OSVersion.VersionString
    ClientFolder = Format-LabPath $ClientFolder
    Processes = @(Read-LabSection 'Processes' {
        Get-CimInstance Win32_Process | ForEach-Object {
            [pscustomobject]@{
                Name = $_.Name
                ProcessId = $_.ProcessId
                ParentProcessId = $_.ParentProcessId
                Executable = Format-LabPath $_.ExecutablePath
            }
        } | Sort-Object ProcessId
    })
    TcpConnections = @(Read-LabSection 'TCP' {
        Get-NetTCPConnection |
            Select-Object OwningProcess, State, LocalAddress, LocalPort, RemoteAddress, RemotePort |
            Sort-Object OwningProcess, LocalAddress, LocalPort, RemoteAddress, RemotePort
    })
    UdpEndpoints = @(Read-LabSection 'UDP' {
        Get-NetUDPEndpoint | Select-Object OwningProcess, LocalAddress, LocalPort |
            Sort-Object OwningProcess, LocalAddress, LocalPort
    })
    DefaultRoutes = @(Read-LabSection 'Default routes' {
        Get-NetRoute | Where-Object DestinationPrefix -in @('0.0.0.0/0', '::/0') |
            Select-Object AddressFamily, InterfaceIndex, NextHop
    })
    Services = @(Read-LabSection 'Services' {
        Get-CimInstance Win32_Service | Select-Object Name, DisplayName, StartMode, State | Sort-Object Name
    })
    Tasks = @(Read-LabSection 'Scheduled tasks' {
        Get-ScheduledTask | Select-Object TaskPath, TaskName, State | Sort-Object TaskPath, TaskName
    })
    Registry = @(foreach ($path in $registryPaths) {
        Read-LabSection 'Registry metadata' {
            if (Test-Path -LiteralPath $path) {
                $key = Get-Item -LiteralPath $path
                try {
                    [pscustomobject]@{
                        Key = $path
                        Present = $true
                        ValueNames = @($key.GetValueNames() | Sort-Object)
                    }
                } finally {
                    $key.Close()
                }
            } else {
                [pscustomobject]@{ Key = $path; Present = $false; ValueNames = @() }
            }
        }
    })
    Files = @(Read-LabSection 'Client and data files' {
        $roots = @($ClientFolder)
        foreach ($parent in @($env:LOCALAPPDATA, $env:APPDATA, $env:ProgramData)) {
            if ([string]::IsNullOrWhiteSpace($parent)) { continue }
            if (-not (Test-Path -LiteralPath $parent -PathType Container)) { continue }
            $roots += @(Read-LabSection 'App data directories' {
                Get-ChildItem -LiteralPath $parent -Directory -Force |
                    Where-Object Name -match 'yqs|lychee|barclient|coinriver|\u6447\u94b1\u6811' |
                    Select-Object -ExpandProperty FullName
            })
        }
        foreach ($root in ($roots | Sort-Object -Unique)) {
            if ([string]::IsNullOrWhiteSpace($root)) { continue }
            Read-FileTree $root
        }
        $iniPath = Join-Path $env:windir 'barclient.ini'
        if (Test-Path -LiteralPath $iniPath -PathType Leaf) {
            $ini = Get-Item -LiteralPath $iniPath -Force
            if (-not ($ini.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
                Read-FileMetadata $ini
            }
        }
    } | Sort-Object Path -Unique)
    FinishedUtc = [DateTime]::UtcNow.ToString('o')
    Warnings = $warnings.ToArray()
}

$name = 'yqs-{0}-{1}-{2}.json' -f $Phase, $started.ToString('yyyyMMddTHHmmssZ'),
    [Guid]::NewGuid().ToString('N').Substring(0, 8)
$destination = [IO.Path]::Combine($OutputDirectory, $name)
$null = [IO.Directory]::CreateDirectory($OutputDirectory)
$json = $snapshot | ConvertTo-Json -Depth 6
[IO.File]::WriteAllText($destination, $json + [Environment]::NewLine, [Text.UTF8Encoding]::new($false))
Write-Output $destination
