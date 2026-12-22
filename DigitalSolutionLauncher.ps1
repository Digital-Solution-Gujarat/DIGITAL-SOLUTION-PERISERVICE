$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Version = '1.0.60'
$Repo = 'pradipsinhbcdevgana-dev/DIGITAL-SOLUTION-PERISERVICE'
$Tag = 'v1.0.60'
$MsiName = 'PeriServiceSetup_v1.0.60.msi'
$ExeName = 'setup.exe'
$MsiUrl = "https://github.com/$Repo/releases/download/$Tag/$MsiName"
$ExeUrl = "https://github.com/$Repo/releases/download/$Tag/$ExeName"
$ServiceName = 'PinpadService'
$Work = Join-Path $env:ProgramData 'DigitalSolution\PeriService_v1.0.60'
$Log = Join-Path $Work ("Install-" + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.log')
$MsiPath = Join-Path $Work $MsiName
$ExePath = Join-Path $Work $ExeName

New-Item -ItemType Directory -Force -Path $Work | Out-Null
Start-Transcript -Path $Log -Append | Out-Null

function Show-BrandHeader {
    Clear-Host
    Write-Host ''
    Write-Host '  ========================================================================' -ForegroundColor DarkCyan
    Write-Host '       DIGITAL SOLUTION  |  GUJARAT' -ForegroundColor Cyan
    Write-Host '       PERISERVICE MASTER AUTO INSTALLER' -ForegroundColor White
    Write-Host '       APPLICATION VERSION : v1.0.60' -ForegroundColor Yellow
    Write-Host '  ------------------------------------------------------------------------' -ForegroundColor DarkCyan
    Write-Host '       SECURE DOWNLOAD  |  FILE VERIFICATION  |  SERVICE CHECK' -ForegroundColor Gray
    Write-Host '  ========================================================================' -ForegroundColor DarkCyan
    Write-Host ''
}
function Show-DownloadBar([double]$Percent,[string]$Label,[string]$Details) {
    $width = 28
    $filled = [Math]::Min($width,[Math]::Max(0,[int][Math]::Floor(($Percent / 100) * $width)))
    $bar = ('█' * $filled) + ('░' * ($width - $filled))
    $line = ('  {0,-15} [{1}] {2,5:N1}%  {3}' -f $Label,$bar,$Percent,$Details)
    try {
        [Console]::SetCursorPosition(0,$script:DownloadRow)
        $available = [Math]::Max(20,[Console]::WindowWidth - 1)
        if ($line.Length -gt $available) { $line = $line.Substring(0,$available) }
        [Console]::Write($line.PadRight($available))
    } catch {
        Write-Host $line
    }
}
function Get-SpeedLabel([double]$bytesPerSecond) {
    if ($bytesPerSecond -lt 256KB) { return 'SLOW' }
    if ($bytesPerSecond -lt 2MB) { return 'NORMAL' }
    return 'FAST'
}
function Format-Size([double]$bytes) {
    if ($bytes -ge 1GB) { return ('{0:N2} GB' -f ($bytes / 1GB)) }
    if ($bytes -ge 1MB) { return ('{0:N1} MB' -f ($bytes / 1MB)) }
    return ('{0:N0} KB' -f ($bytes / 1KB))
}
function Download-WithMonitor([string]$Url,[string]$Path,[string]$Label) {
    $partial = "$Path.partial"
    Remove-Item -LiteralPath $partial -Force -ErrorAction SilentlyContinue
    Write-Host ''
    Write-Host '  ------------------------------------------------------------------------' -ForegroundColor DarkCyan
    Write-Host ("  DOWNLOAD IN PROGRESS  >>  {0}" -f $Label) -ForegroundColor Yellow
    Write-Host '  ------------------------------------------------------------------------' -ForegroundColor DarkCyan
    Write-Host ''
    $script:DownloadRow = [Console]::CursorTop
    $request = [System.Net.HttpWebRequest]::Create($Url)
    $request.Method = 'GET'
    $request.UserAgent = 'DigitalSolution-PeriService-Installer/1.0.60'
    $request.Timeout = 60000
    $request.ReadWriteTimeout = 60000
    $response = $request.GetResponse()
    $inputStream = $response.GetResponseStream()
    $outputStream = [System.IO.File]::Create($partial)
    try {
        [long]$total = $response.ContentLength
        [long]$done = 0
        $buffer = New-Object byte[] (256KB)
        $watch = [Diagnostics.Stopwatch]::StartNew()
        $lastShown = -1
        while (($read = $inputStream.Read($buffer,0,$buffer.Length)) -gt 0) {
            $outputStream.Write($buffer,0,$read)
            $done += $read
            $elapsed = [Math]::Max($watch.Elapsed.TotalSeconds,0.1)
            $speed = $done / $elapsed
            $pct = if ($total -gt 0) { [Math]::Min(100,($done / $total) * 100) } else { 0 }
            $eta = if ($total -gt 0 -and $speed -gt 0) {
                [TimeSpan]::FromSeconds([Math]::Max(0,[int](($total-$done)/$speed))).ToString('hh\:mm\:ss')
            } else { 'Calculating' }
            $speedText = if ($speed -ge 1MB) { '{0:N2} MB/s' -f ($speed/1MB) } else { '{0:N0} KB/s' -f ($speed/1KB) }
            $totalText = if ($total -gt 0) { Format-Size $total } else { 'Unknown' }
            $status = ('{0:N1}% | {1} / {2} | {3} | {4} | ETA {5}' -f $pct,(Format-Size $done),$totalText,$speedText,(Get-SpeedLabel $speed),$eta)
            $whole = [int][Math]::Floor($pct)
            if ($whole -ne $lastShown) {
                Show-DownloadBar $pct $Label ("{0} / {1}  |  {2}  |  ETA {3}" -f (Format-Size $done),$totalText,$speedText,$eta)
                $lastShown = $whole
            }
        }
        $outputStream.Flush()
        $watch.Stop()
    }
    finally {
        $outputStream.Dispose()
        $inputStream.Dispose()
        $response.Close()
    }
    Write-Host ''
    if ($total -gt 0 -and $done -ne $total) {
        Remove-Item -LiteralPath $partial -Force -ErrorAction SilentlyContinue
        throw "Incomplete download for $Label. Received $done of $total bytes."
    }
    Move-Item -LiteralPath $partial -Destination $Path -Force
    Write-Host ''
    Write-Host ("  [DOWNLOAD COMPLETE] {0}  |  {1}" -f $Label,(Format-Size $done)) -ForegroundColor Green
    $hash = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
    Write-Host "SHA256 fingerprint: $hash" -ForegroundColor Gray
    return $hash
}

try {
    Show-BrandHeader
    Write-Host '  [STEP 1/5] DOWNLOAD RELEASE FILES' -ForegroundColor Yellow
    [void](Download-WithMonitor $MsiUrl $MsiPath 'PeriService MSI')
    [void](Download-WithMonitor $ExeUrl $ExePath 'setup.exe')

    if ((Get-Item -LiteralPath $MsiPath).Length -lt 1MB) { throw 'MSI file is unexpectedly small. Check GitHub release asset.' }
    if ((Get-Item -LiteralPath $ExePath).Length -lt 10KB) { throw 'setup.exe is unexpectedly small. Check GitHub release asset.' }

    Write-Host "`n  [STEP 2/5] STOP EXISTING SERVICE" -ForegroundColor Yellow
    $svc = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
    if ($svc) {
        if ($svc.Status -ne 'Stopped') {
            Stop-Service -Name $ServiceName -Force -ErrorAction Stop
            (Get-Service -Name $ServiceName).WaitForStatus('Stopped',[TimeSpan]::FromSeconds(30))
        }
        Write-Host 'Existing service stopped.'
    } else {
        Write-Host 'Existing service not found; continuing.'
    }

    Write-Host "`n  [STEP 3/5] REMOVE PREVIOUS PERISERVICE MSI" -ForegroundColor Yellow
    $uninstallRoots = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    $products = Get-ItemProperty -Path $uninstallRoots -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -match 'PeriService|PeriServices' -and $_.PSChildName -match '^\{[0-9A-Fa-f-]+\}$' }
    foreach ($product in $products) {
        Write-Host "Uninstalling: $($product.DisplayName)"
        $un = Start-Process -FilePath 'msiexec.exe' -ArgumentList "/x $($product.PSChildName) /qn /norestart" -Wait -PassThru
        if ($un.ExitCode -notin @(0,1605,1614,3010)) { throw "Old PeriService uninstall failed. MSI exit code: $($un.ExitCode)" }
    }
    if (-not $products) { Write-Host 'No registered PeriService MSI found.' }
    # Do not delete C:\TCSKioskPinpad or other application data.

    Write-Host "`n  [STEP 4/5] INSTALL PERISERVICE APPLICATION v1.0.60" -ForegroundColor Yellow
    Write-Host 'Both release files were downloaded. MSI is the controlled installation path.'
    $install = Start-Process -FilePath 'msiexec.exe' -ArgumentList "/i `"$MsiPath`" /qn /norestart /L*v `"$Work\PeriService-MSI.log`"" -Wait -PassThru
    if ($install.ExitCode -notin @(0,3010,1641)) { throw "MSI installation failed. Exit code: $($install.ExitCode)" }
    if ($install.ExitCode -in @(3010,1641)) { Write-Host 'Windows Installer reports restart required.' -ForegroundColor Yellow }

    Write-Host "`n  [STEP 5/5] CONFIGURE AND VERIFY WINDOWS SERVICE" -ForegroundColor Yellow
    $svc = Get-Service -Name $ServiceName -ErrorAction Stop
    Set-Service -Name $ServiceName -StartupType Automatic
    Start-Service -Name $ServiceName
    $svc = Get-Service -Name $ServiceName
    $svc.WaitForStatus('Running',[TimeSpan]::FromSeconds(45))
    $svc = Get-CimInstance Win32_Service -Filter "Name='$ServiceName'"
    if ($svc.State -ne 'Running' -or $svc.StartMode -ne 'Auto') {
        throw "Service verification failed. State=$($svc.State), StartMode=$($svc.StartMode)"
    }

    # Premium branded completion screen (application and installer remain v1.0.60).
    Clear-Host
    Write-Host ''
    Write-Host '  ========================================================================' -ForegroundColor Green
    Write-Host ''
    Write-Host '                         DIGITAL SOLUTION' -ForegroundColor Cyan
    Write-Host '                              GUJARAT' -ForegroundColor Cyan
    Write-Host ''
    Write-Host '                    PERISERVICE INSTALLATION' -ForegroundColor White
    Write-Host ''
    Write-Host '                 [✓]  INSTALLATION SUCCESSFUL' -ForegroundColor Green
    Write-Host '                 [✓]  FILES DOWNLOADED & VERIFIED' -ForegroundColor Green
    Write-Host '                 [✓]  WINDOWS SERVICE RUNNING' -ForegroundColor Green
    Write-Host ''
    Write-Host '  ------------------------------------------------------------------------' -ForegroundColor DarkGreen
    Write-Host '                     APPLICATION VERSION : v1.0.60' -ForegroundColor Yellow
    Write-Host ("                     SERVICE            : {0} - {1}" -f $svc.Name,$svc.State) -ForegroundColor Green
    Write-Host ("                     STARTUP            : {0}" -f $svc.StartMode) -ForegroundColor Green
    Write-Host '  ------------------------------------------------------------------------' -ForegroundColor DarkGreen
    Write-Host ''
    Write-Host '                    POWERED BY DIGITAL SOLUTION' -ForegroundColor Cyan
    Write-Host '                              GUJARAT' -ForegroundColor Gray
    Write-Host ''
    Write-Host '  ========================================================================' -ForegroundColor Green
    Write-Host ''
    Write-Host ("  Installation log: {0}" -f $Log) -ForegroundColor Gray
    Write-Host ''
    Write-Host '  This window will close automatically in 10 seconds...' -ForegroundColor Yellow
    for ($seconds = 10; $seconds -ge 1; $seconds--) {
        Write-Host ("  Closing in {0} second(s)..." -f $seconds) -ForegroundColor Gray
        Start-Sleep -Seconds 1
    }
    exit 0
}
catch {
    Write-Host "`nINSTALLATION FAILED: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Log: $Log" -ForegroundColor Yellow
    exit 1
}
finally {
    try { Stop-Transcript | Out-Null } catch {}
}
