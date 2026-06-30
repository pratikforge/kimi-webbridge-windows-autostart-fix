$ErrorActionPreference = "Stop"

$root = Join-Path $env:USERPROFILE ".kimi-webbridge"
$exe = Join-Path $root "bin\kimi-webbridge.exe"
$pidFile = Join-Path $root "daemon.pid"
$logDir = Join-Path $root "logs"
$logFile = Join-Path $logDir "autostart.log"

New-Item -ItemType Directory -Force -Path $logDir | Out-Null

function Write-AutostartLog {
    param([string]$Message)
    $stamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -LiteralPath $logFile -Value "$stamp $Message" -Encoding utf8
}

function Test-PortListening {
    $listener = Get-NetTCPConnection -LocalAddress 127.0.0.1 -LocalPort 10086 -State Listen -ErrorAction SilentlyContinue
    return $null -ne $listener
}

function Test-DaemonHttp {
    try {
        $response = & curl.exe -s -m 2 http://127.0.0.1:10086/status
        return $response -match '"running"\s*:\s*true'
    } catch {
        return $false
    }
}

function Wait-DaemonReady {
    param([int]$Seconds = 15)
    $deadline = (Get-Date).AddSeconds($Seconds)
    do {
        if ((Test-PortListening) -and (Test-DaemonHttp)) {
            return $true
        }
        Start-Sleep -Milliseconds 500
    } while ((Get-Date) -lt $deadline)
    return $false
}

try {
    Write-AutostartLog "startup check begin"

    if (-not (Test-Path -LiteralPath $exe)) {
        throw "missing executable: $exe"
    }

    if (Wait-DaemonReady -Seconds 2) {
        Write-AutostartLog "daemon already listening"
        exit 0
    }

    if (Test-Path -LiteralPath $pidFile) {
        $pidText = (Get-Content -LiteralPath $pidFile -Raw -ErrorAction SilentlyContinue).Trim()
        if ($pidText -match "^\d+$") {
            $proc = Get-Process -Id ([int]$pidText) -ErrorAction SilentlyContinue
            if ($null -eq $proc) {
                Remove-Item -LiteralPath $pidFile -Force
                Write-AutostartLog "removed stale pid file for dead pid $pidText"
            } else {
                Write-AutostartLog "pid file points to running process $pidText ($($proc.ProcessName))"
            }
        } else {
            Remove-Item -LiteralPath $pidFile -Force
            Write-AutostartLog "removed invalid pid file"
        }
    }

    & $exe start | ForEach-Object { Write-AutostartLog "start: $_" }

    if (Wait-DaemonReady -Seconds 20) {
        Write-AutostartLog "daemon listening after start"
        exit 0
    }

    Write-AutostartLog "daemon still not listening after start"
    exit 1
} catch {
    Write-AutostartLog "error: $($_.Exception.Message)"
    exit 1
}
