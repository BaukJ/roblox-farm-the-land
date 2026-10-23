$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
function EscapeXml([string]$text) { [System.Security.SecurityElement]::Escape($text) }
function Item([string]$class, [string]$name, [string]$properties = '', [string]$children = '') {
    '<Item class="' + $class + '"><Properties><string name="Name">' + (EscapeXml $name) + '</string>' + $properties + '</Properties>' + $children + '</Item>'
}
function ScriptItem([string]$class, [string]$name, [string]$file) {
    Item $class $name ('<ProtectedString name="Source">' + (EscapeXml (Get-Content -Raw -LiteralPath (Join-Path $root $file))) + '</ProtectedString>')
}
function Vector([string]$name, $x, $y, $z) { '<Vector3 name="' + $name + '"><X>' + $x + '</X><Y>' + $y + '</Y><Z>' + $z + '</Z></Vector3>' }
function Frame($x, $y, $z) { '<CoordinateFrame name="CFrame"><X>' + $x + '</X><Y>' + $y + '</Y><Z>' + $z + '</Z><R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22></CoordinateFrame>' }
$sharedNames = @('Config','Progression','Rules','UI','BagModel','MinerPreview','NumberFormat','Audio')
$shared = ''
$server = ''
$clients = ''
foreach ($file in Get-ChildItem (Join-Path $root 'src') -Filter '*.lua' | Sort-Object Name) {
    $name = $file.Name -replace '\.lua$',''
    if ($sharedNames -contains $name) { $shared += ScriptItem 'ModuleScript' $name ('src/' + $file.Name) }
    elseif ($name.EndsWith('.client')) { $clients += ScriptItem 'LocalScript' ($name -replace '\.client$','') ('src/' + $file.Name) }
    elseif ($name.EndsWith('.server')) { $server += ScriptItem 'Script' ($name -replace '\.server$','') ('src/' + $file.Name) }
    else { $server += ScriptItem 'ModuleScript' $name ('src/' + $file.Name) }
}
$remotes = ''
foreach ($remote in @('Feedback','ShopRequest','MiningRequest','MiningCycle','GameRequest','SprintRequest','MinerBuildStatus')) { $remotes += Item 'RemoteEvent' $remote }
$mining = Item 'Folder' 'Mining' '' ($shared + $remotes)
$handle = Item 'Part' 'Handle' ((Vector 'size' 0.35 3 0.35) + (Frame 0 4 0) + '<bool name="CanCollide">false</bool><bool name="Massless">true</bool><Color3 name="Color"><R>0.4</R><G>0.24</G><B>0.12</B></Color3>')
$head = Item 'Part' 'PickHead' ((Vector 'size' 0.45 0.4 2.6) + (Frame 0 5.25 0) + '<bool name="CanCollide">false</bool><bool name="Massless">true</bool><Color3 name="Color"><R>0.63</R><G>0.43</G><B>0.22</B></Color3>')
# Explicit references connect the two unanchored tool parts.
$handle = $handle.Replace('<Item class="Part">', '<Item class="Part" referent="Handle">')
$head = $head.Replace('<Item class="Part">', '<Item class="Part" referent="Head">')
$weld = Item 'WeldConstraint' 'PickaxeWeld' '<Ref name="Part0">Handle</Ref><Ref name="Part1">Head</Ref>'
$tool = Item 'Tool' 'Wooden Pickaxe' '<bool name="CanBeDropped">false</bool><string name="ToolTip">Tier 1 - mines Clay. Approach a wall and hold E.</string>' ($handle + $head + $weld)
$tool = $tool.Replace('<string name="Name">Wooden Pickaxe</string>', '<string name="Name">PickaxeTemplate</string>')
$xml = '<roblox version="4"><External>null</External><External>nil</External>' + (Item 'Workspace' 'Workspace') + (Item 'ReplicatedStorage' 'ReplicatedStorage' '' $mining) + (Item 'ServerScriptService' 'ServerScriptService' '' $server) + (Item 'ServerStorage' 'ServerStorage' '' $tool) + (Item 'StarterPlayer' 'StarterPlayer' '' (Item 'StarterPlayerScripts' 'StarterPlayerScripts' '' $clients)) + '</roblox>'
[System.IO.File]::WriteAllText((Join-Path $root 'MiningValley-Shop.rbxlx'), $xml)
Write-Output 'Built MiningValley-Shop.rbxlx'
