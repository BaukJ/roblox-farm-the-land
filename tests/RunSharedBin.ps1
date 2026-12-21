$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'tools/ScriptLayout.ps1')
function Source($name) {
 $s=Get-Content -Raw -Encoding UTF8 (Get-GameSourcePath "$name.lua")
 $s=$s.Replace('require(game.ReplicatedStorage.Mining.Rules)','Rules')
 $s=$s.Replace('Config.Features.Crops and require(script.Parent.FarmCatalog)','Config.Features.Crops and FarmCatalog')
 return ($s -replace 'local (Config|Rules|Progression|Bin|Items|Mining|Chests|Shop)\s*=\s*require\([^\r\n]+\)\r?\n','')
}
$harness=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'tests/XPProfileHarness.lua')).Split([string[]]@('local function run(Codec,Items)'),[StringSplitOptions]::None)[0]
$bundle='local workspace={GetServerTimeNow=function()return 100 end};local typeof=type;local Color3={fromRGB=function(...)return {...}end,fromHSV=function(...)return {...}end}'
foreach($name in @('Config','Rules','Progression','FarmCatalog')) { $bundle+="`nlocal $name=(function()`n"+(Source $name)+"`nend)()" }
$bundle+="`n"+$harness
$bundle+="`nlocal Mining={Near=function()return true end}`n"
foreach($entry in @(@('Items','BagItems'),@('Chests','DeathChests'),@('Bin','BinItems'),@('Service','SharedBinService'))) {
 $bundle+="`nlocal $($entry[0])=(function()`n"+(Source $entry[1])+"`nend)()"
}
$bundle+="`n"+(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'tests/SharedBinAssertions.lua'))
$target=Join-Path $root '.tools/SharedBinTests.lua';[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Shared bin checks failed'}
