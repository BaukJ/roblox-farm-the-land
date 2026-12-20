# A game's Config.lua only holds its overrides of core/BaseConfig.lua. Tests bundle plain source
# files, so this writes the two together (BaseConfig first) and returns that file.
function Get-FlatConfigPath {
    $root = Join-Path $PSScriptRoot '..'
    $basePath = Join-Path $root 'src/core/BaseConfig.lua'
    $gamePath = Join-Path $root 'src/Config.lua'
    if (-not (Test-Path -LiteralPath $basePath -PathType Leaf)) { return $gamePath }
    $base = Get-Content -Raw -Encoding UTF8 $basePath
    $game = (Get-Content -Raw -Encoding UTF8 $gamePath).Replace('require(script.Parent.BaseConfig)', 'BaseConfig')
    $directory = Join-Path $root '.tools'
    [void][IO.Directory]::CreateDirectory($directory)
    $target = Join-Path $directory 'Config.flat.lua'
    [IO.File]::WriteAllText($target, "local BaseConfig=(function()`n$base`nend)()`n$game", (New-Object Text.UTF8Encoding($false)))
    $target
}

function Get-GameSourcePath([string]$fileName) {
    if ($fileName -eq 'Config.lua') { return Get-FlatConfigPath }
    $corePath = Join-Path $PSScriptRoot "../src/core/$fileName"
    if (Test-Path -LiteralPath $corePath -PathType Leaf) { return $corePath }
    Join-Path $PSScriptRoot "../src/$fileName"
}

function Get-MiningValleyScripts {
    $sharedNames = @('AdventRules','ResidentRules','ResidentModel','TutorialRoute','HudOptions','MusicScore','SpiderModel','Config','CommerceConfig','RockfallModel')
    $sharedNames += @('MiningEffects','DepositVisuals','ChristmasElfWalk','SnowSeason')
    $sharedNames += @('FarmExtraQuestRules','FarmExtraQuestView')
	$sharedNames += @('WoodlandRun','WoodlandChild','FarmTutorial','FarmPlots','FarmViewLayout','FarmRocks','FarmShopView','FarmRebirthRules','FarmGateRules','FarmGateVisuals','ChristmasGemTree','FarmerCatalog','FarmerModel','FarmerJourney','FarmerPerformance','FarmCropClock','FarmHarvestNotice','FarmReturnRules')
    # The core library declares which of its own modules are Shared.
    $sharedNames += (Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot '../src/core/core.manifest.json') | ConvertFrom-Json).shared
    $source = Join-Path $PSScriptRoot '../src'
    $seen = @{}
    foreach ($file in Get-ChildItem -LiteralPath @($source, (Join-Path $source 'core')) -File -Filter '*.lua' | Sort-Object Name) {
        $name = $file.BaseName
        $class = 'ModuleScript'
        $group = 'Server'
        if ($sharedNames -contains $name) {
            $group = 'Shared'
        } elseif ($name.EndsWith('.client')) {
            $name = $name -replace '\.client$',''
            $class = 'LocalScript'
            $group = 'Client'
        } elseif ($name.EndsWith('.server')) {
            $name = $name -replace '\.server$',''
            $class = 'Script'
        }
        $key = "$group/$name"
        if ($seen.ContainsKey($key)) { throw "Duplicate Roblox script: $key" }
        $seen[$key] = $true
        $directory = if ($file.Directory.Name -eq 'core') { 'src/core/' } else { 'src/' }
        [pscustomobject]@{ Name = $name; Class = $class; Group = $group; Path = $directory + $file.Name }
    }
}
