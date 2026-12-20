$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
Push-Location $root
try {
    & .tools/lune/lune.exe run tests/FarmExtraQuests.luau
    if ($LASTEXITCODE -ne 0) { throw 'Extra quest checks failed' }
    & .tools/lune/lune.exe run tests/PurchaseEquip.luau
    if ($LASTEXITCODE -ne 0) { throw 'Purchase equip checks failed' }
    & .tools/lune/lune.exe run tests/FarmEconomy.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm economy checks failed' }
    & .tools/lune/lune.exe run tests/FarmPerennialPrices.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm perennial price checks failed' }
    & .tools/lune/lune.exe run tests/FarmCropTiming.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm crop timing checks failed' }
    & .tools/lune/lune.exe run tests/FarmProfitProgression.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm profit progression checks failed' }
    & .tools/lune/lune.exe run tests/FarmInterleavedBalance.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm interleaved balance checks failed' }
    & .tools/lune/lune.exe run tests/FarmFiveRankSell.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm sell-price checks failed' }
    & .tools/lune/lune.exe run tests/FarmEconomyAlignment.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm economy alignment checks failed' }
    & .tools/lune/lune.exe run tests/FarmRebirthUpgrades.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm rebirth upgrade checks failed' }
    & .tools/lune/lune.exe run tests/FarmUpgradeUnlocks.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm upgrade unlock schedule checks failed' }
    & .tools/lune/lune.exe run tests/FarmGrowLevels.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm crop grow-level checks failed' }
    & .tools/lune/lune.exe run tests/FarmGateProgression.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm gate progression checks failed' }
    & .tools/lune/lune.exe run tests/FarmGateRules.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm gate rules checks failed' }
    & .tools/luau/luau.exe tests/FarmRules.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm rules failed' }
    & .tools/luau/luau.exe tests/FarmReturn.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm return summary checks failed' }
    & .tools/lune/lune.exe run tests/FarmAnalytics.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm tutorial funnel checks failed' }
    & .tools/lune/lune.exe run tests/FarmEnergy.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm energy tracking checks failed' }
    & .tools/luau/luau.exe tests/FarmWorkerQueue.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farmer scheduler queue tests failed' }
    & .tools/luau/luau.exe tests/FarmerUpgrades.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farmer upgrade checks failed' }
    & .tools/luau/luau.exe tests/FarmerJourney.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farmer journey tests failed' }
    & .tools/luau/luau.exe tests/FarmWorkerRoutes.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farmer field routes failed' }
    & .tools/luau/luau.exe tests/FarmerLoadBenchmark.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farmer load benchmark failed' }
    foreach ($file in Get-ChildItem src -Recurse -Filter '*.lua') {
        & .tools/luau/luau-compile.exe --null $file.FullName | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Luau compile failed for $($file.FullName)" }
    }
    & .tools/lune/lune.exe run tests/CanStats.luau
    if ($LASTEXITCODE -ne 0) { throw 'Watering can checks failed' }
    & .tools/lune/lune.exe run tests/CropModels.luau
    if ($LASTEXITCODE -ne 0) { throw 'Crop model checks failed' }
    & .tools/lune/lune.exe run tests/BakedFarmMarket.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm bake checks failed' }
} finally {
    Pop-Location
}
