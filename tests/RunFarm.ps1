$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
Push-Location $root
try {
    & .tools/lune/lune.exe run tests/FarmGrowLevels.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm crop grow-level checks failed' }
    & .tools/lune/lune.exe run tests/FarmGateProgression.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm gate progression checks failed' }
    & .tools/luau/luau.exe tests/FarmRules.luau
    if ($LASTEXITCODE -ne 0) { throw 'Farm rules failed' }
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
