# Recover administrator access on the local Windows-only SQLEXPRESS lab instance.
$ErrorActionPreference = 'Stop'
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Open Windows PowerShell as administrator on the lab VM.'
}

function Invoke-LocalSqlQuery([string]$Query) {
    $connection = New-Object System.Data.SqlClient.SqlConnection
    $connection.ConnectionString = 'Server=.\SQLEXPRESS;Database=master;Integrated Security=True;Connect Timeout=10;Pooling=False'
    try {
        $connection.Open()
        $command = $connection.CreateCommand()
        $command.CommandText = $Query
        $command.ExecuteScalar()
    } finally {
        $connection.Dispose()
    }
}

$windowsOnlyQuery = "SELECT CONVERT(int, SERVERPROPERTY('IsIntegratedSecurityOnly'))"
if ((Invoke-LocalSqlQuery $windowsOnlyQuery) -ne 1) {
    throw 'This procedure expects the local SQLEXPRESS instance to be in Windows Authentication mode.'
}

$service = 'MSSQL$SQLEXPRESS'
Stop-Service -Name $service
try {
    & net.exe start $service /m
    if ($LASTEXITCODE -ne 0) { throw "The recovery startup failed (net.exe exit $LASTEXITCODE)." }
    Invoke-LocalSqlQuery @'
SET NOCOUNT ON;
IF ISNULL(IS_SRVROLEMEMBER(N'sysadmin'), 0) <> 1
   OR CONVERT(int, SERVERPROPERTY('IsIntegratedSecurityOnly')) <> 1
BEGIN
    RAISERROR('Expected a Windows-only administrator connection in recovery mode.', 16, 1);
    RETURN;
END;

DECLARE @BuiltinLogin sysname, @WindowsLogin sysname, @Statement nvarchar(4000);
SELECT @BuiltinLogin = name FROM sys.sql_logins WHERE sid = 0x01;
IF @BuiltinLogin IS NULL
BEGIN
    RAISERROR('Could not identify the built-in SQL login.', 16, 1);
    RETURN;
END;

SET @Statement = N'ALTER LOGIN ' + QUOTENAME(@BuiltinLogin) + N' DISABLE';
EXEC (@Statement);
IF NOT EXISTS (SELECT 1 FROM sys.sql_logins WHERE sid = 0x01 AND is_disabled = 1)
BEGIN
    RAISERROR('The built-in SQL login was not disabled.', 16, 1);
    RETURN;
END;

SET @WindowsLogin = ORIGINAL_LOGIN();
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = @WindowsLogin)
BEGIN
    SET @Statement = N'CREATE LOGIN ' + QUOTENAME(@WindowsLogin) + N' FROM WINDOWS';
    EXEC (@Statement);
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.server_role_members AS membership
    JOIN sys.server_principals AS role_principal ON role_principal.principal_id = membership.role_principal_id
    JOIN sys.server_principals AS member_principal ON member_principal.principal_id = membership.member_principal_id
    WHERE role_principal.name = N'sysadmin' AND member_principal.name = @WindowsLogin
)
    EXEC sp_addsrvrolemember @loginame = @WindowsLogin, @rolename = N'sysadmin';
'@ | Out-Null
} finally {
    Stop-Service -Name $service
    Start-Service -Name $service
}

$verified = Invoke-LocalSqlQuery @'
SELECT CASE WHEN IS_SRVROLEMEMBER(N'sysadmin') = 1
    AND CONVERT(int, SERVERPROPERTY('IsIntegratedSecurityOnly')) = 1
    AND EXISTS (SELECT 1 FROM sys.sql_logins WHERE sid = 0x01 AND is_disabled = 1)
    THEN 1 ELSE 0 END;
'@
if ($verified -ne 1) { throw 'The post-restart verification failed.' }
Write-Output "Verified $($identity.Name) as a SQL administrator. Windows Authentication remains active and sa is disabled."
