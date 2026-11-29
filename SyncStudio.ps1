param([switch]$ProjectOnly)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'tools/ScriptLayout.ps1')

function SyncNode([string]$class) {
    [ordered]@{ '$className' = $class; '$ignoreUnknownInstances' = $true }
}

$tree = SyncNode 'DataModel'
$tree.ReplicatedStorage = SyncNode 'ReplicatedStorage'
$tree.ReplicatedStorage.Mining = SyncNode 'Folder'
$tree.ServerScriptService = SyncNode 'ServerScriptService'
$tree.Workspace = SyncNode 'Workspace'
$tree.Workspace.MiningValley = SyncNode 'Model'
$tree.Workspace.MiningValley['Farm Landmarks'] = @{ '$path' = '../assets/FarmLandmarks.rbxm' }
$tree.ServerStorage = SyncNode 'ServerStorage'
$tree.ServerStorage['Santa and sleigh'] = @{ '$path' = '../assets/SantaScene.rbxmx' }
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
    servePort = 34873
    servePlaceIds = @(0, 120676807868782)
    emitLegacyScripts = $true
    tree = $tree
}
$toolsDir = Join-Path $PSScriptRoot '.tools'
[void][IO.Directory]::CreateDirectory($toolsDir)
$projectPath = Join-Path $toolsDir 'farm-the-land.project.json'
[IO.File]::WriteAllText($projectPath, ($project | ConvertTo-Json -Depth 10))
if ($ProjectOnly) {
    Write-Output $projectPath
    return
}

$rojo = (Get-Command rojo -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
if (-not $rojo) {
    $localRojo = Join-Path $toolsDir 'rojo/rojo.exe'
    if (Test-Path -LiteralPath $localRojo -PathType Leaf) { $rojo = $localRojo }
}
if (-not $rojo) {
    throw 'Rojo CLI is missing. Run rokit install from this repository or install the pinned Rojo version on PATH. See docs/DEVELOPMENT.md.'
}
& $rojo serve $projectPath
exit $LASTEXITCODE
