$ErrorActionPreference='Stop'
$root=$PSScriptRoot
$hashes=Get-Content -Raw (Join-Path $root 'assets/EventForest.sources.json') | ConvertFrom-Json
foreach($name in @('EventForest','EventGate')) {if($hashes.$name -ne (Get-FileHash (Join-Path $root "src/$name.lua") -Algorithm SHA256).Hash){throw "Event forest is stale after changing $name. Run tools/UpdateEventWorlds.luau before building."}}
[xml]$place=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'MiningValley-Shop.rbxlx')
[xml]$forest=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'assets/EventForest.xml')
foreach($kind in @('Workspace','Lighting')) {
 $old=$place.SelectSingleNode("/roblox/Item[@class='$kind']")
 $fresh=$forest.SelectSingleNode("/roblox/Item[@class='$kind']")
 if(-not $fresh){throw "Event forest missing $kind"}
 if($kind -eq 'Lighting') {
  foreach($key in @('Technology','LightingStyle','PrioritizeLightingQuality','AttributesSerialize')) {
   $setting=$old.SelectSingleNode("Properties/*[@name='$key']")
   if($setting){$previous=$fresh.SelectSingleNode("Properties/*[@name='$key']");if($previous){[void]$fresh.Properties.RemoveChild($previous)};[void]$fresh.Properties.AppendChild($forest.ImportNode($setting,$true))}
  }
 }
 [void]$place.roblox.ReplaceChild($place.ImportNode($fresh,$true),$old)
}
$shared=$place.SelectSingleNode('/roblox/SharedStrings')
if(-not $shared){$shared=$place.CreateElement('SharedStrings');[void]$place.roblox.AppendChild($shared)}
foreach($entry in $forest.SelectNodes('/roblox/SharedStrings/SharedString')) {
 if(-not $shared.SelectSingleNode("SharedString[@md5='"+$entry.GetAttribute('md5')+"']")){[void]$shared.AppendChild($place.ImportNode($entry,$true))}
}
$keep=@('Forest','Mining','Sprint','ToolBar','Hud','Shop','Settings','Consume','Locomotion','PickaxeVisuals','CaveLighting','TeleportFX','Daily','Quests','LootReceipt','PurchaseOffers','CoinCelebration','EventGateFX')
$clients=$place.SelectSingleNode("/roblox/Item[@class='StarterPlayer']/Item[Properties/string[@name='Name']='StarterPlayerScripts']")
foreach($script in @($clients.SelectNodes('Item'))) {if($keep -notcontains $script.SelectSingleNode("Properties/string[@name='Name']").InnerText){[void]$clients.RemoveChild($script)}}
# Avoid shipping unused mountain art to a standalone forest.
$storage=$place.SelectSingleNode("/roblox/Item[@class='ServerStorage']")
foreach($item in @($storage.SelectNodes("Item[@class='Model']"))){[void]$storage.RemoveChild($item)}
[IO.File]::WriteAllText((Join-Path $root 'MiningValley-Halloween.rbxlx'),$place.OuterXml)
Write-Output 'Built MiningValley-Halloween.rbxlx'
