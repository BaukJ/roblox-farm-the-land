local Catalog = { StartingCoins = 10, Crops = {}, Categories = {"Grains", "Bushes", "Saplings", "Candy"}, Order = {Grains = {}, Bushes = {}, Saplings = {}, Candy = {}} }

local baseYields={Grains=2,Bushes=3,Saplings=4}

local function add(category, id, name, produce, price, harvests, color)
	local yield=baseYields[category]
	local crop = {
		Id = id, Category = category, Name = name, Produce = produce, Price = price,
		Yield = yield, Harvests = harvests,
		UnitPrice = price / 2, Color = color,
	}
	if category=="Grains" then
		crop.Name="Bag of "..produce:lower().." seeds"
	else
		-- Spread the lifetime sale value across the full harvest count.
		crop.UnitPrice=crop.Price*(category=="Bushes" and 1.9 or 2.4)/(yield*harvests)
	end
	Catalog.Crops[id] = crop
	table.insert(Catalog.Order[category], crop)
end

add("Grains", "Wheat", "Wheat seed", "Wheat", 10, 1, "ECD17A")
add("Grains", "Barley", "Barley seed", "Barley", 60, 1, "C8BA69")
add("Grains", "Oats", "Oat seed", "Oats", 360, 1, "E8CCA4")
add("Grains", "Rye", "Rye seed", "Rye", 2160, 1, "A9B16F")
add("Grains", "Rice", "Rice seed", "Rice", 12960, 1, "D7E2B3")
add("Grains", "Millet", "Millet seed", "Millet", 77760, 1, "F1BD53")
add("Grains", "Corn", "Corn seed", "Corn", 544320, 1, "FFBB43")
add("Grains", "Sorghum", "Sorghum seed", "Sorghum", 3810240, 1, "C95E4C")
add("Grains", "Teff", "Teff seed", "Teff", 26671680, 1, "BB805C")
add("Grains", "Quinoa", "Quinoa seed", "Quinoa", 186701760, 1, "EE9784")
add("Grains", "Amaranth", "Amaranth seed", "Amaranth", 1493614080, 1, "B45B8D")
add("Grains", "GoldenCorn", "Golden corn seed", "Golden corn", 11948912640, 1, "FFD966")
add("Grains", "SunRice", "Sun rice seed", "Sun rice", 95591301120, 1, "FFF1BD")
add("Grains", "MoonMillet", "Moon millet seed", "Moon millet", 764730408960, 1, "AEC8F7")

-- Base coins from selling one harvest, as a percentage of the seed bag price.
-- Later grains can multiply through replanting.
local grainRecovery={
	Oats=90, Rye=78, Rice=67, Millet=57, Corn=47, Sorghum=39,
	Teff=32, Quinoa=26, Amaranth=21, GoldenCorn=17, SunRice=14, MoonMillet=11,
}
for id,percent in grainRecovery do
	local grain=Catalog.Crops[id]
	grain.UnitPrice=grain.Price*percent/(100*grain.Yield)
end

add("Bushes", "Blueberry", "Blueberry bush", "Blueberry", 5000, 3, "667AD0")
add("Bushes", "Raspberry", "Raspberry bush", "Raspberry", 25000, 6, "D44871")
add("Bushes", "Boysenberry", "Boysenberry bush", "Boysenberry", 125000, 7, "A25D7C")
add("Bushes", "Blackberry", "Blackberry bush", "Blackberry", 625000, 4, "734B83")
add("Bushes", "Gooseberry", "Gooseberry bush", "Gooseberry", 3125000, 8, "B4CC67")
add("Bushes", "Blackcurrant", "Blackcurrant bush", "Blackcurrant", 15625000, 4, "625492")
add("Bushes", "Redcurrant", "Redcurrant bush", "Redcurrant", 78125000, 5, "EB5C54")
add("Bushes", "Salmonberry", "Salmonberry bush", "Salmonberry", 390625000, 8, "F29068")
add("Bushes", "Elderberry", "Elderberry bush", "Elderberry", 1953125000, 10, "585080")
add("Bushes", "GoldenCurrant", "Golden currant bush", "Golden currant", 9765625000, 7, "F2B54C")
add("Bushes", "Huckleberry", "Huckleberry bush", "Huckleberry", 48828125000, 6, "595FA5")
add("Bushes", "Honeyberry", "Honeyberry bush", "Honeyberry", 244140625000, 9, "6885B4")

