function Get-GameSourcePath([string]$fileName) {
    $corePath = Join-Path $PSScriptRoot "../src/core/$fileName"
    if (Test-Path -LiteralPath $corePath -PathType Leaf) { return $corePath }
    Join-Path $PSScriptRoot "../src/$fileName"
}

function Get-MiningValleyScripts {
    $sharedNames = @('EventClock','AdventRules','EventSchedule','ResidentRules','ResidentModel','AccessRules','TutorialTrail','TutorialRoute','TutorialCard','HudOptions','Checklist','BinItems','MusicScore','ForestRules','SpiderModel','Config','CommerceConfig','CommerceRules','Progression','Rules','UI','BagModel','MinerPreview','MinerModel','NumberFormat','WealthRules','MinecartRules','MinecartModel','VillageClick','CrownIcon','Audio','DailyRewards','QuestRules','ToolbeltRules','SwingTiming','PickaxeModel','TorchModel','RockfallModel')
    $sharedNames += @('MiningEffects','DepositRules','DepositVisuals','SnowballModel','HotChocolateModel','ChristmasElfWalk','SnowSeason','CandyCaneModel')
    $sharedNames += @('WoodlandRun','WoodlandChild','FarmCatalog','FarmTutorial','WateringCanModel','FarmPlots','FarmShopView','GrainModel','WoodyCropModel','ChristmasGemTree','FarmerCatalog','FarmerModel')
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
