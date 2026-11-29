$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$source=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/EventTravel.lua')
foreach($name in @('Config','Profiles','Positions')) { $module=@{Config='EventConfig';Profiles='ProfileStore';Positions='PlayerPosition'}[$name];$source=$source.Replace("local $name=require(script.Parent.$module)",'') }
$source=$source.Replace('local Seasons=require(script.Parent.SeasonalService)',"local Seasons={Open=function()return SeasonOpen~=false end,Forest=function()end,Message=function()return 'The Halloween event has not opened yet.' end}")
$source=$source.Replace(';;','')
$source=$source.Replace('require(game.ReplicatedStorage.Mining.Rules)','OrbRules').Replace('require(script.Parent.DrinkTools)','Drinks')
$source=$source.Replace('require(script.Parent.MiningController).Stop(player)','Controller.Stop(player)')
$source=$source.Replace('local Progression=require(game.ReplicatedStorage.Mining.Progression);local Access=require(game.ReplicatedStorage.Mining.AccessRules)','')
$access=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/AccessRules.lua')).Replace('local Config=require(script.Parent.Config)','local Config={MinersLevel=10}')
$route=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/TutorialRoute.lua')
$trail=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/TutorialTrail.lua')
$bundle=(Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'EventTravelHarness.lua'))+"
local Progression={PlayerLevel=function(p)return p:GetAttribute('TestLevel') or 3 end}
local Access=(function()
"+$access+"
end)()
local Route=(function()
"+$route+"
end)()
local Trail=(function()
"+$trail+"
end)()
local Service=(function()
"+$source+"
end)()
"+(Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'EventTravelAssertions.lua'))+"`n"+(Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'GuidanceRulesAssertions.lua'))
$target=Join-Path $root '.tools/EventTravelTests.lua';[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Event travel checks failed'}
