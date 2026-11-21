$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$harness=Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'OnboardingAssertions.lua')
$source=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/OnboardingAnalytics.lua')) -replace 'local (Config|Profiles|Run|Analytics)=[^\r\n]+\r?\n',''
$target=Join-Path $root '.tools/OnboardingTests.lua'
[IO.File]::WriteAllText($target,$harness+"`nlocal Service=(function()`n"+$source+"`nend)()`nrun(Service)")
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Onboarding analytics tests failed'}
