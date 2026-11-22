local Shared = game.ReplicatedStorage.Mining
local Catalog = require(Shared.FarmCatalog)
local Plots = require(Shared.FarmPlots)
local Config = require(Shared.Config)
local Rules = require(Shared.Rules)
local Progression = require(Shared.Progression)
local Sprint = require(script.Parent.SprintService)
local Shop = require(script.Parent.ShopService)
local Quests = require(script.Parent.QuestService)
local Visual = require(script.Parent.FarmVisuals)
local Http = game:GetService("HttpService")
local Analytics = game:GetService("AnalyticsService")
local Farms = {}
if not Shared:FindFirstChild("FarmHarvestFX") then
	local remote=Instance.new("RemoteEvent")
	remote.Name="FarmHarvestFX"
	remote.Parent=Shared
end
local active = {}
local TutorialSteps = {"Joined Farm the Land","Bought wheat seed","Planted wheat","Harvested wheat","Sold wheat"}

local function newData()
	return {Owned=Plots.Start,LayoutVersion=Plots.LayoutVersion,Tutorial=1,Tokens=0,Rebirths=0,Crops={},Drops={},Bonuses={}}
end

local function setState(p, runtime)
	local data = runtime.Data
	p.FarmSave.Value = Http:JSONEncode(data)
	p:SetAttribute("FarmPlotsOwned",data.Owned)
	p:SetAttribute("FarmTutorial",data.TutorialSkipped and 5 or data.Tutorial)
	p:SetAttribute("RebirthTokens",data.Tokens)
	p:SetAttribute("Rebirths",data.Rebirths)
end

local function bunch(p,kind,id)
	return p.FarmBag:FindFirstChild(kind..":"..id)
end

local function tutorial(p, data, step, id)
	if data.TutorialSkipped or id ~= "Wheat" or data.Tutorial ~= step then return end
	data.Tutorial += 1
	local milestone = data.Tutorial
	task.defer(function()
		if not game:GetService("RunService"):IsStudio() then
			pcall(Analytics.LogOnboardingFunnelStepEvent,Analytics,p,milestone,TutorialSteps[milestone])
		end
	end)
end

local function read(p)
	local ok, data = pcall(Http.JSONDecode,Http,p.FarmSave.Value)
	if not ok or type(data) ~= "table" then return newData() end
	data.TutorialSkipped = data.TutorialSkipped == true
	data.Owned = Plots.LoadOwned(math.floor(tonumber(data.Owned) or 0),data.LayoutVersion)
	data.LayoutVersion = Plots.LayoutVersion
	data.Tutorial = math.clamp(math.floor(tonumber(data.Tutorial) or 1),1,5)
	data.Tokens = math.clamp(math.floor(tonumber(data.Tokens) or 0),0,1e12)
	data.Rebirths = math.clamp(math.floor(tonumber(data.Rebirths) or 0),0,1e9)
	for _,field in {"Crops","Drops","Bonuses"} do if type(data[field]) ~= "table" then data[field] = {} end end
	return data
end

local function visit(p, part, distance)
	local c = p.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	return p:GetAttribute("ProfileReady") and root and h and h.Health>0 and (root.Position-part.Position).Magnitude<=distance
end

local function space(p)
	return math.max(0,Progression.Capacity(p)-Rules.BagUsed(p))
end

local function cell(runtime, id)
	return runtime.Folder:FindFirstChild("Plot "..id)
end

local function paint(runtime, id, tilled)
	local tile = cell(runtime,id)
	tile.Color = Color3.fromHex(tilled and "865737" or "87A268")
	tile.Material = tilled and Enum.Material.Ground or Enum.Material.Grass
	local hasFurrows=tile:FindFirstChild("Furrow")
	if not tilled then
		for _,stripe in tile:GetChildren() do if stripe.Name == "Furrow" then stripe:Destroy() end end
	elseif not hasFurrows then
		for _,x in {-1.4,0,1.4} do
			local furrow=Instance.new("Part")
			furrow.Name="Furrow"
			furrow.Size=Vector3.new(.23,.045,4.55)
			furrow.CFrame=tile.CFrame*CFrame.new(x,tile.Size.Y/2+.025,0)
			furrow.Color=Color3.fromHex("694733")
			furrow.Material=Enum.Material.Ground
			furrow.Anchored=true
			furrow.CanCollide=false
			furrow.CanTouch=false
			furrow.CanQuery=false
			furrow.Parent=tile
		end
	end
end

local function clear(runtime)
	for _,model in runtime.Models do model:Destroy() end
	for _,drop in runtime.Drops do drop:Destroy() end
	table.clear(runtime.Models)
	table.clear(runtime.Drops)
	table.clear(runtime.Occupied)
