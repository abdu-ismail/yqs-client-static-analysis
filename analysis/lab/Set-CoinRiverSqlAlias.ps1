# Point CoinRiver's local computer-name connection at the existing SQLEXPRESS instance.
$ErrorActionPreference = 'Stop'
if ([Environment]::Is64BitProcess) {
    throw 'Run this script in the 32-bit Windows PowerShell under SysWOW64.'
}
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Run Windows PowerShell as administrator on the test VM.'
}

$namespace = 'root\Microsoft\SqlServer\ComputerManagement'
$filter = "InstanceName='SQLEXPRESS' AND ProtocolName='np'"
$wmiArguments = @{ Namespace = $namespace; Filter = $filter }
$protocol = Get-WmiObject @wmiArguments -Class ServerNetworkProtocol
if (-not $protocol) {
    throw 'The SQL Server 2005 WMI provider did not return the SQLEXPRESS Named Pipes protocol.'
}

$pipe = Get-WmiObject @wmiArguments -Class ServerNetworkProtocolProperty |
    Where-Object { $_.PropertyStrVal -like '\\.\pipe\*' } |
    Select-Object -First 1 -ExpandProperty PropertyStrVal
if (-not $pipe) { $pipe = '\\.\pipe\MSSQL$SQLEXPRESS\sql\query' }

if (-not $protocol.Enabled) {
    $result = $protocol.SetEnable()
    if ($result.ReturnValue -ne 0) {
        throw "SQL Server returned $($result.ReturnValue) while enabling Named Pipes."
    }
    Restart-Service -Name 'MSSQL$SQLEXPRESS'
    Write-Output 'Enabled Named Pipes and restarted SQLEXPRESS.'
}

function Test-CoinRiverSqlConnection([string]$ConnectionString) {
    $connection = New-Object -ComObject ADODB.Connection
    $connection.ConnectionTimeout = 5
    try {
        $connection.Open($ConnectionString)
        $rows = $connection.Execute("SELECT CONVERT(nvarchar(128), SERVERPROPERTY('InstanceName')) AS InstanceName, DB_ID(N'wbgl2015') AS DatabaseId")
        $instance = $rows.Fields.Item('InstanceName').Value
        $dbId = $rows.Fields.Item('DatabaseId').Value
        $rows.Close()
        if ($instance -ne 'SQLEXPRESS' -or $dbId -is [DBNull] -or $null -eq $dbId) {
            throw "Connected to instance '$instance', but did not verify wbgl2015 on SQLEXPRESS."
        }
        Write-Output "Connected to $instance. wbgl2015 ID: $dbId."
    } finally {
        if ($connection.State -ne 0) { $connection.Close() }
    }
}

$base = 'Provider=SQLOLEDB.1;Integrated Security=SSPI;Database=master;'
Write-Output "Verifying the local SQL Express pipe $pipe"
Test-CoinRiverSqlConnection ($base + "Server=.\SQLEXPRESS;Network Library=DBNMPNTW;Network Address=$pipe;")

$alias = $env:COMPUTERNAME
$key = 'HKLM\SOFTWARE\Microsoft\MSSQLServer\Client\ConnectTo'
& reg.exe add $key /v $alias /t REG_SZ /d "DBNMPNTW,$pipe" /f /reg:32
if ($LASTEXITCODE -ne 0) { throw 'Could not save the 32-bit SQL alias.' }
Write-Output "Verifying the 32-bit alias $alias"
Test-CoinRiverSqlConnection ($base + "Server=$alias;")
