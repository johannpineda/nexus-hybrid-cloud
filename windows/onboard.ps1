# Requires ActiveDirectory module and a delegated lab account.
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][string]$Csv,[Parameter(Mandatory)][string]$OU)
Import-Module ActiveDirectory -ErrorAction Stop
foreach ($row in Import-Csv $Csv) {
    if ($row.Username -notmatch '^[a-zA-Z0-9._-]{1,20}$') { throw 'Invalid username' }
    if (Get-ADUser -Filter "SamAccountName -eq '$($row.Username)'") { continue }
    if ($PSCmdlet.ShouldProcess($row.Username,'Create disabled account')) {
        New-ADUser -Name $row.Name -SamAccountName $row.Username -Path $OU -Enabled $false -ErrorAction Stop
    }
}
