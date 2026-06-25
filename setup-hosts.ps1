# One-time setup: hosts + HTTP URL permission (requires admin)
. "$PSScriptRoot\demo-config.ps1"

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "Requesting administrator..."
    Start-Process powershell -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

$HostsFile = "$env:SystemRoot\System32\drivers\etc\hosts"
$Entry = "127.0.0.1 $DemoHost"

$content = Get-Content $HostsFile -Raw
if ($content -match [regex]::Escape($DemoHost)) {
    Write-Host "[OK] hosts already configured"
} else {
    Add-Content -Path $HostsFile -Value "`n$Entry" -Encoding ASCII
    Write-Host "[OK] Added to hosts: $Entry"
}

netsh http add urlacl url="http://+:$Port/" user=Everyone 2>$null
netsh http add urlacl url="http://localhost:$Port/" user=Everyone 2>$null
Write-Host "[OK] HTTP URL permission registered"

ipconfig /flushdns | Out-Null
Write-Host "[OK] DNS cache flushed"
Write-Host ""
Write-Host "Setup complete. Demo URL:"
Write-Host $DemoUrl
Write-Host ""
pause
