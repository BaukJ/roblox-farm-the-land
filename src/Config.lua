-- Farm the Land: the shared base configuration plus Farm's own settings.
local Config=require(script.Parent.BaseConfig)
local farm={
 FarmMode=true,
 -- Coins on the village floor are worth this many coins each.
 FarmCoinScale=1,
 -- At 10m earned, award one token; each additional 10% earned adds another. The top grain's
 -- first Price and Yield ranks then cost about 500 tokens.
 RebirthRules={
  Minimum=10000000,StartTokens=1,IncomeMultiplier=1.1,TierGrowth=1.475,
  BonusBase={Price=1,Yield=1,Harvest=5},
  DoubleGemCost=1000,
 },
 -- Recorded music for the farm and village, played as a shuffled playlist (Roblox's APM library, which every
 -- experience may use). If none of the tracks load, the built-in tune plays instead. Seasonal areas keep theirs.
 Music={
  Volume=.55,
  Tracks={
   {Id=9042551721,Name="Calm fingerpicked waltz"},
   {Id=9040514814,Name="Warm acoustic fingerpicking"},
   {Id=9042548090,Name="Acoustic guitar and banjo"},
   {Id=9039510984,Name="Cozy countryside guitar"},
   {Id=1842181702,Name="Gentle pastoral guitar"},
   {Id=9042549156,Name="Relaxed Americana strum"},
   {Id=9039987814,Name="Ukulele and whistling"},
  },
 },
 -- Energy each farm job costs. Planting costs this much for every square of the bed (a grain 0.5, a 2x2 bush
 -- 2, a 3x3 tree 4.5); harvesting and watering depend on the crop type. Farmers work for free.
 FarmEnergy={
  PlantPerSquare=.5,
  Harvest={Grains=.5,Bushes=1.5,Saplings=3},
  Water={Grains=.25,Bushes=.5,Saplings=1},
 },
 -- The whole play area, hill tops included, sits inside these bounds. The admin Farm view lies far to the north.
 MapBounds={MinX=-470,MaxX=550,MinZ=-720,MaxZ=470,MinY=-230},
 -- The tutorial checklist at the top left, in the order of FarmTutorial's steps.
 ChecklistSteps={
  {Text="Buy wheat seeds at the Buy stall"},
  {Text="Plant a wheat seed"},
  {Text="Harvest your wheat"},
  {Text="Plant 2 wheat",Count=2},
  {Text="Harvest 2 wheat",Count=2},
  {Text="Plant 4 wheat",Count=4},
  {Text="Harvest 4 wheat",Count=4},
  {Text="Plant 4 wheat again",Count=4},
  {Text="Sell your leftover wheat"},
 },
 -- Late crops cost far more than the Mining wallet limit.
 CashMax=1e33, CreditMax=1e33,
 FarmWateringOrder={"WateringCanUses","LargeWateringCanUses"},
 -- Every can a player can carry, including ones sold outside the Items stall.
 FarmWateringBagOrder={"WateringCanUses","LargeWateringCanUses","ChristmasWateringCanUses"},
 FarmWateringCans={
  WateringCanUses={Name="Watering Can",Gems=100,Uses=10,Multiplier=1.5,Duration=60,Scale=.67,PreviewScale=.96,Body="3A9A8D",Trim="53BAA2",Water="8CD8F0",Aura="8CD8F0",GroundEffect="Damp",Form="Classic"},
  LargeWateringCanUses={Name="Large Watering Can",Gems=250,Uses=25,Multiplier=1.6,Duration=120,Scale=.99,PreviewScale=1.18,Body="376E98",Trim="59A8C5",Water="75CAF5",GroundEffect="Droplets",Aura="75CAF2",Form="Reservoir"},
  ChristmasWateringCanUses={Name="Christmas Watering Can",CandyCanes=5000,Uses=30,Multiplier=3,Duration=300,Scale=.9,PreviewScale=1.1,Body="F2F5F8",Trim="C9283A",Water={"FFFFFF","EEF6FF","DCEAF7"},GroundEffect="Snow",Snow=true},
 },
 -- Jingles the Elf's seasonal shop, paid in candy canes.
 SuperBoost={CandyCanes=200,Duration=120,SpeedMultiplier=2},
 JinglesRange=14,
 JinglesOffers={
  {Id="Seed:CandyCane",Price=1},{Id="Seed:CandyBush",Price=100},{Id="Seed:CandyForest",Price=10000},{Id="Seed:ChristmasGemTree",Price=100000},
  {Id="SuperBoosts",Price=200},{Id="ChristmasWateringCanUses",Price=5000},
 },
 FarmCandyGemOffers={
  {Id="CandyCanes1K",Amount=100,GemPrice=10,Name="Candy cane bundle"},
  {Id="CandyCanes10K",Amount=1000,GemPrice=100,Name="Candy cane crate"},
  {Id="CandyCanes100K",Amount=10000,GemPrice=1000,Name="Candy cane chest"},
 },
}
for key,value in farm do Config[key]=value end
-- Farm turns off the mining-only systems and turns on the farming ones.
for key,value in {
 Energy=true,Consumables=true,Crops=true,SavedToolbelt=false,RebirthRanks=true,CoinRewards=true,QuestGemPile=true,RunSpeedLimit=true,
 FractionalCoins=true,LegacyGems=false,PaidCoinTracking=true,CoinPacks=true,
} do Config.Features[key]=value end
Config.Terms.Worker="farmer"
Config.UpgradeStall={Shop="TempleShop",Text="the Upgrades stall."}
-- Supplies (bread, energy drinks, orbs) are bought and collected at the Items stall.
Config.CounterAliases={UpgradeShop="FarmItemsShop"}
Config.ProfileDataStore="FarmTheLand_v1"
Config.StudioProfileDataStore="FarmTheLand_Studio_v1"
Config.WealthDataStore="FarmTheLand_WealthCents_v1"
-- Regular cans are available at Items and travel with Pip. Seasonal stock stays separate.
local canStyles={
 {"CopperBloom","Copper Bloom",420,40,1.6,240,"B3613A","F5CC72","FFAF65","Bloom",.93},
 {"Frostglass","Frostglass",600,35,2,240,"4584A4","C5F5F4","8DE9FF","Crystal",.91},
 {"JadeLotus","Jade Lotus",800,45,2,300,"29836A","C2E183","6CF5AA","Lotus",.96},
 -- The burn-quick can: the strongest multiplier of its tier, but short-lived.
 {"Emberforge","Emberforge",1050,30,4,120,"663644","EF8150","FF7949","Forge",.98},
 {"LavenderMist","Lavender Mist",1350,50,3,420,"765BAA","E9B6F2","CF97FF","Mist",.95},
 {"Sunspire","Sunspire",1700,40,4.5,360,"D28C39","FFED8D","FFDD6E","Sun",1},
 {"Stormcoil","Stormcoil",2100,42,6,420,"38455E","8BEDFE","6E98FF","Coil",1},
 {"Aurora","Aurora",2600,50,10,600,"443672","68E8D3","EF8BFF","Aurora",1.02},
}
for _,style in canStyles do
 local id,name,gems,uses,multiplier,duration,body,trim,aura,form,scale=table.unpack(style)
 local key=id.."WateringCanUses"
 local water={aura,trim}
 if form=="Aurora" then water={"FF4B4B","FF9A3C","FFE14D","5FE06F","3FC4FF","6B6DFF","C46BFF"} end
 Config.FarmWateringCans[key]={Name=name.." Can",Gems=gems,Uses=uses,Multiplier=multiplier,Duration=duration,
  Body=body,Trim=trim,Water=water,Aura=aura,GroundEffect=form,Form=form,Scale=scale,PreviewScale=scale*1.12}
 table.insert(Config.FarmWateringOrder,key)
 if Config.FarmWateringBagOrder then
  table.insert(Config.FarmWateringBagOrder,#Config.FarmWateringOrder,key)
 end
end
-- Farm offers use the existing upgrade and consumable contracts.
Config.UpgradeOrder={"BagCapacity","Run","Endurance","Recovery"}
for _,id in Config.UpgradeOrder do
 local d=Config.Upgrades[id]
 d.RequiredLevel=1;d.UnlockLevels=nil;d.LevelGated=false;d.ProgressionCosts=false
end
Config.Upgrades.BagCapacity.Price=120;Config.Upgrades.BagCapacity.PriceGrowth=(1e24/120)^(1/9)
-- Second bag has ten Gem ranks, starting at 1,000 Gems.
Config.Upgrades.BagCapacity.GemRankPrices={1000,1500,2500,4500,6500,10500,15500,20500,25500,30500}
Config.Upgrades.Run.Price=150;Config.Upgrades.Run.PriceGrowth=(2e29/150)^(1/29)
Config.Upgrades.Endurance.Price=250;Config.Upgrades.Endurance.PriceGrowth=(1e23/250)^(1/44)
Config.Upgrades.Recovery.Price=250;Config.Upgrades.Recovery.PriceGrowth=(1e22/250)^(1/19)
Config.Upgrades.Endurance.Description="Farm and run for longer."
Config.Bread.Price=200;Config.Bread.RequiredLevel=1
return Config
