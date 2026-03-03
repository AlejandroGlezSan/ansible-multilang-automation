# scripts/vagrant/configure-winrm.ps1
<#
	ADVERTENCIA: Este script solo debe usarse en entornos de desarrollo locales (Vagrant).

	- Contiene configuraciones inseguras (ej. `AllowUnencrypted = $true`) y credenciales de ejemplo en
		texto plano. NO EJECUTAR en servidores de staging o producción.
	- Para entornos reales, configure WinRM con HTTPS, certificados válidos y credenciales seguras.
	- El reinicio, apertura de puertos y creación de usuarios deben revisarse por el equipo de seguridad.

	Uso recomendado: ejecutar únicamente en la VM de Vagrant creada para pruebas y desarrollo.
	Mantener este archivo fuera de entornos con datos sensibles.
#>

Write-Host "Configurando WinRM (SOLO para Vagrant/development)..."

# Habilitar autenticación básica (solo para Vagrant/development)
Set-Item WSMan:\localhost\Service\Auth\Basic $true

# Configurar para permitir credenciales no cifradas (solo para pruebas locales)
# RIESGO: esto transmite credenciales en texto claro. No usar en entornos expuestos.
Set-Item WSMan:\localhost\Service\AllowUnencrypted $true

# Crear usuario admin adicional de ejemplo (NO usar en producción)
net user admin "P@ssw0rd" /add /Y
net localgroup Administrators admin /add

# Abrir puerto 5985 en firewall (WinRM HTTP)
New-NetFirewallRule -DisplayName "WinRM HTTP" -Direction Inbound -LocalPort 5985 -Protocol TCP -Action Allow

Write-Host "WinRM configurado para Vagrant. No usar estas configuraciones en producción."