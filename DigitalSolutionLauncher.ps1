param([string]$Uri = "")
$ErrorActionPreference = "Stop"
$LogDir = Join-Path $env:ProgramData "DigitalSolution\Logs"
$CacheDir = Join-Path $env:ProgramData "DigitalSolution\Packages"
$Log = Join-Path $LogDir ("PeriService-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".log")
New-Item -ItemType Directory -Force -Path $LogDir,$CacheDir | Out-Null
function Write-Log($m) { $line = "$(Get-Date -Format s) $m"; Add-Content -LiteralPath $Log -Value $line; Write-Host $m }
$MsiUrl = "https://github.com/pradipsinhbcdevgana-dev/DIGITAL-SOLUTION-PERISERVICE/releases/download/v1.0.60/PeriServiceSetup_v1.0.60.msi"
$ExpectedHash = "e7291a47858e4bf1996e4eef9cf86f4a1c58d711fc9eca7043ac7779d5e5998c"
$MsiPath = Join-Path $CacheDir "PeriServiceSetup_v1.0.60.msi"

try {
    Write-Log "Digital Solution PeriService installer started."
    $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Log "Requesting Windows Administrator approval (UAC)."
        $arg = '-NoProfile -ExecutionPolicy Bypass -File "' + $PSCommandPath + '"'
        Start-Process -FilePath "powershell.exe" -Verb RunAs -ArgumentList $arg -Wait
        exit
    }
    if (-not (Test-Path $MsiPath) -or ((Get-FileHash -LiteralPath $MsiPath -Algorithm SHA256).Hash.ToLower() -ne $ExpectedHash)) {
        Write-Log "Downloading verified PeriService MSI from official GitHub Release."
        if (Test-Path $MsiPath) { Remove-Item -LiteralPath $MsiPath -Force }
        Invoke-WebRequest -Uri $MsiUrl -OutFile $MsiPath -UseBasicParsing
    }
    $actual = (Get-FileHash -LiteralPath $MsiPath -Algorithm SHA256).Hash.ToLower()
    if ($actual -ne $ExpectedHash) { throw "SHA256 verification failed. Downloaded file does not match the approved package." }
    Write-Log "SHA256 verified: $actual"
    Write-Log "Starting Windows Installer in quiet mode."
    $proc = Start-Process -FilePath "msiexec.exe" -ArgumentList @("/i", "`"$MsiPath`"", "/qn", "/norestart", "/L*v", "`"$LogDir\PeriService-MSI.log`"") -Wait -PassThru
    Write-Log "MSI exit code: $($proc.ExitCode)"
    if ($proc.ExitCode -notin @(0,3010,1641)) { throw "MSI installation failed with exit code $($proc.ExitCode)." }
    if ($proc.ExitCode -eq 3010 -or $proc.ExitCode -eq 1641) {
        Write-Log "Installation completed; Windows restart is required."
        Write-Host "Installation completed. Please restart Windows when convenient." -ForegroundColor Yellow
    } else {
        Write-Log "Installation completed successfully."
        Write-Host "PeriService installation completed successfully." -ForegroundColor Green
    }
    Write-Host "Log: $Log"
    Start-Sleep -Seconds 8
} catch {
    Write-Log ("ERROR: " + $_.Exception.Message)
    Write-Host "Installation failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Please share this log with Digital Solution: $Log"
    Read-Host "Press Enter to close"
    exit 1
}
