param(
    [ValidateRange(1, 65535)][int]$Port = 34873,
    [switch]$ProjectOnly
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'tools/ScriptLayout.ps1')
$landmarkAsset = Join-Path $PSScriptRoot 'assets/FarmLandmarks.rbxm'
if (-not (Test-Path -LiteralPath $landmarkAsset -PathType Leaf)) {
    throw 'Farm Landmarks asset is missing. Run Build.ps1 to rebuild the place and refresh the mapped landmark asset.'
}

function SyncNode([string]$class) {
    [ordered]@{ '$className' = $class; '$ignoreUnknownInstances' = $true }
}

$tree = SyncNode 'DataModel'
$tree.ReplicatedStorage = SyncNode 'ReplicatedStorage'
$tree.ReplicatedStorage.Mining = SyncNode 'Folder'
$tree.ServerScriptService = SyncNode 'ServerScriptService'
$tree.Workspace = SyncNode 'Workspace'
$tree.Workspace.MiningValley = SyncNode 'Model'
# Keep static landmark placement in the Rojo sync tree as well as the baked place.
$tree.Workspace.MiningValley['Farm Landmarks'] = @{ '$path' = '../assets/FarmLandmarks.rbxm' }
$tree.ServerStorage = SyncNode 'ServerStorage'
$tree.ServerStorage['Santa and sleigh'] = @{ '$path' = '../assets/SantaScene.rbxmx' }
$tree.ServerStorage['JinglesTemplate'] = @{ '$path' = '../assets/Jingles.rbxmx' }
$tree.StarterPlayer = SyncNode 'StarterPlayer'
$tree.StarterPlayer['$properties'] = @{ CharacterMaxSlopeAngle = 70 }
$tree.StarterPlayer.StarterPlayerScripts = SyncNode 'StarterPlayerScripts'
$groups = @{
    Shared = $tree.ReplicatedStorage.Mining
    Server = $tree.ServerScriptService
    Client = $tree.StarterPlayer.StarterPlayerScripts
}
foreach ($entry in Get-MiningValleyScripts) {
    $groups[$entry.Group].Add($entry.Name, [ordered]@{
        '$path' = '../' + $entry.Path
        '$ignoreUnknownInstances' = $true
    })
}

$project = [ordered]@{
    name = 'Farm the Land scripts'
    serveAddress = '127.0.0.1'
    servePort = $Port
    servePlaceIds = @(0, 120676807868782)
    emitLegacyScripts = $true
    tree = $tree
}
$toolsDir = Join-Path $PSScriptRoot '.tools'
[void][IO.Directory]::CreateDirectory($toolsDir)
$projectPath = Join-Path $toolsDir 'farm-the-land.project.json'
[IO.File]::WriteAllText($projectPath, ($project | ConvertTo-Json -Depth 10))
if ($ProjectOnly) {
    Write-Output 'Farm Landmarks are mapped from assets/FarmLandmarks.rbxm.'
    Write-Output $projectPath
    return
}

$rojo = (Get-Command rojo -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
if (-not $rojo) {
    $rojo = @('rojo/rojo.exe', 'rojo-7.7.1/rojo.exe') |
        ForEach-Object { Join-Path $toolsDir $_ } |
        Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } |
        Select-Object -First 1
}
if (-not $rojo) {
    throw 'Rojo CLI is missing. Run rokit install from this repository or install the pinned Rojo version on PATH. See docs/DEVELOPMENT.md.'
}

function Get-PortListener {
    Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue |
        Select-Object -First 1
}

function Stop-PortListenerError($listener) {
    $ownerProcessId = $listener.OwningProcess
    $process = Get-CimInstance Win32_Process -Filter "ProcessId = $ownerProcessId" -ErrorAction SilentlyContinue
    $name = if ($process) { $process.Name } else { 'unknown process' }
    $commandLine = if ($process) { $process.CommandLine } else { '' }
    $detail = if ($commandLine) { "`nCommand: $commandLine" } else { '' }
    throw "Port $Port is already in use by $name (PID $ownerProcessId).$detail`nTo stop it and retry, run: Stop-Process -Id $ownerProcessId -Force"
}

$listener = Get-PortListener
if ($listener) { Stop-PortListenerError $listener }

& $rojo serve $projectPath --port $Port
$exitCode = $LASTEXITCODE
if ($exitCode -ne 0) {
    # A process may have taken the port after the preflight check. Give the same
    # actionable PID-specific command when Rojo reports that bind failure.
    $listener = Get-PortListener
    if ($listener) { Stop-PortListenerError $listener }
}
exit $exitCode
