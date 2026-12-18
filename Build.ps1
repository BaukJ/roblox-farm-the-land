param([string]$BakeFrom,[switch]$RuntimeWorld)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
. (Join-Path $root 'tools/ScriptLayout.ps1')
function Get-WorldSourcePath([string]$fileName) {
    # World fingerprints use the source module, not the flattened test configuration.
    if ($fileName -eq 'Config.lua') { return (Join-Path $root 'src/Config.lua') }
    Get-GameSourcePath $fileName
}
$worldSources = @('WorldCollision','FirstRoom','EventEntranceStatus','ChristmasWorld','SantaWorld','SharedBinWorld','World','EventEntrance','EventGate','EventForest','MineLayout','PassageFloors','RoomScenery','RoomFinish','CopperHollow','LimestoneQuarry','RockfallRemnants','FlowerScenery','ValleyWalls','CrownIcon','LeaderboardBoard','RoutePlan','VillageDetails','Temple','Config','MountainScenery','VillageArchitecture','MinerModel','WorkshopScenery')
$assetPath = Join-Path $root 'assets/EditableWorld.xml'
$manifestPath = Join-Path $root 'assets/EditableWorld.sources.json'
function Get-SourceHash([string]$path, [string]$newline) {
    $source = [IO.File]::ReadAllText($path).Replace("`r`n", "`n").Replace("`n", $newline)
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($source))).Replace('-', '')
    } finally {
        $sha.Dispose()
    }
}
if ($BakeFrom -and $RuntimeWorld) { throw 'Choose a baked editable world or an explicit runtime-only build.' }
if ($BakeFrom) {
    # Export a local XML place from Studio after running tools/BakeWorld.lua.
    # Keep only scenery, lighting and the overview camera, never runtime/player data.
    [xml]$snapshot = Get-Content -Raw -Encoding UTF8 -LiteralPath $BakeFrom
    foreach ($name in $worldSources) {
        $module = $snapshot.SelectSingleNode("//Item[@class='ModuleScript'][Properties/string[@name='Name']='$name']")
        $source = [IO.File]::ReadAllText((Get-WorldSourcePath "$name.lua"))
        if (-not $module -or $module.SelectSingleNode("Properties/*[@name='Source']").InnerText.Replace("`r`n","`n") -cne $source.Replace("`r`n","`n")) {
            throw "Studio $name source differs from repository source for $name. Synchronize before baking."
        }
    }
    $world = $snapshot.SelectSingleNode("/roblox/Item[@class='Workspace']")
    $map = $world.SelectSingleNode("Item[Properties/string[@name='Name']='MiningValley']")
    if (-not $map -or $map.SelectNodes("Item[Properties/string[@name='Name']='ExplorationRooms']/Item").Count -ne 11) { throw 'Bake must contain the complete eleven-room map.' }
    if ($world.SelectSingleNode("Properties/bool[@name='StreamingEnabled']").InnerText -ne 'true') { throw 'Bake must enable streaming.' }
    foreach ($child in @($world.SelectNodes('Item'))) {
        if ($child -ne $map -and $child.GetAttribute('class') -ne 'Camera') { [void]$world.RemoveChild($child) }
    }
    $lighting = $snapshot.SelectSingleNode("/roblox/Item[@class='Lighting']")
    if (-not $lighting) { throw 'Bake is missing Lighting.' }
    [void][IO.Directory]::CreateDirectory((Join-Path $root 'assets'))
    [IO.File]::WriteAllText($assetPath, '<roblox version="4">' + $world.OuterXml + $lighting.OuterXml + $snapshot.roblox.SharedStrings.OuterXml + '</roblox>')
    $hashes = [ordered]@{}
    foreach ($name in $worldSources) { $hashes[$name] = (Get-SourceHash (Get-GameSourcePath "$name.lua") "`n") }
    [IO.File]::WriteAllText($manifestPath, ($hashes | ConvertTo-Json))
}
if ($RuntimeWorld) {
    # Explicit temporary build while the Studio scenery bake is pending.
    $worldXml = '<Item class="Workspace"><Properties><string name="Name">Workspace</string><bool name="StreamingEnabled">true</bool><token name="ModelStreamingBehavior">1</token><int name="StreamingMinRadius">64</int><int name="StreamingTargetRadius">512</int><token name="StreamingIntegrityMode">3</token></Properties></Item>'
} elseif (-not $BakeFrom) {
$lune = (Get-Command lune -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
if (-not $lune) { $lune = Join-Path $root '.tools/lune/lune.exe' }
Push-Location $root
try {
    [void][IO.Directory]::CreateDirectory((Join-Path $root '.tools'))
    & $lune run tools/BakeFarmMarket.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm market bake failed.' }
} finally { Pop-Location }
[xml]$editable = Get-Content -Raw -Encoding UTF8 (Join-Path $root '.tools/FarmMarketWorld.xml')
$worldXml = (($editable.roblox.Item | ForEach-Object { $_.OuterXml }) -join '') + $editable.roblox.SharedStrings.OuterXml
} else {
if (-not (Test-Path $assetPath)) { throw 'Editable world missing. Run tools/BakeWorld.lua in Studio edit mode, save an XML place, then Build.ps1 -BakeFrom that-file.rbxlx. Use -RuntimeWorld only for a deliberate runtime-only build while the bake is pending.' }
$hashes = Get-Content -Raw $manifestPath | ConvertFrom-Json
foreach ($name in $worldSources) {
    $path = Get-WorldSourcePath "$name.lua"
    $expected = $hashes.$name
    if ($expected -ne (Get-SourceHash $path "`n") -and
        $expected -ne (Get-SourceHash $path "`r`n") -and
        $expected -ne (Get-FileHash $path -Algorithm SHA256).Hash) {
        throw "Editable world is stale after changing $name. Rebake in Studio before building."
    }
}
[xml]$editable = Get-Content -Raw -Encoding UTF8 $assetPath
$worldXml = (($editable.roblox.Item | ForEach-Object { $_.OuterXml }) -join '') + $editable.roblox.SharedStrings.OuterXml
}
function EscapeXml([string]$text) { [System.Security.SecurityElement]::Escape($text) }
function Item([string]$class, [string]$name, [string]$properties = '', [string]$children = '') {
    '<Item class="' + $class + '"><Properties><string name="Name">' + (EscapeXml $name) + '</string>' + $properties + '</Properties>' + $children + '</Item>'
}
function ScriptItem([string]$class, [string]$name, [string]$file) {
    Item $class $name ('<ProtectedString name="Source">' + (EscapeXml (Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $root $file))) + '</ProtectedString>')
}
function Vector([string]$name, $x, $y, $z) { '<Vector3 name="' + $name + '"><X>' + $x + '</X><Y>' + $y + '</Y><Z>' + $z + '</Z></Vector3>' }
function Frame($x, $y, $z) { '<CoordinateFrame name="CFrame"><X>' + $x + '</X><Y>' + $y + '</Y><Z>' + $z + '</Z><R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22></CoordinateFrame>' }
. (Join-Path $root 'tools/ScriptLayout.ps1')
$shared = ''
$server = ''
$clients = ''
foreach ($entry in Get-MiningValleyScripts) {
    $itemXml = ScriptItem $entry.Class $entry.Name $entry.Path
    switch ($entry.Group) {
        Shared { $shared += $itemXml }
        Server { $server += $itemXml }
        Client { $clients += $itemXml }
    }
}
$remotes = ''
foreach ($remote in @('Feedback','ShopRequest','MiningRequest','MiningCycle','GameRequest','SprintRequest','MinerBuildStatus','MerchantRequest','MerchantDialogue')) { $remotes += Item 'RemoteEvent' $remote }
$mining = Item 'Folder' 'Mining' '' ($shared + $remotes)
$handle = Item 'Part' 'Handle' ((Vector 'size' 0.35 3 0.35) + (Frame 0 4 0) + '<bool name="CanCollide">false</bool><bool name="Massless">true</bool><Color3 name="Color"><R>0.4</R><G>0.24</G><B>0.12</B></Color3>')
$head = Item 'Part' 'PickHead' ((Vector 'size' 0.45 0.4 2.6) + (Frame 0 5.25 0) + '<bool name="CanCollide">false</bool><bool name="Massless">true</bool><Color3 name="Color"><R>0.63</R><G>0.43</G><B>0.22</B></Color3>')
# Explicit references connect the two unanchored tool parts.
$handle = $handle.Replace('<Item class="Part">', '<Item class="Part" referent="Handle">')
$head = $head.Replace('<Item class="Part">', '<Item class="Part" referent="Head">')
$weld = Item 'WeldConstraint' 'PickaxeWeld' '<Ref name="Part0">Handle</Ref><Ref name="Part1">Head</Ref>'
$tool = Item 'Tool' 'Wooden Pickaxe' '<bool name="CanBeDropped">false</bool><string name="ToolTip">Tier 1 - mines Clay. Approach a wall and hold E.</string>' ($handle + $head + $weld)
$tool = $tool.Replace('<string name="Name">Wooden Pickaxe</string>', '<string name="Name">PickaxeTemplate</string>')
# Embed inspected stock geometry; regeneration never calls InsertService.
[xml]$mountainAsset=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'assets/AlpineMountains.rbxmx')
$mountainRefs=@{}
foreach($node in $mountainAsset.SelectNodes('//Item')) {
 $oldRef=$node.GetAttribute('referent');$mountainRefs[$oldRef]='Alpine_'+$oldRef
 $node.SetAttribute('referent',$mountainRefs[$oldRef])
}
foreach($node in $mountainAsset.SelectNodes('//Ref')) { if($mountainRefs.ContainsKey($node.InnerText)) { $node.InnerText=$mountainRefs[$node.InnerText] } }
[xml]$mergedWorld='<roblox>'+$worldXml+'</roblox>'
$shared=$mergedWorld.roblox.SelectSingleNode('SharedStrings')
if(-not $shared) { $shared=$mergedWorld.CreateElement('SharedStrings');[void]$mergedWorld.roblox.AppendChild($shared) }
foreach($entry in $mountainAsset.SelectNodes('/roblox/SharedStrings/SharedString')) {
 if(-not $shared.SelectSingleNode("SharedString[@md5='"+$entry.GetAttribute('md5')+"']")) { [void]$shared.AppendChild($mergedWorld.ImportNode($entry,$true)) }
}
$worldXml=($mergedWorld.roblox.ChildNodes | ForEach-Object {$_.OuterXml}) -join ''
$mountainTemplate=$mountainAsset.SelectSingleNode('/roblox/Item').OuterXml
# Seasonal scenery is cloned from ServerStorage at runtime. Include the same
# template that Rojo maps, so local builds also have Santa and his sleigh.
[xml]$santaAsset=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'assets/SantaScene.rbxmx')
$santaRefs=@{}
foreach($node in $santaAsset.SelectNodes('//Item')) {
 $oldRef=$node.GetAttribute('referent');$santaRefs[$oldRef]='Santa_'+$oldRef
 $node.SetAttribute('referent',$santaRefs[$oldRef])
}
foreach($node in $santaAsset.SelectNodes('//Ref')) { if($santaRefs.ContainsKey($node.InnerText)) { $node.InnerText=$santaRefs[$node.InnerText] } }
foreach($entry in $santaAsset.SelectNodes('/roblox/SharedStrings/SharedString')) {
 if(-not $shared.SelectSingleNode("SharedString[@md5='"+$entry.GetAttribute('md5')+"']")) { [void]$shared.AppendChild($mergedWorld.ImportNode($entry,$true)) }
}
$santaTemplate=$santaAsset.SelectSingleNode('/roblox/Item').OuterXml
[xml]$jinglesAsset=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'assets/Jingles.rbxmx')
$jinglesRefs=@{}
foreach($node in $jinglesAsset.SelectNodes('//Item')) {
 $oldRef=$node.GetAttribute('referent');$jinglesRefs[$oldRef]='Jingles_'+$oldRef
 $node.SetAttribute('referent',$jinglesRefs[$oldRef])
}
foreach($node in $jinglesAsset.SelectNodes('//Ref')) { if($jinglesRefs.ContainsKey($node.InnerText)) { $node.InnerText=$jinglesRefs[$node.InnerText] } }
foreach($entry in $jinglesAsset.SelectNodes('/roblox/SharedStrings/SharedString')) {
 if(-not $shared.SelectSingleNode("SharedString[@md5='"+$entry.GetAttribute('md5')+"']")) { [void]$shared.AppendChild($mergedWorld.ImportNode($entry,$true)) }
}
$jinglesTemplate=$jinglesAsset.SelectSingleNode('/roblox/Item').OuterXml
$worldXml=($mergedWorld.roblox.ChildNodes | ForEach-Object {$_.OuterXml}) -join ''
$xml = '<roblox version="4"><External>null</External><External>nil</External>' + $worldXml + (Item 'ReplicatedStorage' 'ReplicatedStorage' '' $mining) + (Item 'ServerScriptService' 'ServerScriptService' '' $server) + (Item 'ServerStorage' 'ServerStorage' '' ($tool+$mountainTemplate+$santaTemplate+$jinglesTemplate)) + (Item 'StarterPlayer' 'StarterPlayer' '<float name="CharacterMaxSlopeAngle">70</float>' (Item 'StarterPlayerScripts' 'StarterPlayerScripts' '' $clients)) + '</roblox>'
[System.IO.File]::WriteAllText((Join-Path $root 'FarmTheLand.rbxlx'), $xml)
Write-Output 'Built FarmTheLand.rbxlx'
if (-not $BakeFrom -and -not $RuntimeWorld) {
    Push-Location $root
    try {
        & $lune run tools/RefreshFarmLandmarkAsset.luau
        if ($LASTEXITCODE -ne 0) { throw 'Could not refresh the Rojo-mapped Farm Landmarks asset.' }
    } finally { Pop-Location }
}
