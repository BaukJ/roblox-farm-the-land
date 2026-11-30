$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'GameFeatures.ps1')
foreach($name in @('ResidentRules','ResidentModel','Residents.client')) {
 & (Join-Path $root '.tools/luau/luau-compile.exe') --null (Join-Path $root "src/$name.lua")
 if($LASTEXITCODE -ne 0){throw "Resident source failed to compile: $name"}
}
# The residents walk Mining Valley's first quarry, which a crop-growing map does not have.
if(-not (Test-MiningContent)){Skip-Check 'resident routes and models in the first quarry' 'this map has no quarry';return}
Push-Location $root
try {
 & (Join-Path $root '.tools/lune/lune.exe') run tests/BakedResidents.luau
 if($LASTEXITCODE -ne 0){throw 'Resident model/route tests failed'}
} finally { Pop-Location }
