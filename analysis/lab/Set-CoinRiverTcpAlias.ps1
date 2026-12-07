# Route CoinRiver's computer-name connection to the local SQLEXPRESS instance.
param(
    [switch]$EnableLoopback,
    [ValidateRange(1024, 65535)][int]$Port = 14330
)

$ErrorActionPreference = 'Stop'
if ([Environment]::Is64BitProcess) {
    throw 'Run this script in 32-bit Windows PowerShell under SysWOW64.'
}

function Get-CoinRiverTcpPorts([switch]$LoopbackOnly) {
    $sql = Get-CimInstance Win32_Service -Filter 'Name="MSSQL$SQLEXPRESS"'
    if (-not $sql -or $sql.State -ne 'Running') {
        throw 'SQL Server (SQLEXPRESS) must be running on the test VM.'
    }
    $listeners = @(Get-NetTCPConnection -State Listen -OwningProcess $sql.ProcessId -ErrorAction SilentlyContinue)
    if ($LoopbackOnly) {
        $nonLocalPorts = @($listeners | Where-Object { $_.LocalAddress -notin '127.0.0.1', '::1' }).LocalPort
        $listeners = $listeners | Where-Object { $_.LocalAddress -eq '127.0.0.1' -and $_.LocalPort -notin $nonLocalPorts }
    }
    $listeners |
        Where-Object { $_.LocalAddress -in '127.0.0.1', '0.0.0.0' } |
        Select-Object -ExpandProperty LocalPort -Unique
}

function Set-CoinRiverLoopback([int]$TcpPort) {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Run this script from an administrator PowerShell on the test VM.'
    }
    if (Get-NetTCPConnection -State Listen -LocalPort $TcpPort -ErrorAction SilentlyContinue) {
        throw "TCP port $TcpPort is already listening. Retry with a free port using -Port."
    }

    $wmi = @{
        Namespace = 'root\Microsoft\SqlServer\ComputerManagement'
        Filter = "InstanceName='SQLEXPRESS' AND ProtocolName='Tcp'"
    }
    $tcp = Get-WmiObject @wmi -Class ServerNetworkProtocol
    $properties = @(Get-WmiObject @wmi -Class ServerNetworkProtocolProperty)
    $addresses = @(Get-WmiObject @wmi -Class ServerNetworkProtocolIPAddress)
    $loopback = @($properties | Where-Object { $_.PropertyName -eq 'IpAddress' -and $_.PropertyStrVal -eq '127.0.0.1' })
    if (-not $tcp -or $loopback.Count -ne 1) {
        throw 'The SQL Server configuration provider did not identify one SQLEXPRESS IPv4 loopback address.'
    }

    $loopbackName = $loopback[0].IPAddressName
    $listenAll = $properties | Where-Object PropertyName -eq 'ListenOnAllIPs'
    $loopbackPort = $properties | Where-Object { $_.IPAddressName -eq $loopbackName -and $_.PropertyName -eq 'TcpPort' }
    $dynamicPorts = $properties | Where-Object { $_.IPAddressName -eq $loopbackName -and $_.PropertyName -eq 'TcpDynamicPorts' }
    if (@($listenAll).Count -ne 1 -or @($loopbackPort).Count -ne 1 -or @($dynamicPorts).Count -ne 1 -or
        @($addresses | Where-Object IPAddressName -eq $loopbackName).Count -ne 1) {
        throw 'The provider did not return the required TCP settings for SQLEXPRESS.'
    }

    $changes = @(
        @{ Target = $listenAll; Method = 'SetFlag'; Value = $false; Undo = 'SetFlag'; Previous = [bool]$listenAll.PropertyNumVal }
        @{ Target = $dynamicPorts; Method = 'SetStringValue'; Value = ''; Undo = 'SetStringValue'; Previous = [string]$dynamicPorts.PropertyStrVal }
        @{ Target = $loopbackPort; Method = 'SetStringValue'; Value = [string]$TcpPort; Undo = 'SetStringValue'; Previous = [string]$loopbackPort.PropertyStrVal }
    )
    foreach ($address in $addresses | Where-Object IPAddressName -ne 'IPAll') {
        $enable = $address.IPAddressName -eq $loopbackName
        if ($enable -ne $address.Enabled) {
            $method = if ($enable) { 'SetEnable' } else { 'SetDisable' }
            $undo = if ($enable) { 'SetDisable' } else { 'SetEnable' }
            $changes += @{ Target = $address; Method = $method; Undo = $undo }
        }
    }
    if (-not $tcp.Enabled) {
        $changes += @{ Target = $tcp; Method = 'SetEnable'; Undo = 'SetDisable' }
    }

    $applied = [System.Collections.Generic.List[hashtable]]::new()
    try {
        foreach ($change in $changes) {
            $method = $change.Method
            $result = if ($change.ContainsKey('Value')) { $change.Target.$method($change.Value) } else { $change.Target.$method() }
            if ($result.ReturnValue -ne 0) { throw "SQL Server configuration failed at $method ($($result.ReturnValue))." }
            $applied.Add($change)
        }
        Restart-Service -Name 'MSSQL$SQLEXPRESS'
        for ($attempt = 0; $attempt -lt 12; $attempt++) {
            if ($TcpPort -in @(Get-CoinRiverTcpPorts -LoopbackOnly)) {
                Write-Host "SQLEXPRESS is listening on 127.0.0.1:$TcpPort."
                return
            }
            Start-Sleep -Seconds 1
        }
        throw "SQLEXPRESS did not start a listener on 127.0.0.1:$TcpPort."
    } catch {
        $failure = $_
        $applied.Reverse()
        foreach ($change in $applied) {
            try {
                $method = $change.Undo
                $result = if ($change.ContainsKey('Previous')) { $change.Target.$method($change.Previous) } else { $change.Target.$method() }
                if ($result.ReturnValue -ne 0) { throw "SQL Server returned $($result.ReturnValue)." }
            } catch {
                Write-Warning "A TCP setting could not be restored: $($_.Exception.Message)"
            }
        }
        if ($applied.Count) {
            Restart-Service -Name 'MSSQL$SQLEXPRESS' -ErrorAction Continue
        }
        throw $failure
    }
}

