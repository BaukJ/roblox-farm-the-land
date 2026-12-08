local roblox=require("@lune/roblox")
local SourcePath=require("../tools/SourcePath")
local chunk=assert(loadstring(SourcePath.ConfigText(),"=Config"))
local config=setfenv(chunk,setmetatable(table.clone(roblox),{__index=getfenv()}))()
local order,cans=config.FarmWateringOrder,config.FarmWateringCans
assert(#order==10)
local previous,lastSteady
for index,key in order do
	local can=cans[key]
	assert(can.Uses<=500 and can.Duration<=600,key.." stays within 500 uses and 10 minutes")
	assert(can.Multiplier>=1.5,key)
	-- How much faster the can makes crops grow over its whole life.
	can.Value=can.Uses*(can.Multiplier-1)*can.Duration
	if previous then
		assert(can.Gems>previous.Gems,key.." costs more")
	end
	-- Emberforge is a deliberate burn-quick can: the strongest multiplier of its tier but short-lived.
	if key~="EmberforgeWateringCanUses" then
		if lastSteady then
			assert(can.Multiplier>=lastSteady.Multiplier,key.." never has a weaker multiplier")
			assert(can.Value>lastSteady.Value,key.." is better overall than the can before it")
			if can.Multiplier==lastSteady.Multiplier then
				assert(can.Uses>lastSteady.Uses or can.Duration>lastSteady.Duration,key.." adds uses or time at the same multiplier")
			end
		end
		lastSteady=can
	end
	previous=can
end
local ember=cans.EmberforgeWateringCanUses
assert(ember.Multiplier==4 and ember.Duration==120 and ember.Uses==250)
assert(ember.Multiplier>cans.JadeLotusWateringCanUses.Multiplier and ember.Duration<cans.JadeLotusWateringCanUses.Duration)
local small,large,last=cans[order[1]],cans[order[2]],cans[order[#order]]
assert(small.Multiplier==1.5 and small.Uses==20 and small.Duration==60)
assert(large.Multiplier==1.6 and large.Uses==50 and large.Duration==120)
assert(last.Multiplier==10 and last.Uses==500 and last.Duration==600)
for index=2,#order do assert(cans[order[index]].Uses>cans[order[index-1]].Uses,order[index].." has a larger rounded stack") end
assert(config.FarmCoinScale==1,"coins on the floor are worth 1")
local commerce=require("../src/CommerceConfig")
assert(commerce.Pedlar.Interval==3600 and commerce.Pedlar.Duration==1800,"Pip visits for half an hour, once an hour")
local warehouse=commerce.Products.GemWarehouse
assert(warehouse and warehouse.Gems==30000 and warehouse.Robux==2000 and commerce.GemPackOrder[#commerce.GemPackOrder]=="GemWarehouse")
print("PASS: watering can ladder, floor coins, Pip's hours and the Gem warehouse pack")
