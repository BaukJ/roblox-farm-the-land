$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$source=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/EventTravel.lua')
foreach($name in @('Config','Profiles','Positions')) { $module=@{Config='EventConfig';Profiles='ProfileStore';Positions='PlayerPosition'}[$name];$source=$source.Replace("local $name=require(script.Parent.$module)",'') }
$source=$source.Replace(';;','')
$source=$source.Replace('require(game.ReplicatedStorage.Mining.Rules)','OrbRules').Replace('require(script.Parent.DrinkTools)','Drinks')
$source=$source.Replace('require(script.Parent.MiningController).Stop(player)','Controller.Stop(player)')
$bundle=(Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'EventTravelHarness.lua'))+"
local Service=(function()
"+$source+"
end)()
"+(Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'EventTravelAssertions.lua'))
$target=Join-Path $root '.tools/EventTravelTests.lua';[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Event travel checks failed'}
