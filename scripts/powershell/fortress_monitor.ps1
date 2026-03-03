<#
.SYNOPSIS
    Fortress Monitoring para Windows (PowerShell) v1.0
.DESCRIPTION
    Monitorización en tiempo real de CPU, RAM, Disco, Red y Servicios en Windows.
    Incluye exportación a JSON y HTML, y modo watch continuo.
.NOTES
    Autor: Alejandro González Santana
    Versión: 1.0
#>

param(
    [switch]$Watch,
    [switch]$Json,
    [switch]$Html
)

# ─────────────────────────────────────────────
# Configuración inicial
# ─────────────────────────────────────────────
$GREEN    = "Green"
$YELLOW   = "Yellow"
$RED      = "Red"
$CYAN     = "Cyan"

$LOGFILE  = "C:\ProgramData\fortress_monitor.log"

# Umbrales configurables
$ThresholdCPU   = 85
$ThresholdRAM   = 85
$ThresholdDisk  = 85
$WatchInterval  = 60
$ServicesToCheck = @("W3SVC", "WinDefend", "EventLog", "wuauserv", "Schedule")

$AlertCount = 0

# ─────────────────────────────────────────────
# Funciones base
# ─────────────────────────────────────────────
function Write-Log {
    param([string]$Message, [string]$Color = "White")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$timestamp - $Message" | Out-File -FilePath $LOGFILE -Append -Encoding UTF8
    Write-Host $Message -ForegroundColor $Color
}

function Get-AlertLevel {
    param($Value, $Threshold)
    if ($Value -ge $Threshold) {
        return "CRIT"
    } elseif ($Value -ge ($Threshold - 20)) {
        return "WARN"
    } else {
        return "OK"
    }
}

function Get-ColorForLevel {
    param($Level)
    switch ($Level) {
        "OK"   { return $GREEN }
        "WARN" { return $YELLOW }
        "CRIT" { return $RED }
        default { return "White" }
    }
}

