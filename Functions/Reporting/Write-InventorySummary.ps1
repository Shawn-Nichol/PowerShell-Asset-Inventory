function Write-InventorySummary
{
    <#
    .SYNOPSIS
        Prints a short summary of the inventory run.
    #>
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory)]
        [object[]]$Records,

        [Parameter(Mandatory)]
        [int]$ComputerCount,

        [Parameter(Mandatory)]
        [string[]]$ReportPath
    )

    $ProblemPattern = '^(Offline|WinRM unavailable|Error:)'

    $ComputerRows    = @($Records | Where-Object Sheet -eq 'Computers')
    $ApplicationRows = @($Records | Where-Object Sheet -eq 'Applications')

    $ProblemComputers = @(
        $ComputerRows |
            Where-Object { $_.Notes -match $ProblemPattern } |
            ForEach-Object { $_.'Server / Workstation Name' } |
            Sort-Object -Unique
    )

    Write-Host ''
    Write-Host "Computers        : $ComputerCount" -ForegroundColor Cyan
    Write-Host "Need attention   : $($ProblemComputers.Count) (see the Notes column)" -ForegroundColor Cyan
    Write-Host "Non-standard apps: $($ApplicationRows.Count) (Applications sheet)" -ForegroundColor Cyan
    Write-Host ''
    Write-Host 'Report exported to:' -ForegroundColor Green
    $ReportPath | ForEach-Object { Write-Host $_ -ForegroundColor Cyan }
}
