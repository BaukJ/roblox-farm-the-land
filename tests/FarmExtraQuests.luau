local fs=require("@lune/fs")
local serde=require("@lune/serde")
local rules=require("../src/FarmExtraQuestRules")
local day=20300
local grants=0
local stock={Value=0}
local core={
	FarmExtraQuestRules=rules,
	Rules={BagUsed=function(p)return p.Used end},
	Progression={Capacity=function(p)return p.Capacity end},
	FarmCatalog={Crops={Wheat={Id="Wheat",Category="Grains"}},FormatCoins=tostring},
	Config={CashMax=10^6},
	FarmSale={Quote=function(data,crop,n) assert(crop.Id=="Wheat");return data.SellPrice*n end},
	DailyRewards={Day=function(now)return math.floor(now/86400) end},
	ProfileStore={GrantReward=function(_,grant) if grant() then grants+=1;return true end;return false end},
}
local chunk=assert(loadstring(fs.readFile("src/FarmExtraQuests.lua")))
setfenv(chunk,setmetatable({
	game={ReplicatedStorage={Mining=core},GetService=function()return {JSONEncode=function(_,v)return serde.encode("json",v)end}end},
	script={Parent=core}, require=function(value)return value end,
	os={time=function()return day*86400 end},
},{__index=getfenv()}))
local extra=chunk()
local attrs={Gems=0}
local p={Used=0,Capacity=30,leaderstats={Cash={Value=0}},FarmBag={FindFirstChild=function(_,key)assert(key=="Produce:Wheat");return stock end}}
function p:GetAttribute(key)return attrs[key]end
function p:SetAttribute(key,value)attrs[key]=value end
local data={Crops={},SellPrice=5}
local availability={Grains=1,Capacity=30,Delivery={{Id="Wheat",Name="wheat",Target=50}}}
local function context()return availability end
local function take(id,n) assert(id=="Wheat" and stock.Value>=n);stock.Value-=n;p.Used-=n end
local function claim(id,onDay) return extra.Claim(p,data,id,onDay or day,context,take,function()return true end) end
assert(extra.Start(p,data,function()return nil end,context) and not data.ExtraQuests)
extra.Start(p,data,function()return day end,context)
local state=data.ExtraQuests
assert(state.Day==day and #state.Rows==3 and state.Next==4)
local delivery
for _,row in state.Rows do
	assert(row.Kind~="PlantTree" and row.Kind~="PlantBush" and row.Kind~="MixedGrains")
	if row.Crop then delivery=row end
end
assert(delivery and delivery.Target==30)
assert(rules.Description(delivery)=="Send 30 wheat (taken from your bag when you claim)")
delivery.Text="Give 30 wheat"
delivery.Reward={Gems=3}
extra.Sync(p,data)
for _,row in serde.decode("json",attrs.ExtraQuestJournal).Rows do
	if row.Id==delivery.Id then
		assert(row.Reward.Coins==300 and not row.Reward.Gems,"Existing cards use the cash quote")
		assert(row.Text=="Send 30 wheat (taken from your bag when you claim)","Existing cards use the updated delivery wording")
	end
end
stock.Value=29;p.Used=29
claim(delivery.Id)
assert(stock.Value==29 and state.Completed==0,"An incomplete hand-in spends nothing")
stock.Value=30;p.Used=30
claim(delivery.Id,day-1)
assert(stock.Value==30 and state.Completed==0,"Stale cards cannot claim a current quest")
data.SellPrice=6
p.leaderstats.Cash.Value=core.Config.CashMax-100
claim(delivery.Id)
local gems=attrs.Gems
assert(gems==0 and p.leaderstats.Cash.Value==core.Config.CashMax and attrs.GoldCredit==260)
assert(stock.Value==0 and state.Completed==1 and #state.Rows==3 and state.Next==5)
assert(state.Rows[3].Kind~="Delivery","A hand-in cannot immediately release another delivery")
claim(delivery.Id)
assert(attrs.Gems==gems and attrs.GoldCredit==260 and stock.Value==0 and state.Completed==1)
p.leaderstats.Cash.Value=0

local advanced={Grains=4,Capacity=60,Trees=true,Bushes=true,WateringUses=18,MixedCrops=true,
	Delivery={{Id="Wheat",Name="wheat",Target=50},{Id="Apple",Name="apples",Target=20}}}
assert(rules.Next(3,advanced,{}).Kind=="PlantTree")
assert(rules.Next(4,advanced,{}).Kind=="PlantBush")
assert(rules.Next(5,advanced,{}).Crop=="Apple" and rules.Next(5,advanced,{}).Target==20)
local variety=rules.Next(8,advanced,{},nil,true)
assert(rules.Record(variety,"HarvestVariety",1,"Wheat"))
assert(not rules.Record(variety,"HarvestVariety",1,"Wheat"))
assert(rules.Record(variety,"HarvestVariety",1,"Barley") and variety.Progress==2)

local supplyKinds={}
local itemShopQuests=0
while #state.Rows>0 do
	local quest=state.Rows[1]
	if quest.Kind=="ItemShopGems" then itemShopQuests+=1 end
	if not quest.Crop then quest.Progress=quest.Target end
	local previous=state.Completed
	if quest.Crop then stock.Value=quest.Target;p.Used=quest.Target else p.Used=0 end
	local item=quest.Reward and quest.Reward.Item
	if item then
		p.Used=p.Capacity
		claim(quest.Id)
		assert(state.Completed==previous,"A full Bag leaves a supply reward available")
		p.Used=0
	end
	if item then supplyKinds[item]=true end
	claim(quest.Id)
	assert(state.Completed==previous+1)
	assert(#state.Rows==math.min(3,rules.Total-state.Completed))
end
assert(state.Completed==30 and supplyKinds.EnergyFudge and attrs.EnergyFudge>=2)
assert(itemShopQuests==1 and state.ItemShopQuestIssued,"The Items quest appears exactly once even with limited crop options")
local advancedSupplies={}
for i=1,rules.Total do
	local reward=rules.Next(i,advanced,{},nil,i>6).Reward
	if reward and reward.Item then advancedSupplies[reward.Item]=true end
end
assert(advancedSupplies.Bread and advancedSupplies.Cake and advancedSupplies.EnergyDrinks and advancedSupplies.SuperBoosts and advancedSupplies.EnergyFudge)
assert(rules.Next(29,advanced,{},nil,false).Kind=="ItemShopGems","An in-progress older list can still issue its Items quest")
advanced.SaleKinds=5
advanced.FarmerSales=true
advanced.FireFarmer=true
local function objective(index,kind)
	local row=rules.Next(index,advanced,{},nil,true)
	assert(row.Kind==kind)
	return row
end
local mixed=objective(14,"MixedSale")
assert(mixed.Target>=2 and mixed.Target<=5)
assert(not rules.Record(mixed,"MixedSale",mixed.Target-1))
assert(not rules.Record(mixed,"MixedSale",1) and mixed.Progress==0,"Separate sales cannot be combined")
assert(rules.Record(mixed,"MixedSale",mixed.Target+1) and mixed.Progress==mixed.Target)
local floor=objective(18,"FloorCoins")
assert(floor.Target>=1 and floor.Target<=5)
local deposit=objective(29,"BinDeposit")
assert(deposit.Target>=3 and deposit.Target<=10)
assert(rules.Record(deposit,"BinDeposit",2) and deposit.Progress==2)
assert(rules.Record(deposit,"BinDeposit",10) and deposit.Progress==deposit.Target)
local water=objective(10,"Water")
assert(rules.Description(water)=="Water 13 plants")
assert(rules.Record(water,"Water",1,"Wheat") and rules.Record(water,"Water",1,"Wheat") and water.Progress==2)
for index,kind in {[7]="ReplantGrains",[15]="HarvestBushes",[19]="HarvestTrees",[20]="FarmerSales",[23]="FireFarmer",[25]="VisitWindmill"} do
	local row=objective(index,kind)
	assert(rules.Record(row,kind,1) and row.Progress==1)
end
advanced.FarmerSales=false
advanced.FireFarmer=false
assert(rules.Next(20,advanced,{},nil,true).Kind~="FarmerSales")
assert(rules.Next(23,advanced,{},nil,true).Kind~="FireFarmer")
gems=attrs.Gems
claim("Finale");claim("Finale")
assert(attrs.Gems==gems+100 and state.FinalClaimed)
local previousGrants=grants
day+=1
claim("Finale",day-1)
assert(not data.ExtraQuests and grants==previousGrants)
extra.Sync(p,data)
assert(not attrs.ExtraQuestJournal)
extra.Start(p,data,function()return nil end,context)
assert(not data.ExtraQuests,"New dailies must be claimed before starting another set")
extra.Start(p,data,function()return day end,context)
assert(data.ExtraQuests.Completed==0 and #data.ExtraQuests.Rows==3)
local nextDay=data.ExtraQuests
stock.Value=5;p.Used=5
local balance=attrs.Gems
local wallet=p.leaderstats.Cash.Value
local _,first=extra.CompleteNext(p,data)
local _,second=extra.CompleteNext(p,data)
assert(first and second and nextDay.Rows[1].Progress==nextDay.Rows[1].Target)
local adminDelivery=nextDay.Rows[2]
assert(adminDelivery.Crop=="Wheat" and adminDelivery.Progress==adminDelivery.Target)
assert(rules.Description(adminDelivery)=="Send 30 wheat","Admin-completed deliveries leave produce in the bag")
assert(stock.Value==5 and attrs.Gems==balance and nextDay.Completed==0,"Admin completion moves no produce and grants no reward")
claim(adminDelivery.Id)
assert(stock.Value==5 and attrs.Gems==balance and p.leaderstats.Cash.Value==wallet+2*data.SellPrice*adminDelivery.Target and nextDay.Completed==1)
print("PASS: extra opt-in, adaptive options, three-at-a-time progression, hand-ins, all rewards, and next-day reset")
