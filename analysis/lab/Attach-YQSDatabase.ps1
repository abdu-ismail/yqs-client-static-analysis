# Use this in the test VM. Supply the database folder from the original server download.
param([Parameter(Mandatory = $true)][string]$SourceFolder)

$ErrorActionPreference = 'Stop'
$mdf = Get-Item -LiteralPath (Join-Path $SourceFolder 'wbgl2015_Data.MDF')
$ldf = Get-Item -LiteralPath (Join-Path $SourceFolder 'wbgl2015_Log.LDF')
if ($mdf.PSIsContainer -or $ldf.PSIsContainer) {
    throw 'Both input paths must be database files.'
}

$connection = New-Object System.Data.SqlClient.SqlConnection
$connection.ConnectionString = 'Server=.\SQLEXPRESS;Database=master;Integrated Security=True;Connect Timeout=5'
try {
    $connection.Open()
    $query = $connection.CreateCommand()
    $query.CommandText = "SELECT DB_ID(N'wbgl2015')"
    if ($query.ExecuteScalar() -ne [DBNull]::Value) {
        throw 'wbgl2015 is already attached on SQLEXPRESS.'
    }

    $query.CommandText = 'SELECT physical_name FROM sys.master_files WHERE database_id = 1 AND file_id = 1'
    $masterPath = [string]$query.ExecuteScalar()
    if (-not $masterPath) {
        throw 'The SQL login could not resolve the SQL Server data directory.'
    }
    $copyName = 'CoinRiverLab-' + [guid]::NewGuid().ToString('N')
    $destination = Join-Path (Split-Path -Parent $masterPath) $copyName
    $folder = New-Item -ItemType Directory -Path $destination
    Copy-Item -LiteralPath $mdf.FullName, $ldf.FullName -Destination $folder.FullName

    $dataPath = (Join-Path $folder.FullName $mdf.Name).Replace("'", "''")
    $logPath = (Join-Path $folder.FullName $ldf.Name).Replace("'", "''")
    $query.CommandText = @"
CREATE DATABASE [wbgl2015] ON
    (FILENAME = N'$dataPath'),
    (FILENAME = N'$logPath')
FOR ATTACH;
"@
    [void]$query.ExecuteNonQuery()
    $query.CommandText = "SELECT CONVERT(nvarchar(20), SERVERPROPERTY('ProductVersion')) AS SqlVersion, DB_ID(N'wbgl2015') AS CoinRiverDbId"
    $table = New-Object System.Data.DataTable
    $table.Load($query.ExecuteReader())
    $table | Format-Table -AutoSize
} finally {
    $connection.Dispose()
}
