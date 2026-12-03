function New-AuditRecord
{
    <#
    .SYNOPSIS
        Creates one report row: the computer details plus one application.

    .DESCRIPTION
        The property names and order here define the CSV columns:
        computer, hardware, users, network, security, common applications
        and remote access, application, licensing, then notes.

        Common applications add one '<Name> Version' column each, taken from
        $Base.CommonApps. Every row for a run is built from the same list of
        names, so all rows have the same columns.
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

    $Computer = [ordered]@{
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

    # Common applications and remote access: one version column per common
    # application, then the TeamViewer ID.
    $CommonColumns = [ordered]@{}

    foreach ($Name in $Base.CommonApps.Keys)
    {
        $CommonColumns["$Name Version"] = [string]$Base.CommonApps[$Name]
    }

    $CommonColumns['TeamViewer ID'] = $Base.TeamViewerID

    $Application = [ordered]@{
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

    $Row = [ordered]@{}

    foreach ($Section in $Computer, $CommonColumns, $Application)
    {
        foreach ($Key in $Section.Keys) { $Row[$Key] = $Section[$Key] }
    }

    [PSCustomObject]$Row
}