end

function Farms.Init(p)
	local inventory=Instance.new("Folder",p)
	inventory.Name="FarmBag"
	local state=Instance.new("StringValue",p)
	state.Name="FarmSave"
	for id in Catalog.Crops do
		for _,kind in {"Seed","Produce"} do
			local count=Instance.new("IntValue",inventory)
			count.Name=kind..":"..id
		end
	end
end

function Farms.Bind(p,folder,map)
	if not folder then return end
	local data=read(p)
	for id,rank in data.Bonuses do
		if Catalog.Crops[id] and Rules.Integer(rank,60) then p:SetAttribute("SellBonus_"..id,rank)
		else data.Bonuses[id]=nil end
	end
	task.defer(function()
		if not game:GetService("RunService"):IsStudio() then
			for step=1,data.Tutorial do pcall(Analytics.LogOnboardingFunnelStepEvent,Analytics,p,step,TutorialSteps[step]) end
		end
	end)
	local runtime={Data=data,Folder=folder,Slot=folder.Name,Owner=p,Models={},Drops={},Occupied={},Root=map.Crops}
	active[p]=runtime
	for rank=1,data.Owned do paint(runtime,Plots.UnlockOrder[rank],true) end
	local savedCrops=data.Crops
	data.Crops={}
	for key,entry in savedCrops do
		local id=tonumber(key)
		local crop=type(entry)=="table" and Catalog.Crops[entry.Kind]
		if not id or not Plots.Tiles[id] or Plots.Tiles[id].UnlockRank>data.Owned or not crop or type(entry.ReadyAt)~="number" or type(entry.GrowAt)~="number"
			or type(entry.Started)~="number" or not Rules.Integer(entry.Left,crop.Harvests) or entry.Left==0 then continue end
		local footprint=Plots.Footprint(id,crop.Category=="Saplings")
		if not footprint then continue end
		local free=true
		for _,occupied in footprint do if Plots.Tiles[occupied].UnlockRank>data.Owned or runtime.Occupied[occupied] then free=false break end end
		if not free then continue end
		data.Crops[tostring(id)]=entry
		for _,occupied in footprint do runtime.Occupied[occupied]=id end
		Visual.Crop(runtime,id,entry)
	end
	for key,drop in data.Drops do
		if type(key)~="string" or type(drop)~="table" or not Catalog.Item(drop.Key) or not Rules.Integer(drop.Count,1e9)
			or drop.Count <1 or not Plots.Tiles[drop.Plot] then data.Drops[key]=nil
		else Visual.Drop(runtime,key,drop) end
	end
	p:SetAttribute("FarmSlot",folder.Name)
	setState(p,runtime)
end

function Farms.Release(p)
	local runtime=active[p]
	if not runtime then return end
	for rank=Plots.Start+1,runtime.Data.Owned do paint(runtime,Plots.UnlockOrder[rank],false) end
	clear(runtime)
	active[p]=nil
end

function Farms.Buy(p,id)
	local crop=Catalog.Crops[id]
	if not crop or not active[p] or not Shop.Near(p,"PickaxeShop") then return "Visit the Shop." end
	local cash=p.leaderstats.Cash
	if cash.Value<crop.Price then return "You need more coins." end
	if space(p)<1 then return "Your Bag is full." end
	cash.Value=Catalog.Round(cash.Value-crop.Price)
	bunch(p,"Seed",id).Value+=1
	Quests.Record(p,"BuySeed",nil,1)
	local runtime=active[p]
	tutorial(p,runtime.Data,1,id)
	setState(p,runtime)
end

function Farms.Equip(p,key,keepSelected)
	if not active[p] then return end
	local crop,kind=Catalog.Plantable(key)
	if not crop then return end
	local stock=bunch(p,kind,crop.Id)
	local character=p.Character
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	local backpack=p:FindFirstChildOfClass("Backpack")
	if stock.Value<=0 or not humanoid or humanoid.Health<=0 or not backpack then return end
	local current=character:FindFirstChildOfClass("Tool")
	if current and current:GetAttribute("FarmPlantable")==key then
		if not keepSelected then current:Destroy() end
		return
	end
	local tool=Visual.PlantingTool(crop,kind)
	tool:SetAttribute("FarmPlantable",key)
	local stockChanged=stock.Changed:Connect(function(value)
		if value<=0 then tool:Destroy() end
	end)
	tool.Destroying:Once(function() stockChanged:Disconnect() end)
	tool.Unequipped:Once(function() tool:Destroy() end)
	tool.Parent=backpack
	humanoid:EquipTool(tool)
	if tool.Parent~=character then tool:Destroy() end