# ─────────────────────────────────────────────
# Función principal de monitorización
# ─────────────────────────────────────────────
function Invoke-Monitoring {
    param([bool]$ExportJson = $false, [bool]$ExportHtml = $false)
    
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $hostname  = [System.Environment]::MachineName
    $AlertCount = 0

    Write-Log "[+] Iniciando monitorización en $timestamp" $GREEN
    Write-Log "════════════════════════════════════════════════════" $GREEN

    # ─────────────────────────────────────────────
    # 1. CPU
    # ─────────────────────────────────────────────
    Write-Log "[+] Sección 1: Monitorización de CPU" $GREEN
    $cpu = Get-CimInstance Win32_Processor | Select-Object -ExpandProperty LoadPercentage
    if ($null -eq $cpu) { $cpu = 0 }
    $cpuLevel = Get-AlertLevel $cpu $ThresholdCPU
    $cpuColor = Get-ColorForLevel $cpuLevel
    
    if ($cpuLevel -ne "OK") { $AlertCount++ }
    Write-Log "    CPU: $cpu% [$cpuLevel]" $cpuColor

    # ─────────────────────────────────────────────
    # 2. RAM
    # ─────────────────────────────────────────────
    Write-Log "[+] Sección 2: Monitorización de RAM" $GREEN
    $os = Get-CimInstance Win32_OperatingSystem
    $ramTotal = $os.TotalVisibleMemorySize / 1MB
    $ramFree  = $os.FreePhysicalMemory / 1MB
    $ramUsed  = $ramTotal - $ramFree
    $ramPercent = [math]::Round(($ramUsed / $ramTotal) * 100, 2)
    $ramLevel = Get-AlertLevel $ramPercent $ThresholdRAM
    $ramColor = Get-ColorForLevel $ramLevel
    
    if ($ramLevel -ne "OK") { $AlertCount++ }
    Write-Log "    RAM: $([math]::Round($ramUsed, 2)) MB / $([math]::Round($ramTotal, 2)) MB ($ramPercent%) [$ramLevel]" $ramColor

    # ─────────────────────────────────────────────
    # 3. Disco
    # ─────────────────────────────────────────────
    Write-Log "[+] Sección 3: Monitorización de Disco" $GREEN
    $drives = Get-PSDrive -PSProvider FileSystem
    foreach ($drive in $drives) {
        if ($null -ne $drive.Used -and $null -ne $drive.Provider) {
            $total = $drive.Used + $drive.Free
            if ($total -gt 0) {
                $diskPercent = [math]::Round(($drive.Used / $total) * 100, 2)
                $diskLevel = Get-AlertLevel $diskPercent $ThresholdDisk
                $diskColor = Get-ColorForLevel $diskLevel
                
                if ($diskLevel -ne "OK") { $AlertCount++ }
                Write-Log "    $($drive.Name): $diskPercent% [$diskLevel]" $diskColor
            }
        }
    }

    # ─────────────────────────────────────────────
    # 4. Red
    # ─────────────────────────────────────────────
    Write-Log "[+] Sección 4: Monitorización de Red" $GREEN
    $adapters = Get-NetAdapterStatistics | Where-Object { $_.ReceivedBytes -gt 0 -or $_.SentBytes -gt 0 }
    foreach ($adapter in $adapters) {
        Write-Log "    $($adapter.Name): RX=$($adapter.ReceivedBytes) bytes, TX=$($adapter.SentBytes) bytes" $CYAN
    }

    # ─────────────────────────────────────────────
    # 5. Servicios
    # ─────────────────────────────────────────────
    Write-Log "[+] Sección 5: Estado de Servicios" $GREEN
    foreach ($service in $ServicesToCheck) {
        $svc = Get-Service -Name $service -ErrorAction SilentlyContinue
        if ($null -ne $svc) {
            if ($svc.Status -eq "Running") {
                Write-Log "    $service`: UP" $GREEN
            } else {
                Write-Log "    $service`: DOWN" $RED
                $AlertCount++
            }
        }
    }

    # ─────────────────────────────────────────────
    # 6. Resumen
    # ─────────────────────────────────────────────
    Write-Log "════════════════════════════════════════════════════" $GREEN
    Write-Log "[+] Resumen de Alertas" $GREEN
    Write-Log "[*] Total de alertas activas: $AlertCount" $YELLOW
    Write-Log "════════════════════════════════════════════════════" $GREEN

    # ─────────────────────────────────────────────
    # Exportar JSON
    # ─────────────────────────────────────────────
    if ($ExportJson) {
        $jsonReport = @{
            timestamp  = (Get-Date -u -Format "o")
            hostname   = $hostname
            cpu        = @{
                percent   = $cpu
                threshold = $ThresholdCPU
                status    = $cpuLevel
            }
            ram        = @{
                used_mb   = [math]::Round($ramUsed, 2)
                total_mb  = [math]::Round($ramTotal, 2)
                percent   = $ramPercent
                threshold = $ThresholdRAM
                status    = $ramLevel
            }
            alert_count = $AlertCount
        } | ConvertTo-Json
        
        $jsonReport | Out-File -FilePath "C:\Temp\fortress_monitor_report.json" -Encoding UTF8 -Force
        Write-Log "[+] Reporte JSON exportado a C:\Temp\fortress_monitor_report.json" $GREEN
    }

    # ─────────────────────────────────────────────
    # Exportar HTML
    # ─────────────────────────────────────────────
    if ($ExportHtml) {
        $htmlCpuStatus = $cpuLevel.ToLower()
        $htmlRamStatus = $ramLevel.ToLower()
        
        $htmlReport = @"
<!DOCTYPE html>
<html>
<head>
    <title>Fortress Monitor Report - $hostname</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background: #f5f5f5; }
        h1 { color: #333; }
        table { border-collapse: collapse; width: 100%; background: white; margin-top: 20px; }
        th { background: #333; color: white; padding: 10px; text-align: left; }
        td { padding: 10px; border-bottom: 1px solid ddd; }
        .ok { background: #90EE90; }
        .warn { background: #FFD700; }
        .crit { background: #FF6B6B; color: white; }
        .timestamp { color: #666; font-size: 0.9em; }
    </style>
</head>
<body>
    <h1>Fortress Monitor Report</h1>
    <p><strong>Servidor:</strong> $hostname</p>
    <p><strong>Fecha:</strong> <span class="timestamp">$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')</span></p>
    
    <table>
        <tr>
            <th>Métrica</th>
            <th>Valor</th>
            <th>Estado</th>
        </tr>
        <tr>
            <td>CPU</td>
            <td>$cpu%</td>
            <td class="$htmlCpuStatus">$cpuLevel</td>
        </tr>
        <tr>
            <td>RAM</td>
            <td>$ramPercent% ($([math]::Round($ramUsed, 2)) MB / $([math]::Round($ramTotal, 2)) MB)</td>
            <td class="$htmlRamStatus">$ramLevel</td>
        </tr>
    </table>
    
    <p><strong>Total Alertas:</strong> $AlertCount</p>
</body>
</html>
"@
        $htmlReport | Out-File -FilePath "C:\Temp\fortress_monitor_report.html" -Encoding UTF8 -Force
        Write-Log "[+] Reporte HTML exportado a C:\Temp\fortress_monitor_report.html" $GREEN
    }
}

# ─────────────────────────────────────────────
# Bucle principal (watch mode)
# ─────────────────────────────────────────────
if ($Watch) {
    Write-Log "[*] Modo WATCH activado. Ejecutando cada $WatchInterval segundos..." $CYAN
    while ($true) {
        Clear-Host
        Invoke-Monitoring -ExportJson $Json -ExportHtml $Html
        Start-Sleep -Seconds $WatchInterval
    }
} else {
    Invoke-Monitoring -ExportJson $Json -ExportHtml $Html
}
