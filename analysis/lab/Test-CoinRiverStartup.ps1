# Read-only checks for the Windows 11 lab VM and its local SQL Express instance.
param([string]$InstallFolder = 'C:\Program Files\coinserver')

$ErrorActionPreference = 'Stop'
if ([Environment]::Is64BitProcess) {
    throw 'Run this script in the 32-bit Windows PowerShell under SysWOW64.'
}

$program = Get-Item -LiteralPath (Join-Path $InstallFolder 'coinserver.exe')
Write-Output "Console: $($program.FullName) ($($program.Length) bytes)"

$relativeConfig = 'database\myseting.ini'
$virtualFolder = Join-Path (Join-Path $env:LOCALAPPDATA 'VirtualStore') $program.Directory.FullName.Substring(3)
$configs = (Join-Path $program.Directory.FullName $relativeConfig), (Join-Path $virtualFolder $relativeConfig)
foreach ($config in $configs) {
    Write-Output "`nConfig: $config"
    if (Test-Path -LiteralPath $config -PathType Leaf) {
        Select-String -LiteralPath $config -Pattern '^\s*(?:dbname|sqlconnect|sql|lservername)\s*=' |
            Select-Object -ExpandProperty Line
    } else {
        Write-Output '(missing)'
    }
}

$connection = New-Object -ComObject ADODB.Connection
$connection.ConnectionTimeout = 5
try {
    $connection.Open('Provider=SQLOLEDB.1;Server=.\SQLEXPRESS;Integrated Security=SSPI;Database=wbgl2015')
    $record = $connection.Execute(@'
SELECT DB_NAME() AS OpenedDatabase,
       ORIGINAL_LOGIN() AS WindowsLogin,
       IS_ROLEMEMBER(N'db_datareader') AS IsReader,
       IS_ROLEMEMBER(N'db_datawriter') AS IsWriter;
'@)
    [pscustomobject]@{
        Provider = $connection.Provider
        Database = $record.Fields.Item('OpenedDatabase').Value
        Login = $record.Fields.Item('WindowsLogin').Value
        IsReader = $record.Fields.Item('IsReader').Value
        IsWriter = $record.Fields.Item('IsWriter').Value
    } | Format-List
    $record.Close()
} catch {
    Write-Output "`n32-bit SQL connection check failed: $($_.Exception.Message)"
    foreach ($detail in $connection.Errors) {
        Write-Output "SQL error $($detail.NativeError) ($($detail.SQLState)): $($detail.Description)"
    }
} finally {
    if ($connection.State -ne 0) { $connection.Close() }
}
