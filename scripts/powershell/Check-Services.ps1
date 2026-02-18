# Comprueba servicios críticos en Windows
$services = @("W3SVC", "MSSQLSERVER")
foreach ($s in $services) {
    $status = Get-Service -Name $s -ErrorAction SilentlyContinue
    if ($status) {
        Write-Host "$s : $($status.Status)"
    } else {
        Write-Host "$s : No encontrado"
    }
}