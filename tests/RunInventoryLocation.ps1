$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'tools/ScriptLayout.ps1')
foreach ($pair in @(@('Position','PlayerPosition'),@('DrinkTools','DrinkTools'),@('Teleport','TeleportCrystals'))) {
    $harness=Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot ($pair[0]+'Harness.lua'))
    $source=(Get-Content -Raw -Encoding UTF8 (Get-GameSourcePath ($pair[1]+'.lua'))) -replace 'local \w+\s*=\s*require\([^\r\n]+\)\r?\n',''
    $realRules=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/Rules.lua')) -replace 'local Config=require\(script.Parent.Config\)',''
    $harness+="`nlocal RealRules=(function()`n"+$realRules+"`nend)()`nif Rules then for _,key in {'OrbWear','OrbCharges','SpendOrb','DrinkWear','DrinkRead','DrinkWrite','DrinkCharges','SpendDrink'} do Rules[key]=RealRules[key] end end`n"
    $target=Join-Path $root ('.tools/'+$pair[0]+'Tests.lua')
    [IO.File]::WriteAllText($target,$harness+"`nlocal Service=(function()`n"+$source+"`nend)()`nrun(Service)")
    & (Join-Path $root '.tools/luau/luau.exe') $target
    if($LASTEXITCODE -ne 0){throw ($pair[0]+' tests failed')}
}
