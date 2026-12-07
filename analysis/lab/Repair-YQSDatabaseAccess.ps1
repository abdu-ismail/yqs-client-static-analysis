# Restore read access for a Windows login on the local CoinRiver test VM.
param([Parameter(Mandatory = $true)][ValidateLength(1, 128)][string]$ViewerLogin)

$ErrorActionPreference = 'Stop'
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Open Windows PowerShell as administrator on the test VM.'
}

$serviceName = 'MSSQL$SQLEXPRESS'
$loginIdentifier = '[' + $ViewerLogin.Replace(']', ']]') + ']'
$databaseLoginIdentifier = $loginIdentifier.Replace("'", "''")
$connection = New-Object System.Data.SqlClient.SqlConnection
$connection.ConnectionString = 'Server=.\SQLEXPRESS;Database=master;Integrated Security=True;Connect Timeout=10;Pooling=False'

# Pass /m for this service start only. Restore the normal service startup even if SQL fails.
Stop-Service -Name $serviceName
try {
    & net.exe start $serviceName /m
    if ($LASTEXITCODE -ne 0) {
        throw "SQL Server could not start in single-user mode (net.exe exit $LASTEXITCODE)."
    }

    try {
        $connection.Open()
        $command = $connection.CreateCommand()
        $command.CommandText = "SELECT IS_SRVROLEMEMBER(N'sysadmin')"
        if ($command.ExecuteScalar() -ne 1) {
            throw 'The recovery connection did not receive SQL administrator permissions.'
        }

        $transaction = $connection.BeginTransaction()
        $command.Transaction = $transaction
        [void]$command.Parameters.Add('@ViewerLogin', [System.Data.SqlDbType]::NVarChar, 128)
        $command.Parameters['@ViewerLogin'].Value = $ViewerLogin
        $command.CommandText = @"
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = @ViewerLogin)
    CREATE LOGIN $loginIdentifier FROM WINDOWS;
"@
        [void]$command.ExecuteNonQuery()

        # Qualify the target database so a failure to open it cannot send the grant to master.
        $command.CommandText = @"
DECLARE @ViewerSid varbinary(85);
SELECT @ViewerSid = sid FROM sys.server_principals WHERE name = @ViewerLogin;

EXEC [wbgl2015].sys.sp_executesql N'
    IF EXISTS (SELECT 1 FROM sys.database_principals
               WHERE name = @ViewerLogin AND sid <> @ViewerSid)
    BEGIN
        RAISERROR(''An existing database user has this name and a different SID.'', 16, 1);
        RETURN;
    END;

    IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = @ViewerLogin)
        CREATE USER $databaseLoginIdentifier FOR LOGIN $databaseLoginIdentifier;

    IF ISNULL(IS_ROLEMEMBER(N''db_datareader'', @ViewerLogin), 0) = 0
        EXEC sp_addrolemember N''db_datareader'', @ViewerLogin;',
    N'@ViewerLogin nvarchar(128), @ViewerSid varbinary(85)', @ViewerLogin, @ViewerSid;
"@
        [void]$command.ExecuteNonQuery()
        $transaction.Commit()
        Write-Output "Granted $ViewerLogin read access to wbgl2015."
    } finally {
        $connection.Dispose()
    }
} finally {
    Stop-Service -Name $serviceName
    Start-Service -Name $serviceName
    Write-Output 'SQLEXPRESS restarted in normal mode.'
}
