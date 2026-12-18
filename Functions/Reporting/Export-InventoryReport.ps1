function Export-InventoryReport
{
    <#
    .SYNOPSIS
        Writes the Computers and Applications sheets and returns the report
        path(s).

    .DESCRIPTION
        Rows are split by their Sheet property:
          Computers     one row per computer, standard application versions
                        as columns
          Applications  one row per non-standard application found

        When the ImportExcel module is installed, both sheets are written to
        one workbook, AssetInventory-<date>_<time>.xlsx. Otherwise each sheet
        is written to its own CSV:
          AssetInventory-<date>_<time>-Computers.csv
          AssetInventory-<date>_<time>-Applications.csv

        ImportExcel does not need Excel installed:
          Install-Module ImportExcel -Scope CurrentUser
    #>
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory)]
        [object[]]$Records,

        [Parameter(Mandatory)]
        [string]$OutputPath
    )

    # -Force returns the folder if it already exists, so no check is needed.
    New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null

    # Sheet only routes the row; remoting adds PSComputerName, RunspaceId and
    # PSShowComputerName to every returned object. None are report columns.
    $NotColumns = 'Sheet', 'PSComputerName', 'RunspaceId', 'PSShowComputerName'

    $Sheets = [ordered]@{
        Computers    = @(
            $Records |
                Where-Object Sheet -eq 'Computers' |
                Sort-Object -Property 'Server / Workstation Name' |
                Select-Object -Property * -ExcludeProperty $NotColumns
        )
        Applications = @(
            $Records |
                Where-Object Sheet -eq 'Applications' |
                Sort-Object -Property 'Server / Workstation Name', 'Application Name' |
                Select-Object -Property * -ExcludeProperty $NotColumns
        )
    }

    $BaseName = 'AssetInventory-{0}' -f (Get-Date -Format 'yyyy-MM-dd_HHmm')

    # An empty sheet has no rows to take column names from, so it is skipped.
    $SheetsWithRows = @($Sheets.Keys | Where-Object { $Sheets[$_].Count -gt 0 })

    if (Get-Module -ListAvailable -Name ImportExcel)
    {
        $FilePath = Join-Path -Path $OutputPath -ChildPath "$BaseName.xlsx"

        foreach ($Name in $SheetsWithRows)
        {
            $Sheets[$Name] |
                Export-Excel -Path $FilePath -WorksheetName $Name -ClearSheet -AutoSize -AutoFilter -FreezeTopRow -BoldTopRow
        }

        return $FilePath
    }

    Write-Verbose 'ImportExcel not installed; writing one CSV per sheet. Install-Module ImportExcel -Scope CurrentUser for a single workbook.'

    foreach ($Name in $SheetsWithRows)
    {
        $FilePath = Join-Path -Path $OutputPath -ChildPath "$BaseName-$Name.csv"
        $Sheets[$Name] | Export-Csv -Path $FilePath -NoTypeInformation
        $FilePath
    }
}