add("Saplings", "Apple", "Apple sapling", "Apple", 1000000, 10, "E95A54")
add("Saplings", "Pear", "Pear sapling", "Pear", 3500000, 15, "D1CD68")
add("Saplings", "Apricot", "Apricot sapling", "Apricot", 12000000, 11, "FFB767")
add("Saplings", "Orange", "Orange sapling", "Orange", 41000000, 12, "FF9B45")
add("Saplings", "Lychee", "Lychee sapling", "Lychee", 142000000, 17, "DA7486")
add("Saplings", "Peach", "Peach sapling", "Peach", 489000000, 18, "FFB18E")
add("Saplings", "Plum", "Plum sapling", "Plum", 1690000000, 14, "AA6CC2")
add("Saplings", "Pomegranate", "Pomegranate sapling", "Pomegranate", 5830000000, 13, "B84858")
add("Saplings", "Cherry", "Cherry sapling", "Cherry", 20100000000, 20, "C83D59")
add("Saplings", "Mango", "Mango sapling", "Mango", 69400000000, 16, "F4A95A")
add("Saplings", "Guava", "Guava sapling", "Guava", 239000000000, 18, "82B560")
add("Saplings", "Starfruit", "Starfruit sapling", "Starfruit", 826000000000, 19, "FFE477")

