// Datos simulados de los servidores
const servers = [
    { name: 'web01', ip: '192.168.1.10', service: 'HTTP', status: 'up', lastCheck: '2026-02-20 10:30' },
    { name: 'web02', ip: '192.168.1.11', service: 'HTTPS', status: 'up', lastCheck: '2026-02-20 10:31' },
    { name: 'db01', ip: '192.168.1.20', service: 'MySQL', status: 'down', lastCheck: '2026-02-20 10:29' },
    { name: 'win01', ip: '192.168.1.30', service: 'RDP', status: 'up', lastCheck: '2026-02-20 10:32' }
];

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

window.onload = loadTable;