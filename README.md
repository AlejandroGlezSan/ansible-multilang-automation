# 🚀 Ansible Multilang Automation

Este repositorio muestra mi capacidad para combinar **Ansible** con múltiples lenguajes de programación en proyectos de automatización y administración de sistemas. Incluye ejemplos prácticos de hardening, monitorización, backups y chequeo de servicios usando **Bash**, **PowerShell**, **Java**, **Go**, **Ruby** y un dashboard web ligero.

## 📂 Estructura del proyecto
.
├── ansible/ # Automatización con Ansible
│ ├── ansible.cfg # Configuración global
│ ├── group_vars/ # Variables por grupo
│ ├── inventory/ # Inventarios por entorno (production, staging)
│ ├── playbooks/ # Playbooks principales
│ └── roles/ # Roles reutilizables
│ ├── common/ # Tareas comunes (actualización, paquetes básicos)
│ ├── hardening_linux/ # Hardening para Linux (ejecuta script Bash)
│ └── hardening_windows/ # Hardening para Windows (ejecuta script PowerShell)
├── dashboard/ # Dashboard web estático para monitorización
│ ├── index.html
│ ├── style.css
│ └── script.js
├── scripts/ # Scripts auxiliares en varios lenguajes
│ ├── bash/
│ │ ├── backup.sh # Backup incremental con rsync
│ │ └── fortress_hardening.sh # Hardening para Linux (heredado)
│ ├── powershell/
│ │ ├── Check-Services.ps1 # Comprueba servicios críticos en Windows
│ │ └── fortress_hardening.ps1 # Hardening para Windows
│ ├── java/
│ │ └── HealthChecker.java # Chequea disponibilidad de servicios HTTP
│ ├── go/
│ │ └── example.go # Ejemplo básico en Go
│ └── ruby/
│ └── example.rb # Ejemplo básico en Ruby
├── .gitignore
├── LICENSE
└── README.md


## 🛠️ Tecnologías utilizadas

| Categoría          | Tecnologías                                                                 |
|--------------------|-----------------------------------------------------------------------------|
| Orquestación       | Ansible                                                                     |
| Scripting          | Bash, PowerShell, Java, Go, Ruby                                            |
| Frontend           | HTML5, CSS3, JavaScript (ES6)                                               |
| Control de versiones | Git                                                                        |

## 🚦 Cómo usar

### Requisitos previos
- Ansible instalado (versión 2.9 o superior) en la máquina de control.
- Acceso SSH configurado a los servidores Linux (con clave privada).
- Acceso WinRM configurado a los servidores Windows.
- Para ejecutar los scripts de forma independiente, necesitas los intérpretes correspondientes (bash, PowerShell, Java, Go, Ruby) instalados en tu sistema.

### Ejecutar los playbooks de Ansible
Desde la raíz del repositorio, puedes lanzar la automatización completa para el entorno de producción o staging. El playbook principal (`site.yml`) aplica primero el rol común a todos los servidores y luego los roles de hardening específicos según el sistema operativo.

- Para producción, utiliza el inventario situado en `ansible/inventory/production/hosts`.
- Para staging, utiliza el inventario en `ansible/inventory/staging/hosts`.

El proceso mostrará por pantalla los resultados de cada tarea, incluyendo la salida de los scripts de hardening.

### Probar scripts individuales
Cada script puede ejecutarse de forma independiente para comprobar su funcionamiento o para usarlo fuera del flujo de Ansible:

- **Bash**: Los scripts de Bash (`backup.sh` y `fortress_hardening.sh`) están diseñados para entornos Linux. Deben ejecutarse con el intérprete de Bash y, en el caso del hardening, con permisos de superusuario.
- **PowerShell**: Los scripts de PowerShell (`Check-Services.ps1` y `fortress_hardening.ps1`) requieren una máquina Windows y deben ejecutarse en una sesión con privilegios de administrador. El script de hardening aplica configuraciones de seguridad que pueden requerir un reinicio posterior.
- **Java**: El programa `HealthChecker.java` debe compilarse primero con `javac` y luego ejecutarse con la máquina virtual de Java. Realiza peticiones HTTP a los puertos 80 y 443 de localhost e informa del código de respuesta.
- **Go**: El ejemplo en Go (`example.go`) se puede ejecutar directamente con el comando `go run` o compilarse para obtener un binario. Muestra un saludo y algunos ejemplos de manejo de datos.
- **Ruby**: El script de Ruby (`example.rb`) se ejecuta con el intérprete de Ruby y muestra un saludo simple junto con un iterador.

### Dashboard
El dashboard es una interfaz web estática que simula el estado de varios servidores. Simplemente abre el archivo `dashboard/index.html` en cualquier navegador moderno. La tabla se genera dinámicamente con JavaScript y muestra nombres de servidor, direcciones IP, servicios y su estado (activo/inactivo) junto con la fecha del último chequeo. Puedes modificar los datos de ejemplo directamente en `dashboard/script.js` para adaptarlos a tu entorno.

## 📌 Ejemplos destacados

- **Hardening automático**: Los roles `hardening_linux` y `hardening_windows` aplican configuraciones de seguridad mediante los scripts `fortress_hardening.sh` y `fortress_hardening.ps1` (heredados de mi proyecto anterior). Estos scripts actualizan el sistema, configuran el firewall, refuerzan el acceso remoto, instalan herramientas de protección (Fail2Ban, ClamAV, etc.) y establecen políticas de bloqueo de cuentas.
- **Chequeo de salud en Java**: `HealthChecker.java` es una utilidad sencilla que verifica si los servicios web de una máquina están respondiendo correctamente.
- **Backup con Bash**: `backup.sh` realiza copias de seguridad incrementales utilizando `rsync`, ideal para servidores Linux.
- **Monitorización de servicios Windows**: `Check-Services.ps1` consulta el estado de servicios críticos como IIS o SQL Server, mostrando si están en ejecución o detenidos.
- **Dashboard web**: Interfaz ligera que permite visualizar de un vistazo el estado de los servidores, pensada para integrarse con sistemas de monitorización reales.

## 🤝 Contribuciones

Las sugerencias y mejoras son bienvenidas. Si encuentras algún error o tienes ideas para nuevos ejemplos, abre un issue o envía un pull request.

## 📄 Licencia

MIT © Alejandro González Santana
