# Check-Wazuh.ps1
# Checks whether the Wazuh agent service is running on one or more lab machines.
# Usage:
#   . .\Check-Wazuh.ps1
#   Check-Wazuh -ComputerName "DC01"
#   Check-Wazuh -ComputerName "WIN11-01"
#   "DC01","WIN11-01" | ForEach-Object { Check-Wazuh -ComputerName $_ }

function Check-Wazuh {
    param(
        [Parameter(Mandatory)]
        [string]$ComputerName
    )

    try {
        $service = Get-Service -ComputerName $ComputerName `
                               -Name "WazuhSvc" `
                               -ErrorAction Stop

        if ($service.Status -eq "Running") {
            Write-Host "[$ComputerName] Wazuh agent is running ✓" -ForegroundColor Green
        } else {
            Write-Host "[$ComputerName] Wazuh agent is STOPPED" -ForegroundColor Yellow
        }
    }
    catch {
        Write-Host "[$ComputerName] Could not check Wazuh: $_" -ForegroundColor Red
    }
}
