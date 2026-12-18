function Get-ComputerInventory
{
    <#
    .SYNOPSIS
        Audits the computer it runs on and returns its Computers sheet row
        and its Applications sheet rows.

    .DESCRIPTION
        This is what runs on each target computer. It returns:
          - one Computers sheet row, with a version column for each standard
            (Common) application such as TeamViewer
          - one Applications sheet row per non-standard tracked application

        The Computers row is always returned: if something fails it carries
        the error in Notes, so the computer never drops out of the report.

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

        # Standard applications are columns on the Computers sheet.
        $Base.CommonApps   = Get-CommonApplicationVersion -InstalledApps $InstalledApps -CommonApplications $Common
        $Base.TeamViewerID = (Get-TeamViewerInfo).TeamViewerID
        $OtherApps         = @($InstalledApps | Where-Object { -not $_.Definition.Common })

        # Extra details for specific applications, keyed by definition Name.
        $AppDetails = @{
            'Burli' = Get-BurliInfo
        }

        # Everything else goes on the Applications sheet.
        $ApplicationRows = @(
            $OtherApps | ForEach-Object {
                New-ApplicationRecord -Base $Base -Application $_ -AppDetails $AppDetails -RunningProcesses $Processes
            }

            New-BurliRegistryRecord -Base $Base -Burli $AppDetails.Burli -InstalledApps $InstalledApps -Applications $Settings.Applications
        )

        New-ComputerRecord -Base $Base -ApplicationCount $ApplicationRows.Count
        $ApplicationRows
    }
    catch
    {
        New-ComputerRecord -Base $Base -Notes "Error: $($_.Exception.Message)"
    }
}
