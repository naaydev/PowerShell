$script:DataDir = Join-Path $env:USERPROFILE ".task_manager"
$script:TasksFile = Join-Path $script:DataDir "tasks.json"

function Initialize-DataFile {
    if (-not (Test-Path $script:DataDir)) {
        New-Item -ItemType Directory -Path $script:DataDir -Force | Out-Null
    }
    if (-not (Test-Path $script:TasksFile)) {
        @{
            tasks = @()
            categories = @()
        } | ConvertTo-Json | Set-Content $script:TasksFile
    }
}

function Get-Tasks {
    Initialize-DataFile
    $data = Get-Content $script:TasksFile -Raw | ConvertFrom-Json
    return $data.tasks
}

function Set-Tasks {
    param([array]$Tasks)
    Initialize-DataFile
    $data = @{
        tasks = $Tasks
        categories = @()
    }
    $data | ConvertTo-Json -Depth 10 | Set-Content $script:TasksFile
}

function Add-Task {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Title,
        [string]$Description = "",
        [ValidateSet("Low", "Medium", "High")]
        [string]$Priority = "Medium",
        [string]$Category = ""
    )
    Initialize-DataFile

    $tasks = @(Get-Tasks)
    $task = @{
        id = [DateTimeOffset]::Now.ToUnixTimeMilliseconds()
        title = $Title
        description = $Description
        priority = $Priority
        status = "Pending"
        category = $Category
        tags = @()
        createdAt = (Get-Date).ToString("o")
        completedAt = $null
    }
    $tasks += $task
    Set-Tasks -Tasks $tasks
    Write-Host "✓ Task created: $Title" -ForegroundColor Green
    return $task
}

function Get-TaskList {
    param(
        [string]$Status = "",
        [string]$Priority = ""
    )
    Initialize-DataFile
    $tasks = Get-Tasks

    if ($Status) {
        $tasks = $tasks | Where-Object { $_.status -eq $Status }
    }
    if ($Priority) {
        $tasks = $tasks | Where-Object { $_.priority -eq $Priority }
    }

    if ($tasks.Count -eq 0) {
        Write-Host "No tasks found." -ForegroundColor Yellow
        return
    }

    foreach ($task in $tasks) {
        $mark = if ($task.status -eq "Completed") { "✓" } else { "○" }
        $color = if ($task.status -eq "Completed") { "Gray" }
        elseif ($task.priority -eq "High") { "Red" }
        else { "White" }

        Write-Host "$mark [$($task.priority)] $($task.title) - $($task.description)" -ForegroundColor $color
    }
}

function Complete-Task {
    param(
        [Parameter(Mandatory=$true)]
        [long]$Id
    )
    Initialize-DataFile
    $tasks = Get-Tasks
    $task = $tasks | Where-Object { $_.id -eq $Id }

    if ($task) {
        $task.status = "Completed"
        $task.completedAt = (Get-Date).ToString("o")
        Set-Tasks -Tasks $tasks
        Write-Host "✓ Task $Id completed!" -ForegroundColor Green
        return $true
    }
    Write-Host "✗ Task $Id not found!" -ForegroundColor Red
    return $false
}

function Remove-Task {
    param(
        [Parameter(Mandatory=$true)]
        [long]$Id
    )
    Initialize-DataFile
    $tasks = Get-Tasks
    $tasks = $tasks | Where-Object { $_.id -ne $Id }

    if ($tasks.Count -lt (Get-Tasks).Count) {
        Set-Tasks -Tasks $tasks
        Write-Host "✓ Task $Id deleted!" -ForegroundColor Red
        return $true
    }
    Write-Host "✗ Task $Id not found!" -ForegroundColor Red
    return $false
}

function Get-Statistics {
    Initialize-DataFile
    $tasks = Get-Tasks

    $stats = @{
        Total = $tasks.Count
        Pending = ($tasks | Where-Object { $_.status -eq "Pending" }).Count
        Completed = ($tasks | Where-Object { $_.status -eq "Completed" }).Count
        HighPriority = ($tasks | Where-Object { $_.priority -eq "High" }).Count
    }

    Write-Host ""
    Write-Host "Task Statistics" -ForegroundColor Cyan
    Write-Host "Total:     $($stats.Total)"
    Write-Host "Pending:   $($stats.Pending)"
    Write-Host "Completed: $($stats.Completed)"
    Write-Host "High Pri:  $($stats.HighPriority)"
    Write-Host ""
}

Export-ModuleMember -Function Add-Task, Get-TaskList, Complete-Task, Remove-Task, Get-Statistics