$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'tools/ScriptLayout.ps1')
$config=Get-Content -Raw -Encoding UTF8 (Get-GameSourcePath 'Config.lua')
$rules=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/Rules.lua')).Replace('local Config=require(script.Parent.Config)','')
$source=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/ToolbeltRules.lua')
$source=$source.Replace('local Rules=require(script.Parent.Rules)','').Replace('local Config=require(script.Parent.Config)','')
$bundle='local Color3={fromRGB=function(...) return {...} end,fromHSV=function(...) return {...} end}'+"`nlocal typeof=type`nlocal Config=(function()`n"+$config+"`nend)()`nlocal Rules=(function()`n"+$rules+"`nend)()`nlocal Belt=(function()`n"+$source+"`nend)()`n"+(Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'ToolbeltAssertions.lua'))
$service=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/ToolbeltService.lua')).Replace('local Rules=require(game.ReplicatedStorage.Mining.ToolbeltRules)','local Rules=Belt')
$bundle+="`nlocal Service=(function()`n"+$service+"`nend)()`n"+@'
attrs.ProfileReady=false
p.SetAttribute=function(_,key,value) attrs[key]=value end
local before=attrs.ToolbeltSlots
Service.Update(p);assert(attrs.ToolbeltSlots==before)
attrs.ProfileReady=true;attrs.SpannerUses=3
attrs.ToolbeltSlots="SpannerUses,,,,,,,,,"
Service.Update(p);assert(Belt.Decode(attrs.ToolbeltSlots)[1]=="SpannerUses","Actual service updates ready profiles")
local requested=Belt.Decode(attrs.ToolbeltSlots);requested[1],requested[10]=requested[10],requested[1]
assert(Service.Edit(p,requested) and Belt.Decode(attrs.ToolbeltSlots)[10]=="SpannerUses","Actual service accepts wrench edits")
attrs.ProfileReady=false;assert(not Service.Edit(p,requested))
print("PASS actual toolbelt service ready/unready update and wrench edits")
'@
$target=Join-Path $root '.tools/ToolbeltTests.lua'
[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Toolbelt tests failed'}
