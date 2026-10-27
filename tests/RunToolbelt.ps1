$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$source=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/ToolbeltRules.lua')
$bundle="local typeof=type`nlocal Belt=(function()`n"+$source+"`nend)()`n"+(Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'ToolbeltAssertions.lua'))
$target=Join-Path $root '.tools/ToolbeltTests.lua'
[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Toolbelt tests failed'}
