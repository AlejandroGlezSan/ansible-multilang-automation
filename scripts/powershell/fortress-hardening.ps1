<#
.SYNOPSIS
    Zero-Touch Server Hardening para Windows (PowerShell)
.DESCRIPTION
    Automatiza la configuración de seguridad esencial en sistemas Windows.
    Requiere ejecución como Administrador.
.NOTES
    Autor: Alejandro González Santana
    Versión: 1.0
#>

#Requires -RunAsAdministrator

$GREEN = "Green"
$YELLOW = "Yellow"
$RED = "Red"
$NC = "White"

$LOGFILE = "C:\ProgramData\fortress_hardening.log"

function Write-Log {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$timestamp - $Message" | Out-File -FilePath $LOGFILE -Append
    Write-Host $Message -ForegroundColor $Color
}

Write-Log "[+] Iniciando protocolo de Hardening para Windows..." $GREEN

$backupDir = "C:\HardeningBackup_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
Write-Log "[*] Creando backup en $backupDir" $YELLOW

secedit /export /cfg "$backupDir\security_policy.inf" | Out-Null
netsh advfirewall export "$backupDir\firewall.wfw" | Out-Null
reg export "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server" "$backupDir\rdp.reg" /y 2>&1 | Out-Null

if (Get-Module -ListAvailable -Name PSWindowsUpdate) {
    Import-Module PSWindowsUpdate
    Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -AutoReboot:$false | Out-File -FilePath $LOGFILE -Append
} else {
    Write-Log "[!] Módulo PSWindowsUpdate no instalado. Las actualizaciones deben gestionarse manualmente." $YELLOW
}

Write-Log "[+] Configurando Firewall de Windows..." $GREEN
netsh advfirewall reset | Out-Null
Set-NetFirewallProfile -Profile Domain,Public,Private -DefaultInboundAction Block -DefaultOutboundAction Allow

New-NetFirewallRule -DisplayName "Allow RDP" -Direction Inbound -Protocol TCP -LocalPort 3389 -Action Allow | Out-Null
New-NetFirewallRule -DisplayName "Allow HTTP" -Direction Inbound -Protocol TCP -LocalPort 80 -Action Allow | Out-Null
New-NetFirewallRule -DisplayName "Allow HTTPS" -Direction Inbound -Protocol TCP -LocalPort 443 -Action Allow | Out-Null
New-NetFirewallRule -DisplayName "Allow ICMP (ping)" -Protocol ICMPv4 -IcmpType 8 -Direction Inbound -Action Allow | Out-Null
Disable-NetFirewallRule -DisplayName "File and Printer Sharing (SMB-In)" | Out-Null

Write-Log "[+] Reforzando seguridad de RDP..." $GREEN
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" -Name "UserAuthentication" -Value 1

Write-Log "[+] Configurando política de bloqueo de cuentas..." $GREEN
$seceditContent = @"
[System Access]
LockoutBadCount = 5
ResetLockoutCount = 30
LockoutDuration = 30
"@
$seceditContent | Out-File -FilePath "$env:TEMP\lockout.inf" -Encoding ascii
secedit /configure /db "$env:TEMP\lockout.sdb" /cfg "$env:TEMP\lockout.inf" /quiet | Out-Null

Write-Log "[+] Configurando Windows Defender..." $GREEN
Update-MpSignature | Out-Null
Set-MpPreference -DisableRealtimeMonitoring $false
$scanTask = Get-ScheduledTask -TaskName "Windows Defender Scheduled Scan" -ErrorAction SilentlyContinue
if ($scanTask) {
    Enable-ScheduledTask -TaskName "Windows Defender Scheduled Scan"
} else {
    $action = New-ScheduledTaskAction -Execute "MpCmdRun.exe" -Argument "-Scan -ScanType 1"
    $trigger = New-ScheduledTaskTrigger -Daily -At 03:00AM
    Register-ScheduledTask -TaskName "Windows Defender Daily Quick Scan" -Action $action -Trigger $trigger -User "SYSTEM" -RunLevel Highest
}

Write-Log "[+] Deshabilitando SMBv1, LLMNR y otros protocolos obsoletos..." $GREEN
Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force
$regPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient"
if (-not (Test-Path $regPath)) { New-Item -Path $regPath -Force | Out-Null }
Set-ItemProperty -Path $regPath -Name "EnableMulticast" -Value 0 -Type DWord
$interfaces = Get-WmiObject Win32_NetworkAdapterConfiguration | Where-Object { $_.IPEnabled -eq $true }
foreach ($iface in $interfaces) {
    $iface.SetTcpipNetbios(2) | Out-Null
}

Write-Log "[+] Aplicando protecciones de red (SYN cookies, etc.)..." $GREEN
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "SynAttackProtect" -Value 1
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "EnableICMPRedirect" -Value 0
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "DisableIPSourceRouting" -Value 2
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "EnableDeadGWDetect" -Value 0
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "KeepAliveTime" -Value 300000

Write-Log "[+] Configurando políticas de auditoría..." $GREEN
auditpol /set /subcategory:"Logon" /success:enable /failure:enable | Out-Null
auditpol /set /subcategory:"Account Logon" /success:enable /failure:enable | Out-Null
auditpol /set /subcategory:"Security Group Management" /success:enable /failure:enable | Out-Null

Write-Log "[+] Asegurando UAC..." $GREEN
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "EnableLUA" -Value 1
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "ConsentPromptBehaviorAdmin" -Value 2

Write-Log "[+] Hardening completado. Sistema securizado y optimizado." $GREEN
Write-Log "[!] Recuerda: La mejor seguridad es la que no requiere intervención." $GREEN
Write-Log "[*] Log disponible en: $LOGFILE" $YELLOW
Write-Log "[*] Backups guardados en: $backupDir" $YELLOW

Read-Host "Presiona Enter para salir"