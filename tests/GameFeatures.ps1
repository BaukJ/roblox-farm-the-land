# Lets a test runner skip checks for systems this game has turned off in Config.Features.
# Core is shared by every game, so a check skipped here still runs in a game that has the feature.
. (Join-Path $PSScriptRoot '../tools/ScriptLayout.ps1')
$script:gameFeatures = $null
function Get-GameFeatures {
    if ($script:gameFeatures) { return $script:gameFeatures }
    $root = Join-Path $PSScriptRoot '..'
    $config = Get-Content -Raw -Encoding UTF8 (Get-GameSourcePath 'Config.lua')
    $probe = 'local Color3={fromRGB=function(...) return {...} end,fromHSV=function(...) return {...} end}' + "`n" +
        "local Config=(function()`n" + $config + "`nend)()`n" +
        'for name,on in Config.Features do print(name.."="..tostring(on)) end'
    $target = Join-Path $root '.tools/GameFeatures.lua'
    [IO.File]::WriteAllText($target, $probe)
    $lines = & (Join-Path $root '.tools/luau/luau.exe') $target
    if ($LASTEXITCODE -ne 0) { throw 'Could not read Config.Features' }
    $features = @{}
    foreach ($line in $lines) { $name, $value = $line.Trim() -split '=', 2; $features[$name] = $value -eq 'true' }
    $script:gameFeatures = $features
    $features
}
function Test-GameFeature([string]$name) {
    $features = Get-GameFeatures
    if (-not $features.ContainsKey($name)) { throw "Unknown feature $name" }
    $features[$name]
}
# Mining Valley's own content (ore deposits, miners, residents, its tutorial and pickaxe economy)
# is replaced in a game that grows crops instead.
function Test-MiningContent { -not (Test-GameFeature 'Crops') }
function Skip-Check([string]$what, [string]$reason) { "SKIP $what ($reason)" }
