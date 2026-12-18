function New-ComputerRecord
{
    <#
    .SYNOPSIS
        Creates the Computers sheet row for one computer.

    .DESCRIPTION
        Every computer gets exactly one row on the Computers sheet, including
        computers that could not be audited (the reason is in Notes).

        The property names and order here define the Computers sheet columns:
        computer, hardware, users, network, security, standard (common)
        applications and remote access, then the count of non-standard
        applications and notes.

        Common applications add one '<Name> Version' column each, taken from
        $Base.CommonApps. Every row for a run is built from the same list of
        names, so all rows have the same columns.

        The Sheet property tells Export-InventoryReport which sheet the row
        belongs on; it is not exported as a column.

    .PARAMETER ApplicationCount
        Number of rows this computer has on the Applications sheet.
        Left blank for computers that could not be audited.
    #>
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory)]
        [hashtable]$Base,

        [string]$ApplicationCount = '',

        [string]$Notes = ''
    )

    $Computer = [ordered]@{
        Sheet                                           = 'Computers'

        # Computer
        'Server / Workstation Name'                     = $Base.ComputerName
        'On-Air or Office'                              = $Base.Location
        'Time Zone'                                     = $Base.TimeZone
        'OS'                                            = $Base.OS
        'VM / BM / HW'                                  = $Base.MachineType
        'Serial Number'                                 = $Base.SerialNumber
        'BIOS Manufacturer'                             = $Base.BiosManufacturer
        'BIOS Version'                                  = $Base.BiosVersion
        'BIOS Release Date'                             = $Base.BiosReleaseDate

        # Hardware
        'CPU'                                           = $Base.CPU
        'RAM (GB)'                                      = $Base.RamGB
        'C: Size (GB)'                                  = $Base.DiskSizeGB
        'C: Free (GB)'                                  = $Base.DiskFreeGB

        # Users
        'Auto-Logon Enabled'                            = $Base.AutoLogonEnabled
        'Auto-Logon User'                               = $Base.AutoLogonUser
        'Last Logged-On User'                           = $Base.LastLoggedOnUser

        # Network
        'IP Address'                                    = $Base.IPAddress
        'Subnet Mask'                                   = $Base.SubnetMask
        'Default Gateway'                               = $Base.DefaultGateway
        'Static IP or DHCP'                             = $Base.AddressType
        'Wheatstone'                                    = $Base.WheatstoneIP
        'Other IP Addresses'                            = $Base.OtherIPAddresses

        # Security
        'Secure Boot'                                   = $Base.SecureBoot
        'TPM'                                           = $Base.Tpm
        'BitLocker (C:)'                                = $Base.BitLocker
        'RDP'                                           = $Base.Rdp
        'SMBv1'                                         = $Base.Smb1
        'Firewall'                                      = $Base.Firewall
        'Reboot Pending'                                = $Base.RebootPending
    }

    # Standard applications and remote access: one version column per common
    # application, then the TeamViewer ID.
    foreach ($Name in $Base.CommonApps.Keys)
    {
        $Computer["$Name Version"] = [string]$Base.CommonApps[$Name]
    }

    $Computer['TeamViewer ID']             = $Base.TeamViewerID
    $Computer['Non-Standard Applications'] = $ApplicationCount
    $Computer['Notes']                     = $Notes

    [PSCustomObject]$Computer
}