function Test-CoinRiverSqlConnection([string]$ConnectionString) {
    $connection = New-Object -ComObject ADODB.Connection
    $connection.ConnectionTimeout = 4
    try {
        $connection.Open($ConnectionString)
        $row = $connection.Execute("SELECT CONVERT(nvarchar(128), SERVERPROPERTY('InstanceName')) AS InstanceName, DB_ID(N'wbgl2015') AS DatabaseId")
        $instance = $row.Fields.Item('InstanceName').Value
        $dbId = $row.Fields.Item('DatabaseId').Value
        $row.Close()
        if ($instance -ne 'SQLEXPRESS' -or $null -eq $dbId -or $dbId -is [DBNull]) {
            throw "This connection did not see wbgl2015 on SQLEXPRESS (instance '$instance')."
        }
        return $dbId
    } finally {
        if ($connection.State -ne 0) { $connection.Close() }
    }
}

$ports = @(Get-CoinRiverTcpPorts)
if (-not $ports -and $EnableLoopback) {
    Set-CoinRiverLoopback -TcpPort $Port
    $ports = @(Get-CoinRiverTcpPorts)
}
if (-not $ports) {
    throw 'SQLEXPRESS has no IPv4 TCP listener reachable through 127.0.0.1. Rerun with -EnableLoopback to set one up.'
}

$base = 'Provider=SQLOLEDB.1;Integrated Security=SSPI;Database=master;'
$selectedPort = $null
foreach ($port in $ports) {
    try {
        $dbId = Test-CoinRiverSqlConnection ($base + "Server=127.0.0.1,$port;Network Library=DBMSSOCN;")
        $selectedPort = $port
        Write-Output "TCP connection verified on 127.0.0.1:$port. wbgl2015 ID: $dbId."
        break
    } catch {
        Write-Output "Port ${port}: $($_.Exception.Message)"
    }
}
if ($null -eq $selectedPort) { throw 'Could not open wbgl2015 through any of the SQLEXPRESS loopback TCP listeners.' }

$alias = $env:COMPUTERNAME
$key = [Microsoft.Win32.Registry]::LocalMachine.CreateSubKey('SOFTWARE\Microsoft\MSSQLServer\Client\ConnectTo')
try {
    $original = $key.GetValue($alias)
    $key.SetValue($alias, "DBMSSOCN,127.0.0.1,$selectedPort", [Microsoft.Win32.RegistryValueKind]::String)
    try {
        $dbId = Test-CoinRiverSqlConnection ($base + "Server=$alias;Trusted_Connection=true;User ID=sa;Password=;")
    } catch {
        if ($null -eq $original) { $key.DeleteValue($alias, $false) }
        else { $key.SetValue($alias, $original) }
        throw
    }
    Write-Output "CoinRiver startup connection verified through $alias. wbgl2015 ID: $dbId."
} finally {
    $key.Close()
}
