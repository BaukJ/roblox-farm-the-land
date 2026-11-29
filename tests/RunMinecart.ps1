$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'tools/ScriptLayout.ps1')
$config=Get-Content -Raw -Encoding UTF8 (Get-GameSourcePath 'Config.lua')
$cart=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/MinecartRules.lua')) -replace 'local Config=require\(script.Parent.Config\)',''
$test=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'tests/MinecartAssertions.lua')
$bundle="local typeof=type;local Color3={fromRGB=function(...)return {...}end,fromHSV=function(...)return {...}end}`nlocal Config=(function()`n"+$config+"`nend)()`nlocal Cart=(function()`n"+$cart+"`nend)()`n"+$test
$target=Join-Path $root '.tools/MinecartTests.lua'
[IO.File]::WriteAllText($target,$bundle,[Text.UTF8Encoding]::new($false))
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Minecart tests failed'}
