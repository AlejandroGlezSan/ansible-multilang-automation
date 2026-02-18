# 🚀 Ansible Multilang Automation

Este repositorio muestra mi capacidad para combinar **Ansible** con múltiples lenguajes de programación en proyectos de automatización y administración de sistemas. Incluye ejemplos prácticos de hardening, monitorización y despliegue usando Bash, PowerShell, Java y desarrollo web.

## 📂 Estructura

- `inventory/` - Inventarios por entorno (production, staging).
- `playbooks/` - Playbooks principales de Ansible.
- `roles/` - Roles reutilizables:
  - `common` - Tareas comunes (actualización, paquetes básicos).
  - `hardening_linux` - Aplica hardening en Linux usando scripts Bash.
  - `hardening_windows` - Aplica hardening en Windows usando PowerShell.
- `scripts/` - Scripts auxiliares en Bash, PowerShell y Java.
- `dashboard/` - Dashboard web ligero para monitorización (HTML/CSS/JS).
- `docs/` - Documentación de arquitectura.

## 🛠️ Tecnologías utilizadas

- **Ansible** - Automatización de infraestructura.
- **Bash** - Scripting para Linux.
- **PowerShell** - Scripting para Windows.
- **Java** - Herramienta de chequeo de salud.
- **HTML/CSS/JavaScript** - Dashboard de visualización.

## 🚦 Cómo usar

1. Clona el repositorio.
2. Configura los inventarios en `inventory/`.
3. Ejecuta los playbooks:
   ```bash
   ansible-playbook -i inventory/production playbooks/site.yml
   Los scripts individuales están en scripts/ y pueden ejecutarse manualmente.

El dashboard puede desplegarse en cualquier servidor web estático.

📌 Ejemplos destacados
Hardening Linux: El rol hardening_linux ejecuta el script fortress_hardening.sh (heredado de mi proyecto anterior) para securizar servidores Debian/Ubuntu.

Hardening Windows: El rol hardening_windows utiliza fortress_hardening.ps1 para aplicar configuraciones de seguridad en Windows.

Chequeo Java: HealthChecker.java realiza pings a servicios y reporta estado.

Dashboard: Interfaz web que consume una API (Node.js opcional) para mostrar métricas en tiempo real.

## 📄 Licencia

MIT

