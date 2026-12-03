function New-StatusRecord
{
    <#
    .SYNOPSIS
        Creates a report row for a computer that could not be audited.
    #>
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory)]
        [string]$ComputerName,

        [Parameter(Mandatory)]
        [string]$Notes,

        [string[]]$CommonApplications = @()
    )

    $Base = New-BaseRecord -ComputerName $ComputerName -CommonApplications $CommonApplications

    New-AuditRecord -Base $Base -Notes $Notes
}