end

function Farms.Plant(p)
	local runtime=active[p]
	local character=p.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	if not runtime or not root or not humanoid or humanoid.Health<=0 or humanoid.Sit or p:GetAttribute("Teleporting") then return end
	local tool=character:FindFirstChildOfClass("Tool")
	local crop,kind=Catalog.Plantable(tool and tool:GetAttribute("FarmPlantable"))
	if not crop then return end
	local stock=bunch(p,kind,crop.Id)
	if stock.Value<=0 then return end
	local ray=RaycastParams.new()
	ray.FilterDescendantsInstances={character}
	ray.RespectCanCollide=true
	local reach=humanoid.HipHeight+root.Size.Y/2+(humanoid.RigType==Enum.HumanoidRigType.R6 and 2 or 0)+.5
	local hit=workspace:Raycast(root.Position,-Vector3.yAxis*reach,ray)
	local tile=hit and hit.Instance
	local id=tile and tile.Parent==runtime.Folder and tile:GetAttribute("PlotId")
	local data=runtime.Data
	if not id or not Plots.Tiles[id] or Plots.Tiles[id].UnlockRank>data.Owned then return "Stand on a tilled plot on your farm." end
	if runtime.Occupied[id] then return "This plot is occupied." end
	local footprint=Plots.Footprint(id,crop.Category=="Saplings")
	if not footprint then return "A tree needs an empty 9 × 9 block of owned plots." end
	for _,index in footprint do
		if Plots.Tiles[index].UnlockRank>data.Owned or runtime.Occupied[index] then return "A tree needs an empty 9 × 9 block of owned plots." end
	end
	if not Sprint.CanMine(p,4) then return "You need more energy." end
	Sprint.SpendMining(p,4)
	stock.Value-=1
	local now=workspace:GetServerTimeNow()
	local entry={Kind=crop.Id,Started=now,GrowAt=now+crop.Grow,ReadyAt=now+crop.Grow+crop.Ripen,Left=crop.Harvests}
	data.Crops[tostring(id)]=entry
	for _,index in footprint do runtime.Occupied[index]=id end
	Visual.Crop(runtime,id,entry)
	Quests.Record(p,"Plant",nil,1)
	tutorial(p,data,2,crop.Id)
	setState(p,runtime)
end

function Farms.Plot(p,id)
	local runtime=active[p]
	if not runtime or typeof(id)~="number" or not Plots.Tiles[id] then return end
	local data=runtime.Data
	local tile=cell(runtime,id)
	if not visit(p,tile,14) then return "Move closer to your plot." end
	local rank=Plots.Tiles[id].UnlockRank
	if rank>data.Owned then
		if rank~=data.Owned+1 then return "Buy the marked plot first." end
		local price=Plots.Cost(data.Owned)
		if p.leaderstats.Cash.Value<price then return "You need more coins." end
		p.leaderstats.Cash.Value=Catalog.Round(p.leaderstats.Cash.Value-price)
		data.Owned=rank
		paint(runtime,id,true)
	elseif runtime.Occupied[id] then
		if runtime.Occupied[id]~=id then return "Harvest at the trunk." end
		local key=tostring(id)
		local entry=data.Crops[key]
		local now=workspace:GetServerTimeNow()
		if now<entry.ReadyAt then return "This crop is still growing." end
		if not Sprint.CanMine(p,4) then return "You need more energy." end
		Sprint.SpendMining(p,4)
		local crop=Catalog.Crops[entry.Kind]
		Visual.Harvest(runtime,id)
		local count=math.min(space(p),crop.Yield)
		bunch(p,"Produce",entry.Kind).Value+=count
		if count<crop.Yield then
			local dropId=key..":"..entry.Kind
			local drop=data.Drops[dropId] or {Key="Produce:"..entry.Kind,Count=0,Plot=id}
			drop.Count+=crop.Yield-count
			data.Drops[dropId]=drop
			Visual.Drop(runtime,dropId,drop)
		end
		entry.Left-=1
		if entry.Left==0 then
			for _,index in Plots.Footprint(id,crop.Category=="Saplings") do runtime.Occupied[index]=nil end
			data.Crops[key]=nil
		else
			entry.Started,entry.GrowAt,entry.ReadyAt=now,now,now+crop.Ripen
		end
		Visual.Crop(runtime,id,data.Crops[key])
		Quests.Record(p,"Harvest",nil,1)
		tutorial(p,data,3,crop.Id)
	else
		return
	end
	setState(p,runtime)
