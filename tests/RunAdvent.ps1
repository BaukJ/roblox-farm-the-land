$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'tools/ScriptLayout.ps1')
function Source($name) { (Get-Content -Raw -Encoding UTF8 (Get-GameSourcePath "$name.lua")) -replace 'local \w+\s*=\s*require\([^\r\n]+\)\r?\n','' }
$bundle='local typeof=type;local Color3={fromRGB=function(...)return {...}end,fromHSV=function(...)return {...}end}'
foreach($entry in @(@('Config','Config'),@('Progression','Progression'),@('CommerceRules','CommerceRules'),@('Daily','DailyRewards'),@('Advent','AdventRules'))) {
 $bundle+="`nlocal $($entry[0])=(function()`n"+(Source $entry[1])+"`nend)()`n"
}
$bundle+="`n"+(Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'AdventHarness.lua'))
$source=(Source 'AdventService').Replace('require(script.Parent.CommerceService)','Commerce').Replace('require(script.Parent.DrinkTools)','Drinks').Replace('require(script.Parent.ShopService)','Shop')
$bundle+="`nlocal Service=(function()`n"+$source+"`nend)()`nrun(Service)`n"
$target=Join-Path $root '.tools/AdventTests.lua';[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Advent reward checks failed'}
