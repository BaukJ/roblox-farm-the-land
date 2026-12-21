$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'tools/ScriptLayout.ps1')
$config=Get-Content -Raw -Encoding UTF8 (Get-GameSourcePath 'Config.lua')
$progression=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/Progression.lua')) -replace 'local Config = require\(script.Parent.Config\)',''
$offers=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/CommerceRules.lua')) -replace 'local Config=require\(script.Parent.Config\)',''
$bundle='local Color3={fromRGB=function(...)return {...}end,fromHSV=function(...)return {...}end};local typeof=type'+"`nlocal Config=(function()`n"+$config+"`nend)()`nlocal Progression=(function()`n"+$progression+"`nend)()`nlocal Offers=(function()`n"+$offers+"`nend)()`n"+(Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'CommerceRulesAssertions.lua'))
$target=Join-Path $root '.tools/CommerceRulesTests.lua'
[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Commerce progression tests failed'}
foreach ($pair in @(@('Merchant','MerchantsService'),@('Commerce','CommerceService'))) {
    $harness=Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot ($pair[0]+'Harness.lua'))
    $source=(Get-Content -Raw -Encoding UTF8 (Get-GameSourcePath ($pair[1]+'.lua'))) -replace 'local \w+\s*=\s*require\([^\r\n]+\)\r?\n',''
    $realRules=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/Rules.lua')) -replace 'local Config=require\(script.Parent.Config\)',''
    $harness+="`nlocal RealRules=(function()`n"+$realRules+"`nend)()`nif Rules then for _,key in {'DrinkWear','DrinkRead','DrinkWrite','DrinkCharges','SpendDrink'} do Rules[key]=RealRules[key] end end`n"
    if ($pair[0] -eq 'Merchant') {
        $farmCatalog=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/FarmCatalog.lua')
        $requestBudget=Get-Content -Raw -Encoding UTF8 (Get-GameSourcePath 'RequestBudget.lua')
        $purchaseRate=(Get-Content -Raw -Encoding UTF8 (Get-GameSourcePath 'PurchaseRate.lua')) -replace 'local RequestBudget=require\(script.Parent.RequestBudget\)',''
        $harness=$bundle.Substring(0,$bundle.IndexOf("`nlocal Config="))+"`nlocal GameConfig=(function()`n"+$config+"`nend)()`nlocal FarmCatalog=(function()`n"+$farmCatalog+"`nend)()`n"+$harness
        $harness+="`nlocal RequestBudget=(function()`n"+$requestBudget+"`nend)()`nlocal PurchaseRate=(function()`n"+$purchaseRate+"`nend)()`n"
    }
    $harness+="`nlocal ChecklistService={Record=function() end, OnBench=function() return false end}`n"
    $format=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/NumberFormat.lua')
    $harness+="`nlocal NumberFormat=(function()`n"+$format+"`nend)()`n"
    $target=Join-Path $root ('.tools/'+$pair[0]+'Tests.lua')
    [IO.File]::WriteAllText($target,$harness+"`nlocal Service=(function()`n"+$source+"`nend)()`nrun(Service)")
    & (Join-Path $root '.tools/luau/luau.exe') $target
    if($LASTEXITCODE -ne 0){throw ($pair[0]+' tests failed')}
}