local timingRanges={
	Grains={8,600,3,120},
	Bushes={55,1800,12,300},
	Saplings={260,3600,28,900},
}
for category,range in timingRanges do
	local crops=Catalog.Order[category]
	local growStart,growEnd,ripenStart,ripenEnd=table.unpack(range)
	for index,crop in crops do
		local progress=(index-1)/(#crops-1)
		crop.Grow=math.round(growStart*(growEnd/growStart)^progress)
		crop.Ripen=math.round(ripenStart*(ripenEnd/ripenStart)^progress)
	end
end

-- Later bushes keep their own timings so the earlier crops retain their pacing.
add("Bushes", "Lingonberry", "Lingonberry bush", "Lingonberry", 390625000000, 7, "DF394C")
add("Bushes", "Cloudberry", "Cloudberry bush", "Cloudberry", 625000000000, 9, "FFAD3C")
add("Bushes", "SeaBuckthorn", "Sea buckthorn bush", "Sea buckthorn", 975000000000, 10, "EF792B")
Catalog.Crops.Lingonberry.Grow, Catalog.Crops.Lingonberry.Ripen = 1950, 325
Catalog.Crops.Cloudberry.Grow, Catalog.Crops.Cloudberry.Ripen = 2120, 350
Catalog.Crops.SeaBuckthorn.Grow, Catalog.Crops.SeaBuckthorn.Ripen = 2300, 380
for _,entry in {
	{"Moonberry","Moonberry bush","Moonberry",2480,410,8,"BFD9FF"},
	{"Emberberry","Emberberry bush","Emberberry",2660,440,10,"FF6A21"},
} do
	local id,name,produce,grow,ripen,harvests,color=table.unpack(entry)
	add("Bushes",id,name,produce,1,harvests,color)
	Catalog.Crops[id].Grow,Catalog.Crops[id].Ripen=grow,ripen
end

-- Add endgame crops above the core tiers without retiming existing plants.
-- Their prices and returns come from Catalog.Pacing below.
for _,entry in {
	{"CrimsonSpelt","Crimson Spelt",635,127,"E17875"},
	{"OpalSorghum","Opal Sorghum",680,136,"BAE5DA"},
	{"DragonAmaranth","Dragon Amaranth",725,145,"D570BD"},
} do
	local id,name,grow,ripen,color=table.unpack(entry)
	add("Grains",id,name,name,1,1,color)
	Catalog.Crops[id].Grow,Catalog.Crops[id].Ripen=grow,ripen
end

for _,entry in {
	{"BloodOrange","Blood Orange",3820,925,18,"F48248"},
	{"BlackSapote","Black Sapote",4050,950,19,"9C9F50"},
	{"IceCreamBean","Ice Cream Bean",4280,975,20,"BDCF70"},
	{"CrystalPear","Crystal Pear",4500,1000,18,"9FE3FF"},
	{"DragonFruit","Dragon Fruit",4720,1025,20,"E2358C"},
} do
	local id,name,grow,ripen,harvests,color=table.unpack(entry)
	add("Saplings",id,name.." sapling",name,1,harvests,color)
	local crop=Catalog.Crops[id]
	crop.Grow,crop.Ripen=grow,ripen
end

-- The apex tree: a 4x4 giant that costs more than anything else and pays accordingly. Its price comes
-- from Catalog.Pacing.Apex, and it stays out of the tree ladder.
add("Saplings","EclipseTree","Eclipse Tree sapling","Eclipse fruit",1,25,"FFC93C")
do
	local apex=Catalog.Crops.EclipseTree
	apex.Grow,apex.Ripen,apex.Footprint,apex.Yield,apex.Apex=5400,1150,4,8,true
end

-- Keep the opening crops quick, then lengthen later Grow phases by rank. Ripen stays
-- independently tuned, so the player's harvest cadence remains unchanged.
local function roundedGrowTime(seconds)
	local step
	if seconds>60*60 then step=10*60
	elseif seconds>30*60 then step=5*60
	elseif seconds>10*60 then step=60
	elseif seconds>5*60 then step=30
	elseif seconds>60 then step=10
	elseif seconds>30 then step=5
	else step=1 end
	local rounded=math.round(seconds/step)*step
	local nearestHour=math.round(rounded/3600)*3600
	if nearestHour>=3600 and math.abs(rounded-nearestHour)<=10*60 then return nearestHour end
	return rounded
end
local function growTo(category,fromId,toId,targetGrow)
	local crops=Catalog.Order[category]
	local from,to
	for index,crop in crops do
		if crop.Id==fromId then from=index end
		if crop.Id==toId then to=index end
	end
	assert(from and to and to>from,"invalid crop growth range")
	local start=crops[from].Grow
	for index=from+1,to do
		local crop=crops[index]
		local progress=(index-from)/(to-from)
		crop.Grow=roundedGrowTime(start*(targetGrow/start)^progress)
	end
end
Catalog.Crops.Wheat.Grow=6
growTo("Grains","Oats","DragonAmaranth",3*60*60)
growTo("Bushes","Boysenberry","Emberberry",6*60*60)
growTo("Saplings","Apricot","DragonFruit",10*60*60)
Catalog.Crops.EclipseTree.Grow=12*60*60

-- Pacing beyond the ~10M tier. Items at and below Apricot, Blackcurrant and Teff keep their prices and
-- returns. Above them each category climbs its own price ladder, offset so that the next bush or tree
-- is often affordable before the next grain. The step between neighbours grows exponentially: it starts
-- at Ratio and grows by a constant factor, ending either at EndRatio or at the chosen EndPrice, so the
-- final jump is the steepest.
-- Sales also repay less of a crop's price the higher it sits, so without rebirth upgrades each step up
-- takes hours. A crop at full price rank sells for ~100x.
Catalog.Pacing={
	CurveStart=1e7, Falloff=.35, Floor=.02,
	GrainRecoveryDecay=.75, GrainRecoveryFloor=.002,
	Ladders={
		{Category="Grains",From="Teff",Ratio=7,EndRatio=5000},
		{Category="Bushes",From="Blackcurrant",Ratio=5.5,EndPrice=6e24},
		{Category="Saplings",From="Apricot",Ratio=3.5,EndPrice=2.5e24},
	},
	-- The Eclipse Tree costs this many times the last grain; its lifetime sales are Multiple times its price.
	Apex={Id="EclipseTree",Over="DragonAmaranth",Ratio=5000,Multiple=3},
}
function Catalog.Reprice()
	local pacing=Catalog.Pacing
	local function threeFigures(value)
		local scale=10^(math.floor(math.log10(value))-2)
		return math.floor(value/scale+.5)*scale
	end
	local function share(price)
		return math.max(pacing.Floor,math.min(1,(pacing.CurveStart/price)^pacing.Falloff))
	end
	local lifetimeSales={Bushes=1.9,Saplings=2.4}
	for _,ladder in pacing.Ladders do
		local crops={}
		for _,crop in Catalog.Order[ladder.Category] do
			if not crop.Apex then table.insert(crops,crop) end
		end
		local from
		for index,crop in crops do if crop.Id==ladder.From then from=index end end
		local steps=#crops-from
		local price,recovery=crops[from].Price,ladder.Category=="Grains" and crops[from].UnitPrice*crops[from].Yield/crops[from].Price
		-- Each step multiplies the previous ratio by the same factor.
		local logGrowth
		if ladder.EndRatio then
			logGrowth=math.log(ladder.EndRatio/ladder.Ratio)/(steps-1)
		else
			logGrowth=(math.log(ladder.EndPrice/price)-steps*math.log(ladder.Ratio))*2/(steps*(steps-1))
		end
		for index=from+1,#crops do
			local crop=crops[index]
			price*=ladder.Ratio*math.exp(logGrowth*(index-from-1))
			crop.Price=threeFigures(price)
			if ladder.Category=="Grains" then
				recovery=math.max(pacing.GrainRecoveryFloor,recovery*pacing.GrainRecoveryDecay)
				crop.UnitPrice=crop.Price*recovery/crop.Yield
			else
				local multiple=1+(lifetimeSales[ladder.Category]-1)*share(crop.Price)
				crop.UnitPrice=crop.Price*multiple/(crop.Yield*crop.Harvests)
			end
		end
	end
	local apex=pacing.Apex
	if apex then
		local crop=Catalog.Crops[apex.Id]
		crop.Price=threeFigures(Catalog.Crops[apex.Over].Price*apex.Ratio)
		crop.UnitPrice=crop.Price*apex.Multiple/(crop.Yield*crop.Harvests)
	end
end
Catalog.Reprice()

for _,category in {"Grains","Bushes","Saplings"} do
	for index,crop in Catalog.Order[category] do crop.Tier=index end
end

-- Jingles' candy crops. Their harvest is paid in candy canes, which never enter the Bag.
-- Category picks the footprint and art rules; they live in their own Candy list, away from the stalls.
local function candy(category,id,name,price,grow,ripen,yield,harvests)
	local crop={Id=id,Category=category,Name=name,Produce="Candy cane",Price=0,CandyPrice=price,Candy=true,
		Yield=yield,Harvests=harvests,UnitPrice=0,Color="D8283A",Grow=grow,Ripen=ripen}
	Catalog.Crops[id]=crop
	table.insert(Catalog.Order.Candy,crop)
end
candy("Grains","CandyCane","Candy-cane seed",1,0,180,3,1)
candy("Bushes","CandyBush","Candy-cane bush",100,600,120,10,25)
candy("Saplings","CandyForest","Candy-cane forest",10000,0,1200,15000,1)

-- Jingles' giant winter tree is bought with candy canes and pays Gems directly.
local christmasGemTree={Id="ChristmasGemTree",Category="Saplings",Name="Christmas Gem Tree",Produce="Christmas Gem Tree",
	Price=0,CandyPrice=100000,Candy=true,Gem=true,Footprint=4,Yield=20,GemYield=20,Harvests=50,UnitPrice=0,
	Color="2F7451",Grow=24*60*60,Ripen=300}
Catalog.Crops.ChristmasGemTree=christmasGemTree
table.insert(Catalog.Order.Candy,christmasGemTree)

-- Pip's two watering can offers. They depend only on the seed (the hour), so every player on every
-- server sees the same two. The first can is traded for a stack of one crop and is always one of the
-- first TradeCans cans, so the rest of the cans need Gems. The second is any can at half price.
Catalog.PedlarTradeCans=5
Catalog.PedlarTradeCounts={5,8,10,12,15}
function Catalog.PedlarOffer(seed,canOrder)
	local state=(math.floor(seed)*7919+13)%2147483646+1
	local function roll(limit)
		state=state*48271%2147483647
		return 1+state%limit
	end
	roll(1000)
	local crops={}
	for _,category in {"Grains","Bushes","Saplings"} do
		for _,crop in Catalog.Order[category] do table.insert(crops,crop) end
	end
	local tradeIndex=roll(math.min(Catalog.PedlarTradeCans,#canOrder))
	local crop=crops[roll(#crops)]
	return {
		TradeCan=canOrder[tradeIndex],Crop=crop.Id,Count=Catalog.PedlarTradeCounts[tradeIndex],
		HalfCan=canOrder[roll(#canOrder)],
	}
end

function Catalog.CropTime(now,wetAt,source)
	return wetAt and now+math.clamp(now-wetAt,0,source.Duration)*(source.Multiplier-1) or now
end

function Catalog.RealCropTime(target,wetAt,source)
	if not wetAt or target<=wetAt then return target end
	local accelerated=math.min(source.Duration,(target-wetAt)/source.Multiplier)
	return target-accelerated*(source.Multiplier-1)
end

function Catalog.Water(entry,now,key,sources)
	local previous=sources[entry.WetSource]
	if entry.WetAt and now<entry.WetAt+previous.Duration then return false end
	local elapsed=Catalog.CropTime(now,entry.WetAt,previous)-now
	if now+elapsed>=entry.ReadyAt then return false end
	entry.Started-=elapsed
	entry.GrowAt-=elapsed
	entry.ReadyAt-=elapsed
	entry.WetAt=now
	entry.WetSource=key
	return true
end

Catalog.RebirthMinimum=10000000
Catalog.BonusMaxRank=60
-- Sale price ranks: +50% each up to +1,000% (rank 20), then +500% each up to +10,000% (rank 38).
Catalog.PriceRankSteps={{Ranks=20,Percent=50},{Ranks=18,Percent=500}}
Catalog.PriceMaxRank=38
Catalog.BonusAttributes={Price="SellBonus_",Yield="YieldBonus_",Harvest="HarvestBonus_"}
Catalog.BonusFields={Price="Bonuses",Yield="YieldBonuses",Harvest="HarvestBonuses"}
local harvestCaps={Grains=2,Bushes=5,Saplings=10}
Catalog.GlobalSaleMaxRank=200
Catalog.GlobalSaleAttribute="GlobalSaleRank"

function Catalog.BonusCap(crop,kind)
	if kind=="Harvest" then return crop.Candy and 0 or harvestCaps[crop.Category] end
	return kind=="Price" and Catalog.PriceMaxRank or Catalog.BonusMaxRank
end
-- Total sale price increase, in percent, at a price rank.
function Catalog.PricePercent(rank)
	local percent,remaining=0,math.clamp(math.floor(rank or 0),0,Catalog.PriceMaxRank)
	for _,step in Catalog.PriceRankSteps do
		local used=math.min(remaining,step.Ranks)
		percent+=used*step.Percent
		remaining-=used
	end
	return percent
end
function Catalog.Harvests(crop,rank)
	return crop.Harvests+math.clamp(rank or 0,0,Catalog.BonusCap(crop,"Harvest"))
end
function Catalog.GlobalSaleCost(rank)
	return math.ceil(20*1.065^rank)
end
function Catalog.GlobalSalePercent(rank)
	return math.clamp(rank or 0,0,Catalog.GlobalSaleMaxRank)/2
end
-- The Buy stall bonus mirrors the Sell stall one: each rank adds 0.5% buying power, up to +100%, so
-- seeds and saplings cost 200/(200+rank) of their price.
Catalog.BuyStallAttribute="BuyStallRank"
function Catalog.BuyStallPrice(price,rank)
	local clamped=math.clamp(rank or 0,0,Catalog.GlobalSaleMaxRank)
	return math.max(1,math.round(price*200/(200+clamped)))
end
function Catalog.BuyPrice(crop,rank)
	return crop and Catalog.BuyStallPrice(crop.Price,rank) or 0
end
-- What the player holds of the stalls' crops, at their buy prices: plantable bag items and planted crops.
function Catalog.HoldingsValue(player)
	local total=0
	local bag=player:FindFirstChild("FarmBag")
	if bag then
		for _,stock in bag:GetChildren() do
			local crop=Catalog.Plantable(stock.Name)
			if crop and stock.Value>0 then total+=stock.Value*crop.Price end
		end
	end
	local planted=player:GetAttribute("FarmPlantedHoldingsValue")
	if type(planted)=="number" then
		total+=planted
	else
		local save=player:FindFirstChild("FarmSave")
		if save and save.Value~="" then
			local ok,data=pcall(game:GetService("HttpService").JSONDecode,game:GetService("HttpService"),save.Value)
			if ok and type(data)=="table" and type(data.Crops)=="table" then
				for _,entry in data.Crops do
					local crop=type(entry)=="table" and Catalog.Crops[entry.Kind]
					if crop then total+=crop.Price end
				end
			end
		end
	end
	return total
end
-- Gem coin chests scale with coins earned since the latest rebirth, not the current wallet or crops.
Catalog.ChestMultiplier={SmallCoinChest=1,LargeCoinChest=10}
Catalog.ChestMinimum={SmallCoinChest=5000,LargeCoinChest=50000}
function Catalog.ChestCoins(kind,rebirthEarned)
	local multiplier=Catalog.ChestMultiplier[kind]
	if not multiplier then return 0 end
	return math.max(Catalog.ChestMinimum[kind],math.ceil(multiplier*math.max(0,rebirthEarned or 0)))
end
function Catalog.SaleAmount(basePrice,quantity,globalRank)
	local rank=math.clamp(globalRank or 0,0,Catalog.GlobalSaleMaxRank)
	return math.round(basePrice*quantity*(200+rank)/200)
end
function Catalog.Yield(crop,rank)
	return crop.Yield+(rank or 0)
end
function Catalog.RebirthTokens(earnedCoins)
	if earnedCoins<Catalog.RebirthMinimum then return 0 end
	return math.floor(5*(earnedCoins/Catalog.RebirthMinimum)^.55)
end
-- Better crops cost more Rebirth Tokens to improve: each crop in a list costs double the one before it,
-- starting from the first crop. Candy crops have no ranks.
function Catalog.TierCost(crop)
	return crop and crop.Tier and 2^(crop.Tier-1) or 1
end
function Catalog.BonusCost(rank,kind,crop)
	local base=kind=="Harvest" and 25*2.6^rank or (kind=="Yield" and 3 or 2)*1.65^rank
	return math.ceil(base*Catalog.TierCost(crop))
end
-- Admin coin grant: five of the most expensive crop, rounded up to a power of ten.
function Catalog.AdminCoins()
	local top=0
	for _,crop in Catalog.Crops do top=math.max(top,crop.Price) end
	return 10^math.ceil(math.log10(top*5)-1e-9)
end
function Catalog.Round(value)
	return math.round(value)
end
function Catalog.UnitPrice(crop,rank)
	return Catalog.Round(crop.UnitPrice*(1+Catalog.PricePercent(rank)/100))
end
function Catalog.FormatCoins(value)
	if value<1000 then return tostring(Catalog.Round(value)) end
	return require(script.Parent.NumberFormat).Compact(value)
end
function Catalog.Item(key)
	if typeof(key)~="string" then return end
	local kind,id=key:match("^(%a+):(%w+)$")
	if kind=="Seed" or kind=="Produce" then return Catalog.Crops[id],kind end
end
function Catalog.Plantable(key)
	local crop,kind=Catalog.Item(key)
	if crop and (kind=="Seed" or crop.Category=="Grains" and kind=="Produce") then return crop,kind end
end
return Catalog
