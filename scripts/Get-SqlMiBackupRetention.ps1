<#
.SYNOPSIS
    Read-only report of Azure SQL Managed Instances, their databases and backup retention.

.DESCRIPTION
    For each managed instance in a resource group, lists the instance size and every
    user database with its status and short-term (point-in-time restore) retention days.
    Nothing is changed.

.PARAMETER ResourceGroupName
    Resource group that holds the managed instance(s).

.PARAMETER InstanceName
    Optional. Limit the report to one managed instance.

.EXAMPLE
    .\Get-SqlMiBackupRetention.ps1 -ResourceGroupName "<resource-group>"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $ResourceGroupName,
    [string] $InstanceName
)

$ErrorActionPreference = "Stop"

foreach ($module in "Az.Accounts", "Az.Sql") {
    if (-not (Get-Module -ListAvailable -Name $module)) {
        throw "Install the module first: Install-Module $module -Scope CurrentUser"
    }
}

if (-not (Get-AzContext)) { Connect-AzAccount | Out-Null }

if ($InstanceName) {
    $instances = @(Get-AzSqlInstance -ResourceGroupName $ResourceGroupName -Name $InstanceName)
} else {
    $instances = @(Get-AzSqlInstance -ResourceGroupName $ResourceGroupName)
}

$report = foreach ($instance in $instances) {
    $databases = Get-AzSqlInstanceDatabase -ResourceGroupName $ResourceGroupName -InstanceName $instance.ManagedInstanceName
    foreach ($db in $databases) {
        $policy = Get-AzSqlInstanceDatabaseBackupShortTermRetentionPolicy `
            -ResourceGroupName $ResourceGroupName `
            -InstanceName $instance.ManagedInstanceName `
            -DatabaseName $db.Name
        [pscustomobject]@{
            Instance      = $instance.ManagedInstanceName
            VCores        = $instance.VCores
            StorageGB     = $instance.StorageSizeInGB
            Database      = $db.Name
            Status        = $db.Status
            RetentionDays = $policy.RetentionDays
        }
    }
}

$report | Sort-Object Instance, Database | Format-Table -AutoSize
Write-Output "Databases reported: $(@($report).Count)"
