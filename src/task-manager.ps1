param(
    [Parameter(ParameterSetName="Add")]
    [switch]$Add,
    [Parameter(ParameterSetName="List")]
    [switch]$List,
    [Parameter(ParameterSetName="Complete")]
    [switch]$Complete,
    [Parameter(ParameterSetName="Delete")]
    [switch]$Delete,
    [Parameter(ParameterSetName="Stats")]
    [switch]$Stats,

    [string]$Title = "",
    [string]$Description = "",
    [string]$Priority = "Medium",
    [string]$Category = "",
    [long]$Id = 0,
    [string]$Status = "",
    [string]$FilterPriority = ""
)

$ErrorActionPreference = "Stop"

Import-Module "$PSScriptRoot\TaskManager.psm1" -Force

$Version = "1.0.0"

switch ($true) {
    $Add {
        if (-not $Title) {
            Write-Host "Title is required" -ForegroundColor Red
            exit 1
        }
        Add-Task -Title $Title -Description $Description -Priority $Priority -Category $Category
    }
    $List {
        Get-TaskList -Status $Status -Priority $FilterPriority
    }
    $Complete {
        if (-not $Id) {
            Write-Host "Id is required" -ForegroundColor Red
            exit 1
        }
        Complete-Task -Id $Id
    }
    $Delete {
        if (-not $Id) {
            Write-Host "Id is required" -ForegroundColor Red
            exit 1
        }
        Remove-Task -Id $Id
    }
    $Stats {
        Get-Statistics
    }
    default {
        Write-Host "Task Manager v$Version"
        Write-Host "Usage: task-manager -<Add|List|Complete|Delete|Stats> [options]"
    }
}