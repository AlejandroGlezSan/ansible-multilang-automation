# scripts/vagrant/configure-winrm.ps1
# Configura WinRM para permitir conexiones desde Ansible

Write-Host "Configurando WinRM..."

# Habilitar autenticación básica
Set-Item WSMan:\localhost\Service\Auth\Basic $true

# Configurar para permitir credenciales no cifradas (solo para pruebas)
Set-Item WSMan:\localhost\Service\AllowUnencrypted $true

# Crear usuario admin adicional (opcional, pero útil)
net user admin "P@ssw0rd" /add /Y
net localgroup Administrators admin /add

# Abrir puerto 5985 en firewall (WinRM HTTP)
New-NetFirewallRule -DisplayName "WinRM HTTP" -Direction Inbound -LocalPort 5985 -Protocol TCP -Action Allow

Write-Host "WinRM configurado. El usuario vagrant/vagrant puede usarse."