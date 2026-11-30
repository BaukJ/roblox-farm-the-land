$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'tools/ScriptLayout.ps1')
$bundle='local typeof=type;local Color3={fromRGB=function(...)return {...}end,fromHSV=function(...)return {...}end}'
foreach($name in @('Config','Rules','Progression','NumberFormat')) {
 $source=(Get-Content -Raw -Encoding UTF8 (Get-GameSourcePath ($name+'.lua'))) -replace 'local Config\s*=\s*require\([^\r\n]+\)\r?\n',''
 $bundle+="`nlocal $name=(function()`n"+$source+"`nend)()`n"
}
$harness=(Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'XPProfileHarness.lua')).Split([string[]]@('local function run(Codec,Items)'),[StringSplitOptions]::None)[0]
$bundle+=$harness+"`nlocal Mining={}`n"
foreach($name in @('BagItems','Economy','MinersService')) {
 $source=(Get-Content -Raw -Encoding UTF8 (Get-GameSourcePath ($name+'.lua'))) -creplace 'local (Config|Rules|Progression|Mining|Economy|Items|NumberFormat)\s*=\s*require\([^\r\n]+\)\r?\n','' -replace 'local Http=game:GetService\("HttpService"\)','' -replace 'require\(game.ReplicatedStorage.Mining.Rules\)','Rules'
 $variable=@{BagItems='Items';Economy='Economy';MinersService='Miners'}[$name]
 $bundle+="`nlocal $variable=(function()`n"+$source+"`nend)()`n"
}
$bundle+=Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'MinersAssertions.lua')
$target=Join-Path $root '.tools/MinerTransactionTests.lua'
[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Miner transactions failed'}

