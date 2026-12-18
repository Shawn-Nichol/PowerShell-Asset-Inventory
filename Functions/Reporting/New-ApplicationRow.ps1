function New-ApplicationRow
{
    <#
    .SYNOPSIS
        Creates one Applications sheet row: a non-standard application
        found on a computer.

    .DESCRIPTION
        The Applications sheet lists only applications that are not on every
        computer (definitions without Common = $true). Standard applications
        are version columns on the Computers sheet instead.

        Each row repeats the computer name and On-Air or Office, so the sheet
        can be filtered on its own and matched back to the Computers sheet.

        The property names and order here define the Applications sheet
        columns. The Sheet property tells Export-InventoryReport which sheet
        the row belongs on; it is not exported as a column.
    #>
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory)]
        [hashtable]$Base,

        [string]$ApplicationName = '',
        [string]$Functionality = '',
        [string]$UserType = '',
        [string]$ServiceType = '',
        [string]$Executable = '',
        [string]$Version = '',
        [string]$LicenseType = '',
        [string]$HaspID = '',
        [string]$Notes = ''
    )

    [PSCustomObject][ordered]@{
        Sheet                                           = 'Applications'

        # Computer
        'Server / Workstation Name'                     = $Base.ComputerName
        'On-Air or Office'                              = $Base.Location

        # Application
        'Application Name'                              = $ApplicationName
        'Version'                                       = $Version
        'Functionality'                                 = $Functionality
        'End User / Server / Service'                   = $UserType
        'Service / App'                                 = $ServiceType
        'Executable / startup'                          = $Executable

        # Licensing
        'Network HASP, Dedicated HASP, by File (codes)' = $LicenseType
        'Hasp ID'                                       = $HaspID

        'Notes'                                         = $Notes
    }
}
