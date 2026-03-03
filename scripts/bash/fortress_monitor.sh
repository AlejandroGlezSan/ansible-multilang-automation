#!/bin/bash
# =================================================================
# Project: Fortress Monitoring v1.0
# Author: Alejandro González Santana
# Purpose: Real-time system monitoring with alerting and export capabilities
# Features:
#   - CPU, RAM, Disk, Network, Services monitoring
#   - Watch mode: continuous monitoring every 60s
#   - JSON y HTML export
#   - Log to /var/log/fortress_monitor.log
# =================================================================

# Colores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

LOGFILE="/var/log/fortress_monitor.log"
WATCH_MODE=false
EXPORT_JSON=false
EXPORT_HTML=false

# ─────────────────────────────────────────────
# Configuración de umbrales
# ─────────────────────────────────────────────
THRESHOLD_CPU=85
THRESHOLD_RAM=85
THRESHOLD_DISK=85
WATCH_INTERVAL=60
SERVICES_TO_CHECK=("ssh" "ufw" "fail2ban" "clamav-freshclam" "auditd" "cron")

# ─────────────────────────────────────────────
# Parseo de argumentos
# ─────────────────────────────────────────────
for arg in "$@"; do
    case $arg in
        --watch)
            WATCH_MODE=true
            shift
            ;;
        --json)
            EXPORT_JSON=true
            shift
            ;;
        --html)
            EXPORT_HTML=true
            shift
            ;;
        --help|-h)
            echo "Uso: $0 [--watch] [--json] [--html] [--help]"
            echo ""
            echo "  --watch   Modo continuo: ejecuta monitorización cada 60 segundos."
            echo "  --json    Exporta reporte a /tmp/fortress_monitor_report.json"
            echo "  --html    Exporta reporte a /tmp/fortress_monitor_report.html"
            echo "  --help    Muestra esta ayuda."
            exit 0
            ;;
    esac
done

# ─────────────────────────────────────────────
# Funciones base
# ─────────────────────────────────────────────
log() {
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "$timestamp - $1" >> "$LOGFILE"
    echo -e "$1"
}

get_alert_level() {
    local value=$1
    local threshold=$2
    if (( $(echo "$value >= $threshold" | bc -l) )); then
        echo "CRIT"
    elif (( $(echo "$value >= $(($threshold - 20))" | bc -l) )); then
        echo "WARN"
    else
        echo "OK"
    fi
}

color_for_level() {
    local level=$1
    case "$level" in
        OK)   echo "$GREEN" ;;
        WARN) echo "$YELLOW" ;;
        CRIT) echo "$RED" ;;
        *)    echo "$NC" ;;
    esac
}

