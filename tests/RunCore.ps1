$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$prefix='local Color3={fromRGB=function(...) return {...} end,fromHSV=function(...) return {...} end}'
$config=Get-Content -Raw (Join-Path $root 'src/Config.lua')
$rules=(Get-Content -Raw (Join-Path $root 'src/Rules.lua')) -replace 'local Config=require\(script.Parent.Config\)',''
$test=Get-Content -Raw (Join-Path $root 'tests/PureRules.lua')
$bundle=$prefix+"`nlocal Config=(function()`n"+$config+"`nend)()`nlocal Rules=(function()`n"+$rules+"`nend)()`n"+$test
$target=Join-Path $root '.tools/CoreTests.lua'
[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Core tests failed'}
foreach($file in Get-ChildItem (Join-Path $root 'src') -Filter '*.lua') {
 & (Join-Path $root '.tools/luau/luau-compile.exe') --null $file.FullName
 if($LASTEXITCODE -ne 0){throw "Luau compile failed: $($file.Name)"}
}
'PASS: all Luau source compiles'
