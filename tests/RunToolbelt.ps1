$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$config=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/Config.lua')
$rules=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/Rules.lua')).Replace('local Config=require(script.Parent.Config)','')
$source=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/ToolbeltRules.lua')
$source=$source.Replace('local Rules=require(script.Parent.Rules)','')
$bundle='local Color3={fromRGB=function(...) return {...} end,fromHSV=function(...) return {...} end}'+"`nlocal typeof=type`nlocal Config=(function()`n"+$config+"`nend)()`nlocal Rules=(function()`n"+$rules+"`nend)()`nlocal Belt=(function()`n"+$source+"`nend)()`n"+(Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'ToolbeltAssertions.lua'))
$target=Join-Path $root '.tools/ToolbeltTests.lua'
[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Toolbelt tests failed'}
