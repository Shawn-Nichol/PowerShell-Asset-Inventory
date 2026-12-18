function New-ApplicationRecord
{
    <#
    .SYNOPSIS
        Creates the Applications sheet row for one installed non-standard application.

    .PARAMETER AppDetails
        Extra details for specific applications, keyed by definition Name,
        for example @{ Burli = <license info> }.
    #>
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory)]
        [hashtable]$Base,

        [Parameter(Mandatory)]
        $Application,

        [hashtable]$AppDetails = @{},

        [object[]]$RunningProcesses = @()
    )

    $Definition = $Application.Definition

    # Only some applications have extra details (Burli licensing).
    # Looking the name up returns nothing for every other application, so
    # those columns stay empty without needing an if statement.
    $Details = $AppDetails[$Definition.Name]

    New-ApplicationRow `
        -Base $Base `
        -ApplicationName $Application.DisplayName `
        -Functionality $Definition.Functionality `
        -UserType $Definition.UserType `
        -ServiceType $Definition.ServiceType `
        -Executable (Get-ExecutableName -Application $Application -RunningProcesses $RunningProcesses) `
        -Version $Application.DisplayVersion `
        -LicenseType $Details.LicenseType `
        -HaspID $Details.HaspID `
        -Notes $Definition.Notes
}
