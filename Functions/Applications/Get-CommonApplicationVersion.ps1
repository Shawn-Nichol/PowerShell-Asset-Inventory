function Get-CommonApplicationVersion
{
    <#
    .SYNOPSIS
        Returns the installed version of each common application, keyed by
        name, for the common application columns.

    .DESCRIPTION
        Common applications are installed on (almost) every computer, so
        they are reported as one column each instead of one row each.
        The value is the version, 'Installed' when no version is recorded,
        or 'Not installed'. When more than one program matches, such as
        TeamViewer and TeamViewer Host, the versions are joined with '; '.
    #>
    [CmdletBinding()]
    param
    (
        [object[]]$InstalledApps = @(),

        [string[]]$CommonApplications = @()
    )

    $Versions = [ordered]@{}

    foreach ($Name in $CommonApplications)
    {
        $Found = @(
            $InstalledApps |
                Where-Object { $_.Definition.Name -eq $Name } |
                ForEach-Object { Get-ValueOrDefault -Value $_.DisplayVersion -Default 'Installed' } |
                Select-Object -Unique
        )

        $Versions[$Name] = Get-ValueOrDefault -Value ($Found -join '; ') -Default 'Not installed'
    }

    $Versions
}
