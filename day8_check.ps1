$ports = @(1088, 1089)
foreach ($p in $ports) {
    $listener = Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue
    if ($listener) {
        $addr = $listener.LocalAddress
        Write-Host "Port $p : LISTENING on $addr"
    } else {
        Write-Host "Port $p : CLOSED"
    }
}
$svc = Get-Process Day8Svc -ErrorAction SilentlyContinue
$gui = Get-Process Day8 -ErrorAction SilentlyContinue
$svcStatus = if ($svc) { "PID " + $svc.Id } else { "NOT RUNNING" }
$guiStatus = if ($gui) { "PID " + $gui.Id } else { "NOT RUNNING" }
Write-Host "Day8Svc: $svcStatus"
Write-Host "Day8.exe: $guiStatus"
