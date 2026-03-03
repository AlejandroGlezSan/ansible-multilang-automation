// Datos simulados de los servidores
const servers = [
    { name: 'web01', ip: '192.168.1.10', service: 'HTTP', status: 'up', lastCheck: '2026-02-20 10:30' },
    { name: 'web02', ip: '192.168.1.11', service: 'HTTPS', status: 'up', lastCheck: '2026-02-20 10:31' },
    { name: 'db01', ip: '192.168.1.20', service: 'MySQL', status: 'down', lastCheck: '2026-02-20 10:29' },
    { name: 'win01', ip: '192.168.1.30', service: 'RDP', status: 'up', lastCheck: '2026-02-20 10:32' }
];

// Datos simulados de métricas de recursos
const metrics = [
    { server: 'web01', cpu: 42, ram: 65, disk: 72 },
    { server: 'web02', cpu: 38, ram: 58, disk: 68 },
    { server: 'db01', cpu: 78, ram: 88, disk: 45 },
    { server: 'win01', cpu: 25, ram: 42, disk: 55 }
];

// Función para determinar el nivel de alerta
function getMetricStatus(cpu, ram, disk) {
    const threshold = 85;
    const warningThreshold = 65;
    
    if (cpu >= threshold || ram >= threshold || disk >= threshold) {
        return 'crit';
    } else if (cpu >= warningThreshold || ram >= warningThreshold || disk >= warningThreshold) {
        return 'warn';
    }
    return 'ok';
}

function loadTable() {
    const tbody = document.getElementById('server-tbody');
    tbody.innerHTML = '';
    servers.forEach(s => {
        const row = document.createElement('tr');
        row.innerHTML = `
            <td>${s.name}</td>
            <td>${s.ip}</td>
            <td>${s.service}</td>
            <td class="${s.status === 'up' ? 'status-up' : 'status-down'}">${s.status.toUpperCase()}</td>
            <td>${s.lastCheck}</td>
        `;
        tbody.appendChild(row);
    });
}

function loadMetrics() {
    const tbody = document.getElementById('metrics-tbody');
    tbody.innerHTML = '';
    metrics.forEach(m => {
        const status = getMetricStatus(m.cpu, m.ram, m.disk);
        const row = document.createElement('tr');
        row.innerHTML = `
            <td>${m.server}</td>
            <td class="metric-${m.cpu >= 85 ? 'crit' : m.cpu >= 65 ? 'warn' : 'ok'}">${m.cpu}%</td>
            <td class="metric-${m.ram >= 85 ? 'crit' : m.ram >= 65 ? 'warn' : 'ok'}">${m.ram}%</td>
            <td class="metric-${m.disk >= 85 ? 'crit' : m.disk >= 65 ? 'warn' : 'ok'}">${m.disk}%</td>
            <td class="status-${status}">${status.toUpperCase()}</td>
        `;
        tbody.appendChild(row);
    });
}

window.onload = function() {
    loadTable();
    loadMetrics();
};