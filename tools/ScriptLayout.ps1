function Get-GameSourcePath([string]$fileName) {
    $corePath = Join-Path $PSScriptRoot "../src/core/$fileName"
    if (Test-Path -LiteralPath $corePath -PathType Leaf) { return $corePath }
    Join-Path $PSScriptRoot "../src/$fileName"
}

function Get-MiningValleyScripts {
    $sharedNames = @('EventClock','AdventRules','EventSchedule','ResidentRules','ResidentModel','TutorialRoute','HudOptions','MusicScore','ForestRules','SpiderModel','Config','CommerceConfig','MinerPreview','MinerModel','MinecartRules','MinecartModel','VillageClick','SwingTiming','PickaxeModel','RockfallModel')
    $sharedNames += @('MiningEffects','DepositRules','DepositVisuals','ChristmasElfWalk','SnowSeason')
    $sharedNames += @('WoodlandRun','WoodlandChild','FarmTutorial','FarmPlots','FarmShopView','ChristmasGemTree','FarmerCatalog','FarmerModel')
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
