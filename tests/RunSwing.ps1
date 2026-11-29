$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$source=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/SwingTiming.lua')
$bundle="local typeof=type`nlocal Timing=(function()`n"+$source+"`nend)()`n"+(Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'SwingTimingAssertions.lua'))
$target=Join-Path $root '.tools/SwingTimingTests.lua'
[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Mining swing timing tests failed'}
