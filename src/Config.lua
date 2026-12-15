-- Farm the Land: the shared base configuration plus Farm's own settings.
local Config=require(script.Parent.BaseConfig)
local farm={
 FarmMode=true,
 -- Coins on the village floor are worth this many coins each.
 FarmCoinScale=1,
 -- At 100k earned, award one token; each additional 10% earned adds another.
 RebirthRules={
  Minimum=100000,StartTokens=1,IncomeMultiplier=1.1,TierGrowth=1.475,
  BonusBase={Price=1,Yield=5,Harvest=5,Time=1},
  PriceStep=20,PerennialPriceStep=10,PriceMaxRank=10,YieldMaxRank=5,
  DoubleGemCost=1000,
 },
 RebirthStartingCoins={Base=10,Increment=10,Max=100,FirstCost=1},
 FarmGlobalCropSpeed={MaxRank=20,FirstCost=10,CostGrowth=2},
 FarmEntranceGate={HarvestStep=20,Tiers={
  {Harvests=100},
  {Harvests=1000},
  {Harvests=10000},
  {Harvests=100000},
  {Harvests=1000000},
 },SecondUnlockGemPrice=5000},
 FarmSnowGate={Tiers={
  {CandyCanes=100,SellMultiplier=1.01,SpeedMultiplier=1.5},
  {CandyCanes=1000,SellMultiplier=1.05,SpeedMultiplier=2},
  {CandyCanes=10000,SellMultiplier=1.1,SpeedMultiplier=5},
  {CandyCanes=100000,SellMultiplier=1.15,SpeedMultiplier=10},
  {CandyCanes=1000000,SellMultiplier=1.2,SpeedMultiplier=20},
 }},
 FarmCropRebirthGates={
  Grains={StartTier=8,FirstRebirth=1},
  Bushes={StartTier=4,FirstRebirth=2},
  Saplings={StartTier=1,FirstRebirth=3},
 },
	-- Plot terraces 1–20 display as crop GrowLevels 0–19.
	FarmGrowLevelMaximum=19,
	FarmGrainGrowLevelMinimums={
		Millet=1,Corn=2,Sorghum=3,Teff=4,Quinoa=4,Amaranth=4,
		GoldenCorn=8,SunRice=8,MoonMillet=9,CrimsonSpelt=10,OpalSorghum=12,DragonAmaranth=15,
	},
	FarmGrainGrowLevelMaximums={GoldenCorn=9},
 FarmUpgradeRebirthCap=200,
 -- Buy is the unlock price, Plant is the repeat planting cost, and Sell is per item.
 -- LegacySell preserves the old rate for holdings marked during the earlier migration.
 FarmPerennialPlanting={BushYield=3,BushHarvests=5,TreeYield=4,TreeHarvests=20},
 FarmPerennialPrices={
  -- Bushes
  Blueberry={Buy=4300,Plant=860,Sell=386,LegacySell=910}, -- Rye to Rice
  Raspberry={Buy=30000,Plant=6000,Sell=2069,LegacySell=3200}, -- Rice to Millet
  Boysenberry={Buy=160000,Plant=32000,Sell=7757,LegacySell=12461}, -- Millet to Corn
  Blackberry={Buy=830000,Plant=166000,Sell=25291,LegacySell=85199}, -- Corn to Sorghum
  Gooseberry={Buy=4100000,Plant=820000,Sell=76729,LegacySell=188509}, -- Corn to Sorghum
  Blackcurrant={Buy=22000000,Plant=4147868,Sell=380222,LegacySell=1951530}, -- Sorghum to Teff
  Redcurrant={Buy=130000000,Plant=11179085,Sell=1006118,LegacySell=8927512}, -- Teff to Quinoa
  Salmonberry={Buy=720000000,Plant=37211450,Sell=3287012,LegacySell=30622546}, -- Quinoa to Amaranth
  Elderberry={Buy=3.5e9,Plant=173294252,Sell=15018836,LegacySell=119058022}, -- Amaranth to GoldenCorn
  GoldenCurrant={Buy=2.02e10,Plant=484200647,Sell=41157056,LegacySell=969152466}, -- GoldenCorn to SunRice
  Huckleberry={Buy=9.8e10,Plant=1056048807,Sell=88004068,LegacySell=5460132126}, -- GoldenCorn to SunRice
  Honeyberry={Buy=4.3e11,Plant=3499461275,Sell=285789338,LegacySell=15961949792}, -- SunRice to MoonMillet
  Lingonberry={Buy=1.7e12,Plant=11514490595,Sell=921159248,LegacySell=81073136959}, -- MoonMillet to CrimsonSpelt
  Cloudberry={Buy=5.4e12,Plant=20209947237,Sell=1583112534,LegacySell=200151480517}, -- MoonMillet to CrimsonSpelt
  SeaBuckthorn={Buy=2.4e13,Plant=83746087739,Sell=6420533394,LegacySell=800481375150}, -- CrimsonSpelt to OpalSorghum
  Moonberry={Buy=1.3e14,Plant=232072271431,Sell=17405420358,LegacySell=5417965754103}, -- OpalSorghum to DragonAmaranth
  Emberberry={Buy=4.8e14,Plant=485861199454,Sell=35629821294,LegacySell=16001769242463}, -- OpalSorghum to DragonAmaranth
  -- Trees
  Apple={Buy=1300000,Plant=260000,Sell=20764,LegacySell=55567}, -- Corn to Sorghum
  Pear={Buy=4600000,Plant=920000,Sell=37168,LegacySell=104924}, -- Corn to Sorghum
  Apricot={Buy=17000000,Plant=3400000,Sell=146942,LegacySell=515014}, -- Sorghum to Teff
  Orange={Buy=63000000,Plant=12600000,Sell=412841,LegacySell=1616114}, -- Teff to Quinoa
  Lychee={Buy=297000000,Plant=59400000,Sell=1129055,LegacySell=4773480}, -- Teff to Quinoa
  Peach={Buy=950000000,Plant=190000000,Sell=3520269,LegacySell=14375879}, -- Quinoa to Amaranth
  Plum={Buy=3.4e9,Plant=680000000,Sell=12918891,LegacySell=65677375}, -- Amaranth to GoldenCorn
  Pomegranate={Buy=1.3e10,Plant=1603311379,Sell=26761154,LegacySell=257775108}, -- Amaranth to GoldenCorn
  Cherry={Buy=4.7e10,Plant=4183034113,Sell=68589457,LegacySell=603801530}, -- GoldenCorn to SunRice
  Mango={Buy=1.7e11,Plant=8857439425,Sell=142630827,LegacySell=2690342010}, -- GoldenCorn to SunRice
  Guava={Buy=5.1e11,Plant=25546504552,Sell=403860183,LegacySell=7170597771}, -- SunRice to MoonMillet
  Starfruit={Buy=1.6e12,Plant=80252841685,Sell=1245099235,LegacySell=21298208469}, -- MoonMillet to CrimsonSpelt
  BloodOrange={Buy=3.8e12,Plant=113995636945,Sell=1735080651,LegacySell=53100614749}, -- MoonMillet to CrimsonSpelt
  BlackSapote={Buy=1e13,Plant=364692417305,Sell=5443570641,LegacySell=132483942815}, -- CrimsonSpelt to OpalSorghum
  IceCreamBean={Buy=3.8e13,Plant=530134138289,Sell=7757109818,LegacySell=476130433089}, -- CrimsonSpelt to OpalSorghum
  CrystalPear={Buy=1.4e14,Plant=1314516598077,Sell=18847848282,LegacySell=1947013595588}, -- OpalSorghum to DragonAmaranth
  DragonFruit={Buy=3.9e14,Plant=2000813248190,Sell=28099656648,LegacySell=4878089491045}, -- OpalSorghum to DragonAmaranth
  EclipseTree={Buy=3.75e18,Plant=750000000000000000,Sell=10312500000000000,LegacySell=5.625e16}, -- DragonAmaranth to apex
 },
 -- Grain seed prices and per-item sale prices. After Oats, sale prices grow 3–5× per tier.
 -- Seed prices scale with each crop's sale price to retain its buy-to-sell ratio.
 FarmGrainPrices={
  Wheat={Buy=10,Sell=5},Barley={Buy=40,Sell=10},Oats={Buy=150,Sell=25},Rye={Buy=1500,Sell=100},
  Rice={Buy=15000,Sell=500},Millet={Buy=100000,Sell=2000},Corn={Buy=720000,Sell=6000},
  Sorghum={Buy=5000000,Sell=20000},Teff={Buy=40000000,Sell=100000},
  Quinoa={Buy=300000000,Sell=300000},Amaranth={Buy=2000000000,Sell=1000000},
  GoldenCorn={Buy=20000000000,Sell=5000000},SunRice={Buy=200000000000,Sell=20000000},
  MoonMillet={Buy=1500000000000,Sell=60000000},
  CrimsonSpelt={Buy=8000000000000,Sell=200000000},
  OpalSorghum={Buy=100000000000000,Sell=1000000000},
  DragonAmaranth={Buy=750000000000000,Sell=3000000000},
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
 -- 2, a 3x3 tree 4.5); harvesting and watering depend on the crop type. Farmers also pay wages.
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
 FarmTutorialChecklistMaxTextSize=16,
 -- Tips unlock from lifetime earnings. Seen IDs are saved; adding a new ID below an existing
 -- earnings total makes it unread on the next login without needing a separate trigger/save.
 FarmTips={
  {Id="Plant",Earnings=0,Text="You can buy grains, bushes and saplings from the shop, then sell your harvested crops in the Sell shop."},
  {Id="Jingles",Earnings=500,Season="SnowSeason",Text="Visit Jingles the Elf during the snow season to trade candy canes for special crops and boosts."},
  {Id="Water",Earnings=50,Text="Water growing crops to help them grow faster."},
  {Id="HoldActions",Earnings=1000,Text="Hold Plant or Harvest while walking to repeat the action across fields."},
  {Id="SellCrops",Earnings=2000,Text="Only harvested grains go in your toolbelt. Fuits go in your bag as you cannot plant them."},
  {Id="ExpandFarm",Earnings=500,Text="Buy more fields to make room for more crops."},
  {Id="LargeCrops",Earnings=1000,Text="Bushes and trees are larger and need several clear fields around their planting tile."},
  {Id="CropChoices",Earnings=250,Text="The Buy stall has grains, bushes, saplings and seeds for every crop."},
  {Id="Farmers",Earnings=10000,Text="Hire farmers to manage your farm. Assign crops and they'll collect ripe harvests. Regular grains are replanted; candy-cane seeds are not."},
  {Id="SharedBin",Earnings=50000,Text="Throw away things you don't want in the shared bins."},
  {Id="RebirthThreshold",Earnings=100000,Text="Earn 100k coins to rebirth. The more coins you earn, the more Rebirth Tokens you get."},
 },
 -- Late crops cost far more than the Mining wallet limit.
 CashMax=1e33, CreditMax=1e33,
 FarmWateringOrder={"WateringCanUses","LargeWateringCanUses"},
 -- Every can a player can carry, including ones sold outside the Items stall.
 FarmWateringBagOrder={"WateringCanUses","LargeWateringCanUses","ChristmasWateringCanUses"},
 FarmClearingToolOrder={"MacheteUses","AxeUses"},
 FarmClearingTools={
  MacheteUses={Name="Machete",Kind="Machete",Gems=100,Uses=10,Icon="FarmClearingTool",Note="Used to clear grain and bush crops. Clearing a bush takes 2 uses."},
  AxeUses={Name="Axe",Kind="Axe",Gems=250,Uses=10,Icon="FarmClearingTool",Note="Used only to clear tree crops. Each tree takes 1 use."},
 },
 FarmWateringCans={
  WateringCanUses={Name="Watering Can",Gems=100,Uses=20,Multiplier=1.5,Duration=60,Scale=.67,PreviewScale=.96,Body="3A9A8D",Trim="53BAA2",Water="8CD8F0",Aura="8CD8F0",GroundEffect="Damp",Form="Classic"},
  LargeWateringCanUses={Name="Large Watering Can",Gems=250,Uses=50,Multiplier=1.6,Duration=120,Scale=.99,PreviewScale=1.18,Body="376E98",Trim="59A8C5",Water="75CAF5",GroundEffect="Droplets",Aura="75CAF2",Form="Reservoir"},
  ChristmasWateringCanUses={Name="Christmas Watering Can",CandyCanes=5000,Uses=30,Multiplier=3,Duration=300,Scale=.9,PreviewScale=1.1,Body="F2F5F8",Trim="C9283A",Water={"FFFFFF","EEF6FF","DCEAF7"},GroundEffect="Snow",Snow=true},
 },
 -- Jingles the Elf's seasonal shop, paid in candy canes.
	SantaSnowfall={CandyCanes=1000,FriendCandyCanes=500,ArrivalSeconds=12,Duration=300,GrowthMultiplier=2,HoHoSeconds=.8,SaluteSeconds=1.8},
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
function Config.FarmEntranceGate.ThresholdFor(cropRank,tier)
	cropRank=math.max(1,math.floor(tonumber(cropRank) or 1))
	tier=math.floor(tonumber(tier) or 0)
	local entry=Config.FarmEntranceGate.Tiers[tier]
	if not entry then return nil end
	return entry.Harvests+(cropRank-1)*Config.FarmEntranceGate.HarvestStep*10^(tier-1)
end
function Config.FarmEntranceGate.TierFor(harvests,cropRank)
	harvests=math.max(0,math.floor(tonumber(harvests) or 0))
	local tier=0
	for index in Config.FarmEntranceGate.Tiers do
		if harvests<Config.FarmEntranceGate.ThresholdFor(cropRank,index) then break end
		tier=index
	end
	return tier
end
function Config.FarmEntranceGate.BoostFor(tier,cropRank)
	tier=math.clamp(math.floor(tonumber(tier) or 0),0,#Config.FarmEntranceGate.Tiers)
	cropRank=math.max(1,math.floor(tonumber(cropRank) or 1))
	local specific=({0,25,50,100,200,500})[tier+1]
	local group=({0,0,1,2,3,4})[tier+1]*cropRank
	local allCrops=tier>=4 and (tier-3)*cropRank or 0
	return {
		SpecificPercent=specific,
		GroupPercent=group,
		AllCropsPercent=allCrops,
	}
end
function Config.FarmEntranceGate.PercentFor(boost,crop,gateCrop)
	local percent=0
	if crop.Id==gateCrop.Id then percent=math.max(percent,boost.SpecificPercent) end
	if crop.Category==gateCrop.Category then percent=math.max(percent,boost.GroupPercent) end
	return math.max(percent,boost.AllCropsPercent)
end
Config.FarmEntranceGate.CropRanks={}
function Config.FarmEntranceGate.ConfigureCropRanks(catalog)
	table.clear(Config.FarmEntranceGate.CropRanks)
	for _,category in {"Grains","Bushes","Saplings"} do
		for rank,crop in catalog.Order[category] do
			Config.FarmEntranceGate.CropRanks[crop.Id]=rank
		end
	end
end
function Config.FarmEntranceGate.RankFor(cropId)
	return Config.FarmEntranceGate.CropRanks[cropId] or 1
end
function Config.FarmEntranceGate.HeightScaleFor(tier)
	tier=math.clamp(math.floor(tonumber(tier) or 0),0,#Config.FarmEntranceGate.Tiers)
	return .8+.2*math.max(0,tier-1)
end
function Config.FarmEntranceGate.LegScaleFor(tier)
	return math.max(1,math.clamp(math.floor(tonumber(tier) or 0),0,#Config.FarmEntranceGate.Tiers))
end
function Config.FarmSnowGate.TierFor(candyCanes)
	candyCanes=math.max(0,math.floor(tonumber(candyCanes) or 0))
	local tier=0
	for index,entry in Config.FarmSnowGate.Tiers do
		if candyCanes<entry.CandyCanes then break end
		tier=index
	end
	return tier
end
function Config.FarmSnowGate.SellMultiplierFor(candyCanes)
	local tier=Config.FarmSnowGate.TierFor(candyCanes)
	return tier>0 and Config.FarmSnowGate.Tiers[tier].SellMultiplier or 1
end
function Config.FarmSnowGate.SpeedMultiplierFor(candyCanes)
	local tier=Config.FarmSnowGate.TierFor(candyCanes)
	return tier>0 and Config.FarmSnowGate.Tiers[tier].SpeedMultiplier or 1
end
-- Farm turns off the mining-only systems and turns on the farming ones.
for key,value in {
	Energy=true,Consumables=true,Crops=true,ItemSpawnPoints=true,SavedToolbelt=false,RebirthRanks=true,CoinRewards=true,QuestGemPile=true,RunSpeedLimit=true,ClientSprintPrediction=true,
 FractionalCoins=true,LegacyGems=false,PaidCoinTracking=true,CoinPacks=true,
} do Config.Features[key]=value end
Config.WalletSignificantDigits=4
Config.Terms.Worker="farmer"
Config.UpgradeStall={Shop="TempleShop",Text="the Upgrades stall."}
-- Supplies (bread, energy drinks, orbs) are bought and collected at the Items stall.
Config.CounterAliases={UpgradeShop="FarmItemsShop"}
Config.ProfileDataStore="FarmTheLand_v1"
Config.StudioProfileDataStore="FarmTheLand_Studio_v1"
Config.WealthDataStore="FarmTheLand_WealthCents_v1"
Config.EarningsDataStore="FarmTheLand_Earnings_v1"
Config.TotalCoinsEarnedDataStore="FarmTheLand_TotalCoinsEarned_v1"
Config.RebirthsDataStore="FarmTheLand_Rebirths_v1"
-- Regular cans are available at Items and travel with Pip. Seasonal stock stays separate.
local canStyles={
 {"CopperBloom","Copper Bloom",420,100,1.6,240,"B3613A","F5CC72","FFAF65","Bloom",.93},
 {"Frostglass","Frostglass",600,150,2,240,"4584A4","C5F5F4","8DE9FF","Crystal",.91},
 {"JadeLotus","Jade Lotus",800,200,2,300,"29836A","C2E183","6CF5AA","Lotus",.96},
 -- The burn-quick can: the strongest multiplier of its tier, but short-lived.
 {"Emberforge","Emberforge",1050,250,4,120,"663644","EF8150","FF7949","Forge",.98},
 {"LavenderMist","Lavender Mist",1350,300,3,420,"765BAA","E9B6F2","CF97FF","Mist",.95},
 {"Sunspire","Sunspire",1700,350,4.5,360,"D28C39","FFED8D","FFDD6E","Sun",1},
 {"Stormcoil","Stormcoil",2100,400,6,420,"38455E","8BEDFE","6E98FF","Coil",1},
 {"Aurora","Aurora",2600,500,10,600,"443672","68E8D3","EF8BFF","Aurora",1.02},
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
local spawnItems={}
for _,id in Config.FarmWateringOrder do
	table.insert(spawnItems,id)
	if id=="JadeLotusWateringCanUses" then break end
end
table.insert(spawnItems,"TenGems")
Config.ItemSpawnPoints={Points={}}
for slot=1,8 do
	table.insert(Config.ItemSpawnPoints.Points,{
		SpawnPointId="FarmSilo"..slot,
		Items=table.clone(spawnItems),
		AverageSeconds=2*60*60,
		Limit=2,
	})
end
-- Farm offers use the existing upgrade and consumable contracts.
Config.UpgradeOrder={"BagCapacity","Run","Endurance","Recovery"}
for _,id in Config.UpgradeOrder do
 local d=Config.Upgrades[id]
 d.RequiredLevel=1;d.UnlockLevels=nil;d.LevelGated=false;d.ProgressionCosts=false
end
-- Keep the first ranks affordable and scale the final ranks to the flattened crop economy.
Config.Upgrades.BagCapacity.Price=120;Config.Upgrades.BagCapacity.PriceGrowth=(2e13/120)^(1/9)
-- Second bag has ten Gem ranks, starting at 1,000 Gems.
Config.Upgrades.BagCapacity.GemRankPrices={1000,1500,2500,4500,6500,10500,15500,20500,25500,30500}
Config.Upgrades.Run.Price=150;Config.Upgrades.Run.PriceGrowth=(4e18/150)^(1/29)
Config.Upgrades.Endurance.Price=250;Config.Upgrades.Endurance.PriceGrowth=(2e12/250)^(1/44)
Config.Upgrades.Recovery.Price=250;Config.Upgrades.Recovery.PriceGrowth=(2e11/250)^(1/19)
Config.Upgrades.Endurance.Description="Farm and run for longer."
Config.Bread.Price=200;Config.Bread.RequiredLevel=1
Config.Bread.RecoveryMultiplier=1.5
Config.Features.Cake=true
Config.FarmCake={Price=10000,Uses=3,RecoveryMultiplier=2,Duration=300,RequiredRebirths=3}
local upgradeRanks={}
local gatedRankTotal=0
for _,id in Config.UpgradeOrder do
	local definition=Config.Upgrades[id]
	local firstRank=({BagCapacity=true,Run=true})[id] and 2 or 1
	local ranks={}
	for rank=firstRank,definition.MaxLevel do table.insert(ranks,rank) end
	upgradeRanks[id]={Ranks=ranks,Next=1,Unlocks={}}
	gatedRankTotal+=#ranks
	if firstRank==2 then upgradeRanks[id].Unlocks[1]=0 end
end
-- Interleave each upgrade's next rank so the unlocks arrive at a steady pace through rebirth 200.
for unlockIndex=1,gatedRankTotal do
	local selected
	for _,id in Config.UpgradeOrder do
		local track=upgradeRanks[id]
		if track.Next<=#track.Ranks then
			if not selected
				or (track.Next-1)*#upgradeRanks[selected].Ranks < (upgradeRanks[selected].Next-1)*#track.Ranks then
				selected=id
			end
		end
	end
	local track=upgradeRanks[selected]
	local rank=track.Ranks[track.Next]
	track.Unlocks[rank]=math.ceil(1+(unlockIndex-1)*(Config.FarmUpgradeRebirthCap-1)/(gatedRankTotal-1))
	track.Next+=1
end
for _,id in Config.UpgradeOrder do Config.Upgrades[id].RebirthUnlocks=upgradeRanks[id].Unlocks end
-- Farm-specific prices stay in Config; the shared catalog supplies crop behaviour for every game.
if script and script.Parent then
	local catalogModule=script.Parent:FindFirstChild("FarmCatalog")
	if catalogModule then
		local catalog=require(catalogModule)
		Config.FarmEntranceGate.ConfigureCropRanks(catalog)
		for id,prices in Config.FarmGrainPrices do
			local crop=catalog.Crops[id]
			assert(crop and crop.Category=="Grains","missing Farm grain price entry: "..id)
			crop.Price=prices.Buy
			crop.UnitPrice=prices.Sell
		end
		for id,prices in Config.FarmPerennialPrices do
			local crop=catalog.Crops[id]
			assert(crop and (crop.Category=="Bushes" or crop.Category=="Saplings"),"missing Farm perennial price entry: "..id)
			local tuning=Config.FarmPerennialPlanting
			crop.PreviousHarvests=crop.Harvests
			crop.Yield=crop.Category=="Bushes" and tuning.BushYield or tuning.TreeYield
			crop.Harvests=crop.Category=="Bushes" and tuning.BushHarvests or tuning.TreeHarvests
			crop.UnlockPrice=prices.Buy
			crop.PlantPrice=prices.Plant
			crop.Price=prices.Plant
			crop.UnitPrice=prices.Sell
		end
		for _,category in catalog.Categories do
			for _,crop in catalog.Order[category] do
				local minimum=0
				crop.GrowLevel={
					Min=Config.FarmGrainGrowLevelMinimums[crop.Id] or minimum,
					Max=Config.FarmGrainGrowLevelMaximums[crop.Id] or Config.FarmGrowLevelMaximum,
				}
			end
		end
	end
end
return Config