# ─────────────────────────────────────────────
# Función principal de monitorización
# ─────────────────────────────────────────────
run_monitor() {
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local hostname=$(hostname)
    local alert_count=0

    log "${GREEN}[+] Iniciando monitorización en $timestamp${NC}"
    log "${GREEN}════════════════════════════════════════════════════${NC}"

    # ─────────────────────────────────────────────
    # 1. CPU
    # ─────────────────────────────────────────────
    log "${GREEN}[+] Sección 1: Monitorización de CPU${NC}"
    local cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print int($2)}')
    local cpu_level=$(get_alert_level "$cpu_usage" "$THRESHOLD_CPU")
    local cpu_color=$(color_for_level "$cpu_level")
    
    if [ "$cpu_level" != "OK" ]; then
        ((alert_count++))
    fi
    log "${cpu_color}    CPU: $cpu_usage% [$cpu_level]${NC}"

    # ─────────────────────────────────────────────
    # 2. RAM
    # ─────────────────────────────────────────────
    log "${GREEN}[+] Sección 2: Monitorización de RAM${NC}"
    local ram_info=$(free -m | grep Mem)
    local ram_total=$(echo $ram_info | awk '{print $2}')
    local ram_used=$(echo $ram_info | awk '{print $3}')
    local ram_percent=$((ram_used * 100 / ram_total))
    local ram_level=$(get_alert_level "$ram_percent" "$THRESHOLD_RAM")
    local ram_color=$(color_for_level "$ram_level")
    
    if [ "$ram_level" != "OK" ]; then
        ((alert_count++))
    fi
    log "${ram_color}    RAM: $ram_used MB / $ram_total MB ($ram_percent%) [$ram_level]${NC}"

    # ─────────────────────────────────────────────
    # 3. Disco
    # ─────────────────────────────────────────────
    log "${GREEN}[+] Sección 3: Monitorización de Disco${NC}"
    local disk_issues=0
    df -h | awk 'NR>1 {print $1, $5, $6}' | while read disk percent mount; do
        local disk_num=${percent%\%}
        local disk_level=$(get_alert_level "$disk_num" "$THRESHOLD_DISK")
        local disk_color=$(color_for_level "$disk_level")
        if [ "$disk_level" != "OK" ]; then
            disk_issues=$((disk_issues + 1))
        fi
        log "${disk_color}    $mount: $percent [$disk_level]${NC}"
    done

    # ─────────────────────────────────────────────
    # 4. Red
    # ─────────────────────────────────────────────
    log "${GREEN}[+] Sección 4: Monitorización de Red${NC}"
    if [ -f /proc/net/dev ]; then
        awk 'NR>2 {print $1, $2, $10}' /proc/net/dev | while read iface recv sent; do
            iface=${iface%:}
            if [ "$recv" != "0" ] || [ "$sent" != "0" ]; then
                log "    $iface: RX=$recv bytes, TX=$sent bytes"
            fi
        done
    fi

    # ─────────────────────────────────────────────
    # 5. Servicios
    # ─────────────────────────────────────────────
    log "${GREEN}[+] Sección 5: Estado de Servicios${NC}"
    for service in "${SERVICES_TO_CHECK[@]}"; do
        if systemctl is-active --quiet "$service" 2>/dev/null; then
            log "${GREEN}    $service: UP${NC}"
        else
            log "${RED}    $service: DOWN${NC}"
            ((alert_count++))
        fi
    done

    # ─────────────────────────────────────────────
    # 6. Resumen
    # ─────────────────────────────────────────────
    log "${GREEN}════════════════════════════════════════════════════${NC}"
    log "${GREEN}[+] Resumen de Alertas${NC}"
    log "${YELLOW}[*] Total de alertas activas: $alert_count${NC}"
    log "${GREEN}════════════════════════════════════════════════════${NC}"

    # ─────────────────────────────────────────────
    # Exportar JSON
    # ─────────────────────────────────────────────
    if [ "$EXPORT_JSON" = true ]; then
        cat > /tmp/fortress_monitor_report.json <<EOF
{
  "timestamp": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "hostname": "$hostname",
  "cpu": {
    "percent": $cpu_usage,
    "threshold": $THRESHOLD_CPU,
    "status": "$cpu_level"
  },
  "ram": {
    "used_mb": $ram_used,
    "total_mb": $ram_total,
    "percent": $ram_percent,
    "threshold": $THRESHOLD_RAM,
    "status": "$ram_level"
  },
  "alert_count": $alert_count
}
EOF
        log "${GREEN}[+] Reporte JSON exportado a /tmp/fortress_monitor_report.json${NC}"
    fi

    # ─────────────────────────────────────────────
    # Exportar HTML
    # ─────────────────────────────────────────────
    if [ "$EXPORT_HTML" = true ]; then
        cat > /tmp/fortress_monitor_report.html <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>Fortress Monitor Report - $hostname</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background: #f5f5f5; }
        h1 { color: #333; }
        table { border-collapse: collapse; width: 100%; background: white; margin-top: 20px; }
        th { background: #333; color: white; padding: 10px; text-align: left; }
        td { padding: 10px; border-bottom: 1px solid #ddd; }
        .ok { background: #90EE90; }
        .warn { background: #FFD700; }
        .crit { background: #FF6B6B; }
        .timestamp { color: #666; font-size: 0.9em; }
    </style>
</head>
<body>
    <h1>Fortress Monitor Report</h1>
    <p><strong>Servidor:</strong> $hostname</p>
    <p><strong>Fecha:</strong> <span class="timestamp">$(date '+%Y-%m-%d %H:%M:%S')</span></p>
    
    <table>
        <tr>
            <th>Métrica</th>
            <th>Valor</th>
            <th>Estado</th>
        </tr>
        <tr>
            <td>CPU</td>
            <td>$cpu_usage%</td>
            <td class="$(echo $cpu_level | tr '[:upper:]' '[:lower:]')">$cpu_level</td>
        </tr>
        <tr>
            <td>RAM</td>
            <td>$ram_percent% ($ram_used MB / $ram_total MB)</td>
            <td class="$(echo $ram_level | tr '[:upper:]' '[:lower:]')">$ram_level</td>
        </tr>
    </table>
    
    <p><strong>Total Alertas:</strong> $alert_count</p>
</body>
</html>
EOF
        log "${GREEN}[+] Reporte HTML exportado a /tmp/fortress_monitor_report.html${NC}"
    fi
}

# ─────────────────────────────────────────────
# Bucle principal (watch mode)
# ─────────────────────────────────────────────
if [ "$WATCH_MODE" = true ]; then
    log "${CYAN}[*] Modo WATCH activado. Ejecutando cada $WATCH_INTERVAL segundos...${NC}"
    while true; do
        clear
        run_monitor
        sleep "$WATCH_INTERVAL"
    done
else
    run_monitor
fi
