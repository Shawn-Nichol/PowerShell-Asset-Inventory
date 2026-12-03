function Get-ComputerInventory
{
    <#
    .SYNOPSIS
        Audits the computer it runs on and returns one row per tracked application.

    .DESCRIPTION
        This is what runs on each target computer. Common applications (those
        marked Common, such as TeamViewer) are reported in their own columns
        on every row; every other tracked application gets its own row.

        It always returns at least one row: an error row if something fails,
        or a "No other tracked applications found" row if only common
        applications (or nothing) matched.

    .PARAMETER Settings
        Output of Import-InventorySettings: Applications, CommonApplications
        and Network.
    #>
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory)]
        [hashtable]$Settings
    )

    $ErrorActionPreference = 'Stop'
    $Common = $Settings.CommonApplications
    $Base   = New-BaseRecord -ComputerName $env:COMPUTERNAME -CommonApplications $Common

    try
    {
        $Base          = Get-MachineInfo -Network $Settings.Network -CommonApplications $Common
        $Processes     = @(Get-RunningProcess)
        $InstalledApps = @(Get-InstalledApplication -Applications $Settings.Applications)

        # Common applications are columns on every row, not rows of their own.
        $Base.CommonApps   = Get-CommonApplicationVersion -InstalledApps $InstalledApps -CommonApplications $Common
        $Base.TeamViewerID = (Get-TeamViewerInfo).TeamViewerID
        $RowApps           = @($InstalledApps | Where-Object { -not $_.Definition.Common })

        # Extra details for specific applications, keyed by definition Name.
        $AppDetails = @{
            'Burli' = Get-BurliInfo
        }

        $Records = @(
            $RowApps | ForEach-Object {
                New-ApplicationRecord -Base $Base -Application $_ -AppDetails $AppDetails -RunningProcesses $Processes
            }

            New-BurliRegistryRecord -Base $Base -Burli $AppDetails.Burli -InstalledApps $InstalledApps -Applications $Settings.Applications
        )

        if ($Records.Count -eq 0) { return New-AuditRecord -Base $Base -Notes 'No other tracked applications found' }

        return $Records
    }
    catch
    {
        return New-AuditRecord -Base $Base -Notes "Error: $($_.Exception.Message)"
    }
}