end

function Farms.Take(p,id)
	local runtime=active[p]
	local drop=runtime and runtime.Data.Drops[id]
	local model=runtime and runtime.Drops[id]
	if not drop or not model or not visit(p,model,12) then return end
	local count=math.min(space(p),drop.Count)
	if count==0 then return "Your Bag is full." end
	p.FarmBag[drop.Key].Value+=count
	drop.Count-=count
	if drop.Count==0 then runtime.Data.Drops[id]=nil end
	Visual.Drop(runtime,id,runtime.Data.Drops[id])
	setState(p,runtime)
end

function Farms.Sell(p,id,quantity)
	local runtime=active[p]
	if not runtime or not Shop.Near(p,"SellShop") then return "Visit the Sell stall." end
	if id~="All" and (not Catalog.Crops[id] or not Rules.Integer(quantity,1e9) or quantity<1) then return end
	local total,count=0,0
	for cropId,crop in Catalog.Crops do
		if id~="All" and id~=cropId then continue end
		local stock=bunch(p,"Produce",cropId)
		local amount=id=="All" and stock.Value or math.min(stock.Value,quantity)
		if amount<=0 then continue end
		stock.Value-=amount
		count+=amount
		total+=Catalog.UnitPrice(crop,runtime.Data.Bonuses[cropId])*amount
		tutorial(p,runtime.Data,4,cropId)
	end
	if count==0 then return "Your Bag has no crops to sell." end
	local cash=p.leaderstats.Cash
	cash.Value=Catalog.Round(cash.Value+total)
	p:SetAttribute("QuestSold",(p:GetAttribute("QuestSold") or 0)+count)
	setState(p,runtime)
	return "Sold "..count.." crops for ◉ "..Catalog.FormatCoins(total).."."
end

function Farms.Bonus(p,id)
	local runtime=active[p]
	if not runtime or not Catalog.Crops[id] then return end
	local data=runtime.Data
	local rank=data.Bonuses[id] or 0
	if rank>=60 then return "Maximum sell bonus." end
	local price=Catalog.BonusCost(rank)
	if data.Tokens<price then return "You need more Rebirth Tokens." end
	data.Tokens-=price
	data.Bonuses[id]=rank+1
	p:SetAttribute("SellBonus_"..id,rank+1)
	setState(p,runtime)
end

function Farms.SkipTutorial(p)
	local runtime=active[p]
	if not runtime then return "No farm is available." end
	runtime.Data.TutorialSkipped=true
	setState(p,runtime)
	task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return "Tutorial skipped."
end

local function resetFields(p,runtime)
	for _,stock in p.FarmBag:GetChildren() do stock.Value=0 end
	for rank=Plots.Start+1,runtime.Data.Owned do paint(runtime,Plots.UnlockOrder[rank],false) end
	clear(runtime)
end

function Farms.Reset(p)
	local runtime=active[p]
	if not runtime then return false end
	resetFields(p,runtime)
	for id in runtime.Data.Bonuses do p:SetAttribute("SellBonus_"..id,nil) end
	runtime.Data=newData()
	p.leaderstats.Cash.Value=(p:GetAttribute("FarmPaidCoins") or 0)+Catalog.StartingCoins
	p:SetAttribute("GoldCredit",p:GetAttribute("FarmPaidGoldCredit") or 0)
	p:SetAttribute("Bread",0)
	setState(p,runtime)
	return true
end

function Farms.Rebirth(p)
	local runtime=active[p]
	if not runtime then return end
	local data=runtime.Data
	local cash=p.leaderstats.Cash
	local paid=math.min(cash.Value,p:GetAttribute("FarmPaidCoins") or 0)
	local tokens=Catalog.RebirthTokens(cash.Value-paid)
	if tokens<=0 then return "Reach ◉ 10m in earned coins to rebirth." end
	data.Rebirths+=1
	data.Tokens+=tokens
	cash.Value=paid+Catalog.StartingCoins
	p:SetAttribute("GoldCredit",p:GetAttribute("FarmPaidGoldCredit") or 0)
	p:SetAttribute("Bread",0)
	p:SetAttribute("PendingBread",0)
	p:SetAttribute("BreadUntil",0)
	for _,id in Config.UpgradeOrder do p:SetAttribute(id,0) end
	resetFields(p,runtime)
	data.Owned=Plots.Start
	table.clear(data.Crops)
	table.clear(data.Drops)
	Sprint.Reset(p)
	setState(p,runtime)
	return "Rebirth complete. +"..Catalog.FormatCoins(tokens).." Rebirth Tokens."
end

return Farms
