# Windows PowerShell 5.1. Run first while Azure SQL is paused.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Data
$cs = 'Server=tcp:sql-zbhgr-lab-frc-001.database.windows.net,1433;Database=sqldb-ecommerce-dev-001;Encrypt=True;TrustServerCertificate=False;Pooling=False;Connect Timeout=30;ConnectRetryCount=0'
$login = Read-Host 'SQL login'
$pw = Read-Host 'SQL password' -AsSecureString
$pw.MakeReadOnly()
$cred = [System.Data.SqlClient.SqlCredential]::new($login,$pw)
try {
  foreach ($phase in 'First','Warm1','Warm2','Warm3') {
    $StartTimeUTC = [DateTime]::UtcNow
    $timer = [Diagnostics.Stopwatch]::StartNew()
    for ($i=1; $i -le 12; $i++) {
      $cn = [System.Data.SqlClient.SqlConnection]::new($cs,$cred)
      $retry = $false
      try {
        $cn.Open()
        $opened = $timer.ElapsedMilliseconds
        $cmd = $cn.CreateCommand()
        $cmd.CommandText = 'SELECT 1'
        if ($cmd.ExecuteScalar() -ne 1) { throw 'Unexpected result' }
        $timer.Stop()
        $EndTimeUTC = [DateTime]::UtcNow
        [PSCustomObject]@{
          Phase        = $phase
          StartTimeUTC = $StartTimeUTC.ToString("o")
          EndTimeUTC   = $EndTimeUTC.ToString("o")
          Attempts     = $i
          OpenMs       = $opened
          ResultMs     = $timer.ElapsedMilliseconds
          QueryMs      = $timer.ElapsedMilliseconds - $opened
        }
        break
      } catch {
        $err = $_.Exception.GetBaseException()
        if ($phase -ne 'First' -or $err.Number -notin @(40613,-2,40197) -or $i -eq 12 -or $timer.Elapsed.TotalSeconds -ge 150) { throw }
        Write-Warning "Transient SQL error $($err.Number). Retrying in 5 seconds."
        $retry = $true
      } finally { $cn.Dispose() }
      if ($retry) { Start-Sleep -Seconds 5 }
    }
  }
} finally { $pw.Dispose() }
