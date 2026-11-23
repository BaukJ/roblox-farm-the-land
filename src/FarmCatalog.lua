local Catalog = { StartingCoins = 10, Crops = {}, Categories = {"Grains", "Bushes", "Saplings"}, Order = {Grains = {}, Bushes = {}, Saplings = {}} }

local harvestCounts={Grains=2,Bushes=3,Saplings=4}

local function add(category, id, name, produce, price, grow, ripen, yield, divisor, color)
	local harvests=harvestCounts[category]
	local crop = {
		Id = id, Category = category, Name = name, Produce = produce, Price = price * 10,
		Grow = grow, Ripen = ripen, Yield = yield, Harvests = harvests,
		UnitPrice = price * 10 / divisor, Color = color,
	}
	if category=="Grains" then
		crop.Name="Bag of "..produce:lower().." seeds"
	else
		crop.UnitPrice=math.max(crop.UnitPrice,math.ceil(crop.Price*1.25/(yield*harvests)))
	end
	Catalog.Crops[id] = crop
	table.insert(Catalog.Order[category], crop)
end

add("Grains", "Wheat", "Wheat seed", "Wheat", 1, 12, 5, 4, 2, "ECD17A")
add("Grains", "Barley", "Barley seed", "Barley", 5, 23, 8, 5, 2, "C8BA69")
add("Grains", "Oats", "Oat seed", "Oats", 25, 39, 11, 5, 2, "E8CCA4")
add("Grains", "Rye", "Rye seed", "Rye", 125, 57, 14, 6, 2, "A9B16F")
add("Grains", "Rice", "Rice seed", "Rice", 625, 75, 18, 6, 2, "D7E2B3")
add("Grains", "Millet", "Millet seed", "Millet", 3125, 95, 21, 7, 2, "F1BD53")
add("Grains", "Corn", "Corn seed", "Corn", 15625, 115, 24, 7, 2, "FFBB43")
add("Grains", "Sorghum", "Sorghum seed", "Sorghum", 78125, 140, 30, 8, 2, "C95E4C")
add("Grains", "Teff", "Teff seed", "Teff", 390625, 165, 33, 8, 2, "BB805C")
add("Grains", "Quinoa", "Quinoa seed", "Quinoa", 1953125, 185, 37, 9, 2, "EE9784")
add("Grains", "Amaranth", "Amaranth seed", "Amaranth", 9765625, 205, 42, 9, 2, "B45B8D")
add("Grains", "GoldenCorn", "Golden corn seed", "Golden corn", 48828125, 224, 46, 10, 2, "FFD966")
add("Grains", "SunRice", "Sun rice seed", "Sun rice", 244140625, 242, 50, 10, 2, "FFF1BD")
add("Grains", "MoonMillet", "Moon millet seed", "Moon millet", 1220703125, 260, 56, 10, 2, "AEC8F7")

-- Base coins from selling one harvest, as a percentage of the seed bag price.
-- Later grains pay off by replanting a portion of the harvest.
local grainRecovery={
	Oats=120, Rye=95, Rice=80, Millet=69, Corn=59, Sorghum=51,
	Teff=44, Quinoa=38, Amaranth=33, GoldenCorn=28, SunRice=24, MoonMillet=20,
}
for id,percent in grainRecovery do
	local grain=Catalog.Crops[id]
	grain.UnitPrice=grain.Price*percent/(100*grain.Yield)
end

add("Bushes", "Blueberry", "Blueberry bush", "Blueberry", 40, 55, 12, 4, 7, "667AD0")
add("Bushes", "Raspberry", "Raspberry bush", "Raspberry", 200, 75, 17, 4, 9, "D44871")
add("Bushes", "Blackberry", "Blackberry bush", "Blackberry", 1000, 100, 21, 5, 13, "734B83")
add("Bushes", "Gooseberry", "Gooseberry bush", "Gooseberry", 5000, 135, 25, 5, 15, "B4CC67")
add("Bushes", "Redcurrant", "Redcurrant bush", "Redcurrant", 25000, 180, 31, 6, 20, "EB5C54")
add("Bushes", "Elderberry", "Elderberry bush", "Elderberry", 125000, 235, 37, 6, 24, "585080")
add("Bushes", "GoldenCurrant", "Golden currant bush", "Golden currant", 625000, 305, 44, 7, 31, "F2B54C")
add("Bushes", "Honeyberry", "Honeyberry bush", "Honeyberry", 3125000, 395, 52, 8, 38, "6885B4")

add("Saplings", "Apple", "Apple sapling", "Apple", 1000, 260, 28, 4, 12, "E95A54")
add("Saplings", "Pear", "Pear sapling", "Pear", 10000, 350, 32, 5, 18, "D1CD68")
add("Saplings", "Orange", "Orange sapling", "Orange", 100000, 450, 38, 6, 26, "FF9B45")
add("Saplings", "Peach", "Peach sapling", "Peach", 1000000, 565, 47, 7, 36, "FFB18E")
add("Saplings", "Plum", "Plum sapling", "Plum", 10000000, 680, 55, 8, 50, "AA6CC2")
add("Saplings", "Cherry", "Cherry sapling", "Cherry", 100000000, 810, 64, 8, 65, "C83D59")
add("Saplings", "Mango", "Mango sapling", "Mango", 1000000000, 950, 72, 9, 72, "F4A95A")
add("Saplings", "Starfruit", "Starfruit sapling", "Starfruit", 10000000000, 1100, 82, 10, 90, "FFE477")

Catalog.RebirthMinimum=10000000
Catalog.BonusMaxRank=60
Catalog.BonusAttributes={Price="SellBonus_",Yield="YieldBonus_"}
function Catalog.Yield(crop,rank)
	return crop.Yield+(rank or 0)
end
function Catalog.RebirthTokens(earnedCoins)
	if earnedCoins<Catalog.RebirthMinimum then return 0 end
	return math.floor(5*(earnedCoins/Catalog.RebirthMinimum)^.55)
end
function Catalog.BonusCost(rank,kind)
	return math.ceil((kind=="Yield" and 3 or 2)*1.65^rank)
end
function Catalog.Round(value)
	return math.round(value)
end
function Catalog.UnitPrice(crop,rank)
	return Catalog.Round(crop.UnitPrice*(1+.1*(rank or 0)))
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
