local Shared = game.ReplicatedStorage.Mining
local Catalog = require(Shared.FarmCatalog)
local FarmRebirth = require(Shared.FarmRebirthRules)
local Tutorial = require(Shared.FarmTutorial)
local Plots = require(Shared.FarmPlots)
local FarmerCatalog = require(Shared.FarmerCatalog)
local Workers = require(script.Parent.FarmWorkers)
local Config = require(Shared.Config)
local cans=Config.FarmWateringCans
local Rules = require(Shared.Rules)
local CanModel=require(Shared.WateringCanModel)
local Economy=require(script.Parent.Economy)
local Progression = require(Shared.Progression)
local Sprint = require(script.Parent.SprintService)
local Shop = require(script.Parent.ShopService)
local Quests = require(script.Parent.QuestService)
local Visual = require(script.Parent.FarmVisuals)
local Market = require(script.Parent.FarmMarket)
local FarmView = require(script.Parent.FarmView)
local RockRules = require(Shared.FarmRocks)
local RockVisuals = require(script.Parent.FarmRockVisuals)
local Layout = RockRules.Build(Plots)
FarmView.Layout()
local plotApi={Instance=Instance,Vector3=Vector3,CFrame=CFrame,Color3=Color3,Enum=Enum}
local Http = game:GetService("HttpService")
local Analytics = game:GetService("AnalyticsService")
local Farms = {}
for _,name in {"FarmHarvestFX","FarmFarmerSale","FarmWaterFX","FarmPlantFX","FarmCandyHarvest","FarmRockBreak"} do
	if not Shared:FindFirstChild(name) then
		local remote=Instance.new("RemoteEvent")
		remote.Name=name
		remote.Parent=Shared
	end
end
local farmerSale=Shared.FarmFarmerSale
local active = {}
local TutorialSteps = {"Joined Farm the Land","Bought wheat seed","Planted wheat","Harvested wheat","Sold wheat"}

local function newData()
	return {Owned=Plots.Start,ExtraPlots={},LayoutVersion=Plots.LayoutVersion,Tutorial=Tutorial.Buy,TutorialVersion=3,TutorialPlanted=0,TutorialHarvested=0,Tokens=0,Rebirths=0,RebirthEarned=0,Crops={},Drops={},Cleared={},Bonuses={},YieldBonuses={},HarvestBonuses={},GlobalSaleRank=0,BuyStallRank=0,FarmerRank=0,Farmers={},FarmerPlots={},FarmerSales={}}
end

local function setState(p, runtime)
	local data = runtime.Data
	p.FarmSave.Value = Http:JSONEncode(data)
	p:SetAttribute("FarmPlotPrice",runtime.PlotPrice)
	local step=Tutorial.Step(data)
	-- The checklist at the top left reads these. The step that just finished is published first.
	local shown=runtime.ShownStep
	runtime.ShownStep=step
	p:SetAttribute("ChecklistCompletedStep",shown and step==shown+1 and shown or nil)
	p:SetAttribute("ChecklistCount",Tutorial.Progress(data))
	p:SetAttribute("ChecklistStep",step)
	p:SetAttribute("FarmTutorial",step)
	p:SetAttribute("FarmWelcomeSeen",data.WelcomeSeen==true)
	p:SetAttribute("FarmTutorialReward",Tutorial.RewardReady(data))
	p:SetAttribute("RebirthTokens",data.Tokens)
	p:SetAttribute(Catalog.GlobalSaleAttribute,data.GlobalSaleRank)
	p:SetAttribute(Catalog.BuyStallAttribute,data.BuyStallRank)
	p:SetAttribute("Rebirths",data.Rebirths)
	p:SetAttribute("RebirthEarned",data.RebirthEarned)
	p:SetAttribute("FarmerRank",data.FarmerRank)
	for _,worker in FarmerCatalog.Order do
		p:SetAttribute("FarmerOwned_"..worker.Id,data.Farmers[worker.Id] or 0)
	end
	p:SetAttribute("FarmersHired",FarmerCatalog.Count(data.Farmers))
end

local function bunch(p,kind,id)
	return p.FarmBag:FindFirstChild(kind..":"..id)
end

local function logTutorial(p, data, before)
	local milestone=Tutorial.AnalyticsStep(data)
	if milestone==before then return end
	task.defer(function()
		if not game:GetService("RunService"):IsStudio() then
			pcall(Analytics.LogOnboardingFunnelStepEvent,Analytics,p,milestone,TutorialSteps[milestone])
		end
	end)
end

local function read(p)
	local ok, data = pcall(Http.JSONDecode,Http,p.FarmSave.Value)
	if not ok or type(data) ~= "table" or data.LayoutVersion~=Plots.LayoutVersion then return newData() end
	data.TutorialSkipped = data.TutorialSkipped == true
	data.WelcomeSeen = data.WelcomeSeen == true
	data.Tokens = math.max(0,math.floor(tonumber(data.Tokens) or 0))
	data.Rebirths = math.clamp(math.floor(tonumber(data.Rebirths) or 0),0,1e9)
	data.RebirthEarned = math.max(0,math.floor(tonumber(data.RebirthEarned) or 0))
	for _,field in {"Crops","Drops","Bonuses","YieldBonuses","HarvestBonuses","Farmers","FarmerPlots","FarmerSales","ExtraPlots"} do if type(data[field]) ~= "table" then data[field] = {} end end
	-- The admin Farm view is never saved: its plots only exist while the admin has built them.
	data.AdminFarm=nil
	-- Cleared rocks are kept by key; a key that no longer names a rock is dropped.
	local cleared={}
	if type(data.Cleared)=="table" then
		for key,value in data.Cleared do
			if value==true and Layout.ByKey[key] then cleared[key]=true end
		end
	end
	data.Cleared=cleared
	data.GlobalSaleRank=Rules.Integer(data.GlobalSaleRank,Catalog.GlobalSaleMaxRank) and data.GlobalSaleRank or 0
	data.BuyStallRank=Rules.Integer(data.BuyStallRank,Catalog.GlobalSaleMaxRank) and data.BuyStallRank or 0
	data.Owned=math.clamp(math.floor(tonumber(data.Owned) or Plots.Start),Plots.Start,Plots.Count)
	Tutorial.Restore(data,bunch(p,"Seed","Wheat").Value,bunch(p,"Produce","Wheat").Value)
	local extras={}
	for key,value in data.ExtraPlots do
		local id=tonumber(key)
		local tile=Plots.Tiles[id]
		if value==true and tile and not Plots.AdminTiles[id] and tile.UnlockRank>data.Owned then extras[tostring(id)]=true end
	end
	data.ExtraPlots=extras
	data.PlotPurchases=nil
	data.FarmerRank=math.clamp(math.floor(tonumber(data.FarmerRank) or 0),0,FarmerCatalog.MaxRank)
	for id,owned in data.Farmers do
		local count=owned==true and 1 or owned
		if FarmerCatalog.ById[id] and data.Rebirths>0 and Rules.Integer(count,1+FarmerCatalog.MaxRank) and count>0 then
			data.Farmers[id]=count
		else
			data.Farmers[id]=nil
		end
	end
	for id,sale in data.FarmerSales do
		if type(sale)=="string" then
			local crop=Catalog.Crops[sale]
			sale=crop and {Crop=sale,Count=crop.Yield-1}
		end
		local crop=type(sale)=="table" and Catalog.Crops[sale.Crop]
		if FarmerCatalog.OwnsWorker(data.Farmers,id) and crop and crop.Category=="Grains" and Rules.Integer(sale.Count,crop.Yield+Catalog.BonusMaxRank) and sale.Count>0 then
			data.FarmerSales[id]=sale
		else
			data.FarmerSales[id]=nil
		end
	end
	return data
end

-- Energy a farm job costs for this crop. Planting is charged per square of the bed.
local function energyCost(runtime,job,crop,squares)
	if not Config.Features.Energy or not Config.FarmEnergy then return 0 end
	if job=="Plant" then return Config.FarmEnergy.PlantPerSquare*squares end
	return Config.FarmEnergy[job][crop.Category] or 0
end
local function tooTired(p,cost)
	return cost>0 and not Sprint.CanMine(p,cost)
end
local tiredMessage={Plant="You are too tired to plant. Rest on a bench or have some bread.",Harvest="You are too tired to harvest. Rest on a bench or have some bread.",Water="You are too tired to water. Rest on a bench or have some bread."}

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

local function paint(runtime,id,state)
	Market.PaintPlot(cell(runtime,id),state,plotApi)
end

local function occupy(runtime,id,footprint)
	for _,index in footprint do
		runtime.Occupied[index]=id
		local tile=cell(runtime,index)
		tile:SetAttribute("PlantOccupied",true)
		tile:SetAttribute("CropAnchor",id)
		if #footprint==1 then
			paint(runtime,index,"Grain")
		else
			paint(runtime,index,"Bed")
			Market.JoinBed(tile,Plots.FootprintEdges(footprint,index))
		end
	end
end

local function setWet(runtime,id,category,wetUntil,key,footprintSize)
	for _,plotId in Plots.Footprint(id,category,footprintSize) do Market.WetPlot(cell(runtime,plotId),wetUntil,key,cans[key]) end
end

local function showWet(p,runtime,id,crop,entry)
	if not entry.WetAt then return end
	local key,wetAt=entry.WetSource,entry.WetAt
	local ends=wetAt+cans[key].Duration
	local duration=ends-workspace:GetServerTimeNow()
	if duration<=0 then return end
	setWet(runtime,id,crop.Category,ends,key,crop.Footprint)
	task.delay(duration,function()
		local current=runtime.Data.Crops[tostring(id)]
		if active[p]==runtime and current and current.WetAt==wetAt and current.WetSource==key and cell(runtime,id):GetAttribute("FarmWetUntil")==ends then
			setWet(runtime,id,crop.Category,nil,nil,crop.Footprint)
		end
	end)
end

local function assign(runtime,id,assigned)
	runtime.Data.FarmerPlots[tostring(id)]=assigned or nil
	Visual.Assignment(cell(runtime,id),assigned)
end

local function clear(runtime)
	Workers.Clear(runtime)
	for key in runtime.Data.FarmerPlots do
		local id=tonumber(key)
		if id and Plots.Tiles[id] then Visual.Assignment(cell(runtime,id),false) end
	end
	for id in runtime.Occupied do
		local tile=cell(runtime,id)
		tile:SetAttribute("PlantOccupied",nil)
		tile:SetAttribute("CropAnchor",nil)
		Market.WetPlot(tile,nil)
	end
	for id in runtime.Models do Visual.Crop(runtime,id,nil) end
	for _,drop in runtime.Drops do drop:Destroy() end
	table.clear(runtime.Models)
	table.clear(runtime.Drops)
	table.clear(runtime.Occupied)
end

-- Rocks that are still in the way, as models in the farm and attributes on the squares they cover.
local function hideRocks(runtime)
	for _,model in runtime.Folder:GetChildren() do
		if model:GetAttribute("FarmRockKey") then model:Destroy() end
	end
	for id in runtime.RockAt or {} do
		local tile=cell(runtime,id)
		if tile then
			tile:SetAttribute("FarmRock",nil)
			tile:SetAttribute("FarmRockCells",nil)
		end
	end
	runtime.RockAt={}
	runtime.RockCentre={}
end

local function showRocks(runtime)
	hideRocks(runtime)
	for _,rock in Layout.List do
		if runtime.Data.Cleared[rock.Key] then continue end
		local centre=Vector3.zero
		local ids={}
		for _,id in rock.Cells do
			centre+=Visual.Position(runtime,id)
			table.insert(ids,tostring(id))
		end
		runtime.RockCentre[rock.Key]=centre/#rock.Cells
		RockVisuals.Build(runtime.Folder,rock,centre/#rock.Cells)
		for _,id in rock.Cells do
			runtime.RockAt[id]=rock
			local tile=cell(runtime,id)
			tile:SetAttribute("FarmRock",rock.Key)
			tile:SetAttribute("FarmRockCells",table.concat(ids,","))
		end
	end
end

local function refreshFrontier(runtime)
	local data=runtime.Data
	local terrace,purchased
	if Tutorial.Step(data)==Tutorial.Complete then
		terrace,purchased=Plots.ActiveTerrace(data)
	end
	runtime.Terrace=terrace
	runtime.PlotPrice=terrace and Plots.Cost(terrace,purchased)
	for id in Plots.Tiles do
		cell(runtime,id):SetAttribute("FarmBuyable",Plots.CanBuy(data,id,terrace) or nil)
	end
end

local function resetPlotAppearance(runtime,vacant)
	for id in Plots.Tiles do
		local tile=cell(runtime,id)
		tile:SetAttribute("FarmBuyable",nil)
		if Plots.Owns(runtime.Data,id) then
			paint(runtime,id,not vacant and Plots.Tiles[id].UnlockRank<=Plots.Start and "Dirt" or "Grass")
		end
	end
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
	for kind,prefix in Catalog.BonusAttributes do
		local bonuses=data[Catalog.BonusFields[kind]]
		for id,rank in bonuses do
			local crop=Catalog.Crops[id]
			if crop and not crop.Candy and Rules.Integer(rank,1e9) then
				-- Ranks saved under an older, higher cap are kept at the new maximum.
				rank=math.min(rank,Catalog.BonusCap(crop,kind))
				bonuses[id]=rank
				p:SetAttribute(prefix..id,rank)
			else bonuses[id]=nil end
		end
	end
	task.defer(function()
		if not game:GetService("RunService"):IsStudio() then
			for step=1,Tutorial.AnalyticsStep(data) do pcall(Analytics.LogOnboardingFunnelStepEvent,Analytics,p,step,TutorialSteps[step]) end
		end
	end)
	local runtime={Data=data,Folder=folder,Slot=folder.Name,Owner=p,Models={},Drops={},Occupied={},Workers={},Map=map,Root=map.Crops,RockAt={},RockCentre={}}
	active[p]=runtime
	showRocks(runtime)
	for id in Plots.Tiles do
		if Plots.Owns(data,id) then paint(runtime,id,"Dirt") end
	end
	refreshFrontier(runtime)
	local savedCrops=data.Crops
	data.Crops={}
	for key,entry in savedCrops do
		local id=tonumber(key)
		local crop=type(entry)=="table" and Catalog.Crops[entry.Kind]
		if not id or not Plots.Tiles[id] or not Plots.Owns(data,id) or not crop or type(entry.ReadyAt)~="number" or type(entry.GrowAt)~="number"
			or type(entry.Started)~="number" or not Rules.Integer(entry.Left,1e9) or entry.Left==0 then continue end
		local footprint=Plots.Footprint(id,crop.Category,crop.Footprint)
		if not footprint then continue end
		local free=true
		for _,occupied in footprint do if not Plots.Owns(data,occupied) or runtime.Occupied[occupied] then free=false break end end
		if not free then continue end
		entry.Left=math.min(entry.Left,Catalog.Harvests(crop,data.HarvestBonuses[crop.Id]))
		if type(entry.WetAt)=="number" and entry.WetAt>=0 and entry.WetAt<=workspace:GetServerTimeNow() then
			entry.WetSource=cans[entry.WetSource] and entry.WetSource or "WateringCanUses"
		else
			entry.WetAt,entry.WetSource=nil,nil
		end
		data.Crops[tostring(id)]=entry
		occupy(runtime,id,footprint)
		showWet(p,runtime,id,crop,entry)
		Visual.Crop(runtime,id,entry)
	end
	for key,drop in data.Drops do
		if type(key)~="string" or type(drop)~="table" or not Catalog.Item(drop.Key) or not Rules.Integer(drop.Count,1e9)
			or drop.Count <1 or not Plots.Tiles[drop.Plot] or Plots.AdminTiles[drop.Plot] then data.Drops[key]=nil
		else Visual.Drop(runtime,key,drop) end
	end
	for key,assigned in data.FarmerPlots do
		local entry=data.Crops[key]
		local crop=entry and Catalog.Crops[entry.Kind]
		if assigned==true and data.Rebirths>0 and crop and crop.Category=="Grains" and not crop.Candy then
			Visual.Assignment(cell(runtime,tonumber(key)),true)
		else
			data.FarmerPlots[key]=nil
		end
	end
	p:SetAttribute("FarmSlot",folder.Name)
	setState(p,runtime)
end

function Farms.Release(p)
	local runtime=active[p]
	if not runtime then return end
	hideRocks(runtime)
	resetPlotAppearance(runtime,true)
	clear(runtime)
	FarmView.Release(p,runtime.Folder)
	active[p]=nil
end

function Farms.Buy(p,id)
	local crop=Catalog.Crops[id]
	if not crop or crop.Candy or not active[p] or not Shop.Near(p,"PickaxeShop") then return "Visit the Buy stall." end
	local cash=p.leaderstats.Cash
	local price=Catalog.BuyStallPrice(crop.Price,active[p].Data.BuyStallRank)
	if cash.Value<price then return "You need more coins." end
	if space(p)<1 then return "Your Bag is full." end
	cash.Value=Catalog.Round(cash.Value-price)
	bunch(p,"Seed",id).Value+=1
	Quests.Record(p,"BuySeed",nil,1)
	local runtime=active[p]
	local before=Tutorial.AnalyticsStep(runtime.Data)
	local tutorialPurchase=Tutorial.Bought(runtime.Data,id)
	logTutorial(p,runtime.Data,before)
	setState(p,runtime)
	local item=crop.Category=="Grains" and crop.Name:sub(1,1):lower()..crop.Name:sub(2) or crop.Name
	return "Bought 1 "..item..".",tutorialPurchase
end

local function buyCan(p,key,discount,trade)
	local can=cans[key]
	if not active[p] or not can or not can.Gems then return false end
	if trade then
		local stock=bunch(p,"Produce",trade.Crop)
		if not stock or stock.Value<trade.Count then return false,"You need more "..Catalog.Crops[trade.Crop].Produce.."." end
		if Rules.BagUsed(p)-trade.Count+1>Progression.Capacity(p) then return false,"Your Bag is full." end
		stock.Value-=trade.Count
	else
		if space(p)<1 then return false,"Your Bag is full." end
		local paid,message=Economy.SpendGems(p,discount and math.ceil(can.Gems/2) or can.Gems)
		if not paid then return false,message end
	end
	p:SetAttribute(key,(p:GetAttribute(key) or 0)+can.Uses)
	task.defer(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return true,"Bought 1 "..can.Name.."."
end

function Farms.BuyWateringCan(p,key)
	if not Shop.Near(p,"FarmItemsShop") then return "Visit the Items stall." end
	local _,message=buyCan(p,key,false)
	return message
end

-- MerchantService owns the encounter, range and one-time crop quote.
function Farms.BuyPedlarCan(p,key,trade)
	return buyCan(p,key,true,trade)
end

function Farms.Equip(p,key,keepSelected)
	if not active[p] then return end
	local watering=cans[key]
	local crop,kind=Catalog.Plantable(key)
	if not watering and not crop then return end
	local stock=crop and bunch(p,kind,crop.Id)
	local function remaining()
		return watering and (p:GetAttribute(key) or 0) or stock.Value
	end
	local character=p.Character
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	local backpack=p:FindFirstChildOfClass("Backpack")
	if remaining()<=0 or not humanoid or humanoid.Health<=0 or not backpack then return end
	local current=character:FindFirstChildOfClass("Tool")
	if current and (current:GetAttribute("FarmPlantable")==key or current:GetAttribute("WateringCanTool")==key) then
		if not keepSelected then current:Destroy() end
		return
	end
	local tool
	if watering then
		tool=Instance.new("Tool")
		tool.Name=watering.Name
		tool.CanBeDropped=false
		tool.ManualActivationOnly=true
		tool:SetAttribute("WateringCanTool",key)
		CanModel.Build(tool,watering.Scale,false,watering)
		tool.Grip=CanModel.Grip(watering.Scale,0)
	else
		tool=Visual.PlantingTool(crop,kind)
		tool:SetAttribute("FarmPlantable",key)
	end
	local signal=watering and p:GetAttributeChangedSignal(key) or stock.Changed
	local stockChanged=signal:Connect(function()
		if remaining()<=0 then tool:Destroy() end
	end)
	tool.Destroying:Once(function() stockChanged:Disconnect() end)
	tool.Parent=backpack
	humanoid:EquipTool(tool)
	if tool.Parent~=character then tool:Destroy() end
end

-- The can dips its spout, holds, then straightens again.
local pourTilt,pourIn,pourHold,pourOut=.95,.22,.65,.3
local function smooth(amount) return amount*amount*(3-2*amount) end

local function animatePour(tool,character,scale)
	local started=os.clock()
	local total=pourIn+pourHold+pourOut
	while tool.Parent==character do
		local elapsed=os.clock()-started
		if elapsed>=total then break end
		local amount=1
		if elapsed<pourIn then amount=smooth(elapsed/pourIn)
		elseif elapsed>pourIn+pourHold then amount=smooth(1-(elapsed-pourIn-pourHold)/pourOut) end
		tool.Grip=CanModel.Grip(scale,pourTilt*amount)
		task.wait()
	end
	if tool.Parent==character then tool.Grip=CanModel.Grip(scale,0) end
end

function Farms.Water(p,targetId)
	local runtime=active[p]
	if not runtime or p:GetAttribute("Teleporting") then return end
	local character=p.Character
	local tool=character and character:FindFirstChildOfClass("Tool")
	local key=tool and tool:GetAttribute("WateringCanTool")
	if not cans[key] then return end
	local uses=p:GetAttribute(key) or 0
	if uses<=0 then return end
	local tile=Plots.ActionTile(character,runtime.Folder,targetId)
	local id=tile and runtime.Occupied[tile:GetAttribute("PlotId")]
	local entry=id and runtime.Data.Crops[tostring(id)]
	local now=workspace:GetServerTimeNow()
	if not entry or (tool:GetAttribute("PourUntil") or 0)>now then return end
	local crop=Catalog.Crops[entry.Kind]
	local cost=energyCost(runtime,"Water",crop)
	-- Try on a copy first: a plot that cannot be watered must not cost energy or show a tired message.
	if not Catalog.Water(table.clone(entry),now,key,cans) then return end
	if tooTired(p,cost) then return tiredMessage.Water end
	Catalog.Water(entry,now,key,cans)
	if cost>0 then Sprint.SpendMining(p,cost) end
	tool:SetAttribute("PourUntil",now+pourIn+pourHold+pourOut)
	showWet(p,runtime,id,crop,entry)
	Visual.Crop(runtime,id,entry)
	local nozzle=tool:FindFirstChild("Nozzle",true)
	if nozzle then
		Shared.FarmWaterFX:FireAllClients(nozzle.WorldPosition,tool,key)
		task.spawn(animatePour,tool,character,cans[key].Scale)
	end
	p:SetAttribute(key,uses-1)
	setState(p,runtime)
end

local function newCrop(data,crop,now)
	local rank=data.HarvestBonuses[crop.Id]
	if crop.Id=="Wheat" and Tutorial.Step(data)<Tutorial.Complete then rank=0 end
	return {Kind=crop.Id,Started=now,GrowAt=now+crop.Grow,ReadyAt=now+crop.Grow+crop.Ripen,Left=Catalog.Harvests(crop,rank)}
end

local function regrow(entry,crop,now)
	entry.Left-=1
	entry.Started,entry.GrowAt,entry.ReadyAt=now,now,now+crop.Ripen
end

function Farms.Plant(p,targetId)
	local runtime=active[p]
	local character=p.Character
	if not runtime or not character or p:GetAttribute("Teleporting") then return end
	local tool=character:FindFirstChildOfClass("Tool")
	local crop,kind=Catalog.Plantable(tool and tool:GetAttribute("FarmPlantable"))
	if not crop then return end
	local stock=bunch(p,kind,crop.Id)
	if stock.Value<=0 then return end
	local tile=Plots.ActionTile(character,runtime.Folder,targetId)
	local id=tile and tile:GetAttribute("PlotId")
	local data=runtime.Data
	if not id or not Plots.Owns(data,id) then return "Stand on an owned plot on your farm." end
	if runtime.RockAt[id] then return "Clear the rock first." end
	if crop.Id=="Wheat" and not Tutorial.CanPlant(data,kind) then
		return "Follow the wheat steps at the top of the screen."
	end
	if crop.Category=="Grains" and runtime.Occupied[id] then return "This plot is occupied." end
	local footprint=Plots.Footprint(id,crop.Category,crop.Footprint)
	if not footprint then return "Not enough space" end
	for _,index in footprint do
		if runtime.RockAt[index] then return "Clear the rocks first." end
		if not Plots.Owns(data,index) or runtime.Occupied[index] then return "Not enough space" end
	end
	local cost=energyCost(runtime,"Plant",crop,#footprint)
	if tooTired(p,cost) then return tiredMessage.Plant end
	if cost>0 then Sprint.SpendMining(p,cost) end
	stock.Value-=1
	local now=workspace:GetServerTimeNow()
	local entry=newCrop(data,crop,now)
	data.Crops[tostring(id)]=entry
	occupy(runtime,id,footprint)
	Visual.Crop(runtime,id,entry)
	Shared.FarmPlantFX:FireAllClients(Visual.Position(runtime,id))
	Quests.Record(p,"Plant",nil,1)
	local before=Tutorial.AnalyticsStep(data)
	Tutorial.Planted(data,kind,entry)
	logTutorial(p,data,before)
	setState(p,runtime)
end

-- Admin Farm view: every crop planted fresh in its own bed, ready to water, harvest and replant.
function Farms.FarmView(p)
	local runtime=active[p]
	if not runtime then return "No farm is available." end
	if not FarmView.Prepare(p,runtime.Folder) then return "Farm view is in use by another admin." end
	local data=runtime.Data
	data.AdminFarm=true
	-- Clear whatever is left of an earlier visit, then plant every bed.
	for key in data.Crops do
		local id=tonumber(key)
		local entry=data.Crops[key]
		local crop=id and Plots.AdminTiles[id] and Catalog.Crops[entry.Kind]
		if crop then
			for _,index in Plots.Footprint(id,crop.Category,crop.Footprint) or {id} do
				runtime.Occupied[index]=nil
				local tile=cell(runtime,index)
				tile:SetAttribute("PlantOccupied",nil)
				tile:SetAttribute("CropAnchor",nil)
				Market.WetPlot(tile,nil)
				paint(runtime,index,"Dirt")
			end
			if data.FarmerPlots[key] then assign(runtime,id,false) end
			data.Crops[key]=nil
			Visual.Crop(runtime,id,nil)
		end
	end
	local now=workspace:GetServerTimeNow()
	for _,row in FarmView.Layout().Rows do
		for _,bed in row.Beds do
			local crop,id=bed.Crop,bed.AnchorId
			local footprint=id and Plots.Footprint(id,crop.Category,crop.Footprint)
			if footprint then
				local entry=newCrop(data,crop,now)
				data.Crops[tostring(id)]=entry
				occupy(runtime,id,footprint)
				Visual.Crop(runtime,id,entry)
			end
		end
	end
	setState(p,runtime)
	FarmView.Teleport(p)
	return "Farm view: every crop is freshly planted."
end

function Farms.Plot(p)
	local runtime=active[p]
	if not runtime or p:GetAttribute("Teleporting") then return end
	local tile=Plots.StandingTile(p.Character,runtime.Folder)
	if not tile then return end
	local id=tile:GetAttribute("PlotId")
	local data=runtime.Data
	if not runtime.Terrace or not Plots.CanBuy(data,id,runtime.Terrace) then return end
	local price=runtime.PlotPrice
	local cash=p.leaderstats.Cash
	if cash.Value<price then return "You need more coins." end
	cash.Value-=price
	data.ExtraPlots[tostring(id)]=true
	paint(runtime,id,"Dirt")
	refreshFrontier(runtime)
	setState(p,runtime)
	Quests.Record(p,"BuyPlot",nil,1)
end

-- Stand beside a rock you own and clear it for Gems. A boulder needs every square under it.
function Farms.Clear(p)
	local runtime=active[p]
	if not runtime or p:GetAttribute("Teleporting") then return end
	local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if not root or not p:GetAttribute("ProfileReady") then return end
	local rock,nearest
	for key,centre in runtime.RockCentre do
		local candidate=Layout.ByKey[key]
		local flat=Vector3.new(root.Position.X-centre.X,0,root.Position.Z-centre.Z).Magnitude-candidate.Size*4
		if flat<=3.5 and math.abs(root.Position.Y-centre.Y)<=14 and (not nearest or flat<nearest) then rock,nearest=candidate,flat end
	end
	if not rock then return end
	local data=runtime.Data
	for _,id in rock.Cells do
		if not Plots.Owns(data,id) then
			return rock.Size>1 and "Buy every square under the boulder first." or "Buy this square first."
		end
	end
	local paid,reason=Economy.SpendGems(p,rock.Cost)
	if not paid then return reason end
	data.Cleared[rock.Key]=true
	runtime.RockCentre[rock.Key]=nil
	local model=runtime.Folder:FindFirstChild("Rock "..rock.Key)
	local centre=model and model.PrimaryPart and model.PrimaryPart.Position
	if model then
		Shared.FarmRockBreak:FireAllClients(Vector3.new(centre.X,Visual.Position(runtime,rock.Cells[1]).Y,centre.Z),RockVisuals.Pieces(model),rock.Size>1)
		model:Destroy()
	end
	for _,id in rock.Cells do
		runtime.RockAt[id]=nil
		local square=cell(runtime,id)
		square:SetAttribute("FarmRock",nil)
		square:SetAttribute("FarmRockCells",nil)
	end
	setState(p,runtime)
	task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return rock.Size>1 and "Boulder cleared." or "Rock cleared."
end

function Farms.Harvest(p,targetId)
	local runtime=active[p]
	if not runtime or p:GetAttribute("Teleporting") then return end
	local tile=Plots.ActionTile(p.Character,runtime.Folder,targetId)
	local id=tile and runtime.Occupied[tile:GetAttribute("PlotId")]
	if not id then return end
	local key=tostring(id)
	local data=runtime.Data
	local entry=data.Crops[key]
	local now=workspace:GetServerTimeNow()
	if not entry then return end
	now=Catalog.CropTime(now,entry.WetAt,cans[entry.WetSource])
	if now<entry.ReadyAt then return end
	local crop=Catalog.Crops[entry.Kind]
	local yield=Catalog.Yield(crop,not crop.Candy and data.YieldBonuses[crop.Id] or nil)
	-- Candy canes are a balance, not Bag items.
	if not crop.Candy and space(p)<yield then return "Not enough space in bag" end
	local cost=energyCost(runtime,"Harvest",crop)
	if tooTired(p,cost) then return tiredMessage.Harvest end
	if cost>0 then Sprint.SpendMining(p,cost) end
	Visual.Harvest(runtime,id)
	if data.FarmerPlots[key] then assign(runtime,id,false) end
	if crop.Gem then
		local gems=crop.GemYield or yield
		p:SetAttribute("Gems",(p:GetAttribute("Gems") or 0)+gems)
		Shared.Feedback:FireClient(p,"Gem harvest","GemsAwarded",gems)
		task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	elseif crop.Candy then
		p:SetAttribute("CandyCanes",(p:GetAttribute("CandyCanes") or 0)+yield)
		Shared.FarmCandyHarvest:FireClient(p,Visual.Position(runtime,id),yield)
		task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	else
		bunch(p,"Produce",crop.Id).Value+=yield
	end
	if entry.Left==1 then
		for _,index in Plots.Footprint(id,crop.Category,crop.Footprint) do
			runtime.Occupied[index]=nil
			cell(runtime,index):SetAttribute("PlantOccupied",nil)
			cell(runtime,index):SetAttribute("CropAnchor",nil)
			Market.WetPlot(cell(runtime,index),nil)
			paint(runtime,index,"Dirt")
		end
		data.Crops[key]=nil
	else
		regrow(entry,crop,now)
	end
	Visual.Crop(runtime,id,data.Crops[key])
	Quests.Record(p,"Harvest",nil,1)
	local before=Tutorial.AnalyticsStep(data)
	Tutorial.Harvested(data,entry)
	logTutorial(p,data,before)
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
	local data=runtime.Data
	local protectWheat=Tutorial.Step(data)<Tutorial.Sell
	local wheatHeld=bunch(p,"Produce","Wheat").Value
	local total,count=0,0
	local completed=false
	for cropId,crop in Catalog.Crops do
		if cropId=="Wheat" and protectWheat then continue end
		if id~="All" and id~=cropId then continue end
		local stock=bunch(p,"Produce",cropId)
		local amount=id=="All" and stock.Value or math.min(stock.Value,quantity)
		if amount<=0 then continue end
		stock.Value-=amount
		count+=amount
		total+=Catalog.SaleAmount(Catalog.UnitPrice(crop,data.Bonuses[cropId]),amount,data.GlobalSaleRank)
		if Tutorial.Sold(data,cropId,stock.Value) then completed=true end
	end
	if count==0 then
		if protectWheat and wheatHeld>0 then return "Keep your wheat for the tutorial." end
		return "Your Bag has no crops to sell."
	end
	local cash=p.leaderstats.Cash
	cash.Value=Catalog.Round(cash.Value+total)
	data.RebirthEarned+=total
	p:SetAttribute("QuestSold",(p:GetAttribute("QuestSold") or 0)+count)
	if completed then
		logTutorial(p,data,4)
		refreshFrontier(runtime)
	end
	setState(p,runtime)
	if completed then task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end) end
	return "Sold "..count.." crops for ◉ "..Catalog.FormatCoins(total).."."
end

function Farms.Bonus(p,id,kind)
	local runtime=active[p]
	kind=kind==nil and "Price" or kind
	local prefix=Catalog.BonusAttributes[kind]
	local crop=Catalog.Crops[id]
	if not runtime or not crop or crop.Candy or not prefix then return end
	local data=runtime.Data
	local bonuses=data[Catalog.BonusFields[kind]]
	local rank=bonuses[id] or 0
	if rank>=Catalog.BonusCap(crop,kind) then return "Maximum "..kind:lower().." bonus." end
	local price=FarmRebirth.BonusCost(rank,kind,crop,Config.RebirthRules)
	if data.Tokens<price then return "You need more Rebirth Tokens." end
	data.Tokens-=price
	bonuses[id]=rank+1
	if kind=="Harvest" and (id~="Wheat" or Tutorial.Step(data)>=Tutorial.Complete) then
		for key,entry in data.Crops do
			if entry.Kind==id then
				entry.Left+=1
				Visual.Crop(runtime,tonumber(key),entry)
			end
		end
	end
	p:SetAttribute(prefix..id,rank+1)
	setState(p,runtime)
end

function Farms.BuyGlobalSale(p)
	local runtime=active[p]
	if not runtime then return end
	local data=runtime.Data
	local rank=data.GlobalSaleRank
	if rank>=Catalog.GlobalSaleMaxRank then return "Maximum sale price bonus." end
	local cost=Catalog.GlobalSaleCost(rank)
	if data.Tokens<cost then return "You need more Rebirth Tokens." end
	data.Tokens-=cost
	data.GlobalSaleRank+=1
	setState(p,runtime)
end

function Farms.BuyBuyStall(p)
	local runtime=active[p]
	if not runtime then return end
	local data=runtime.Data
	local rank=data.BuyStallRank
	if rank>=Catalog.GlobalSaleMaxRank then return "Maximum buy bonus." end
	local cost=Catalog.GlobalSaleCost(rank)
	if data.Tokens<cost then return "You need more Rebirth Tokens." end
	data.Tokens-=cost
	data.BuyStallRank+=1
	setState(p,runtime)
end

function Farms.BuyFarmer(p,id)
	local runtime=active[p]
	local offer=FarmerCatalog.ById[id]
	if not runtime or not offer or not Shop.Near(p,"FarmersShop") then return end
	local data=runtime.Data
	if data.Rebirths<1 then return "Rebirth once to unlock Farmers." end
	if FarmerCatalog.Count(data.Farmers)>=1+data.FarmerRank then return "You need an open farmer slot." end
	local hired=data.Farmers[id] or 0
	local price=FarmerCatalog.HireCost(offer,hired)
	local cash=p.leaderstats.Cash
	if cash.Value<price then return "You need more coins." end
	cash.Value-=price
	data.Farmers[id]=hired+1
	setState(p,runtime)
	return offer.Name.." hired."
end

function Farms.FireFarmer(p,id)
	local runtime=active[p]
	local offer=FarmerCatalog.ById[id]
	if not runtime or not offer or not Shop.Near(p,"FarmersShop") then return end
	local data=runtime.Data
	local hired=data.Farmers[id]
	if not hired then return end
	local worker=FarmerCatalog.WorkerKey(id,hired)
	data.Farmers[id]=hired>1 and hired-1 or nil
	data.FarmerSales[worker]=nil
	Workers.Remove(runtime,worker)
	setState(p,runtime)
	return offer.Name.." fired."
end

function Farms.BuyFarmerSlot(p)
	local runtime=active[p]
	if not runtime then return end
	local data=runtime.Data
	if data.Rebirths<1 then return "Rebirth once to unlock Farmers." end
	if data.FarmerRank>=FarmerCatalog.MaxRank then return "Maximum active farmers." end
	local cost=FarmerCatalog.SlotCost(data.FarmerRank)
	if data.Tokens<cost then return "You need more Rebirth Tokens." end
	data.Tokens-=cost
	data.FarmerRank+=1
	setState(p,runtime)
	return "You can now have "..(1+data.FarmerRank).." active farmers."
end

function Farms.AssignFarmer(p)
	local runtime=active[p]
	if not runtime or p:GetAttribute("Teleporting") then return end
	local data=runtime.Data
	if data.Rebirths<1 or not next(data.Farmers) then return end
	local tile=Plots.StandingTile(p.Character,runtime.Folder)
	if not tile then return end
	local id=tile:GetAttribute("PlotId")
	local key=tostring(id)
	local entry=data.Crops[key]
	local crop=entry and Catalog.Crops[entry.Kind]
	if not crop or crop.Category~="Grains" or crop.Candy then return end
	assign(runtime,id,not data.FarmerPlots[key])
	setState(p,runtime)
end

local function nextFarmerPlot(runtime,now)
	local chosen,earliest
	for key in runtime.Data.FarmerPlots do
		local id=tonumber(key)
		local entry=runtime.Data.Crops[key]
		local readyAt=entry and Catalog.RealCropTime(entry.ReadyAt,entry.WetAt,cans[entry.WetSource])
		if readyAt and readyAt<=now and (not earliest or readyAt<earliest or readyAt==earliest and id<chosen) then
			local reserved=false
			for _,worker in runtime.Workers do
				if worker.Target==id then reserved=true;break end
			end
			if not reserved then chosen,earliest=id,readyAt end
		end
	end
	return chosen
end

local function farmerHarvest(runtime,farmerId,id,now)
	local data=runtime.Data
	local key=tostring(id)
	local entry=data.Crops[key]
	local crop=entry and Catalog.Crops[entry.Kind]
	if not data.FarmerPlots[key] or not crop or crop.Category~="Grains" or entry.ReadyAt>Catalog.CropTime(now,entry.WetAt,cans[entry.WetSource]) or data.FarmerSales[farmerId] then return end
	Visual.Harvest(runtime,id)
	local count=Catalog.Yield(crop,data.YieldBonuses[crop.Id])
	local cropTime=Catalog.CropTime(now,entry.WetAt,cans[entry.WetSource])
	if entry.Left>1 then
		regrow(entry,crop,cropTime)
	else
		-- Reserve one grain for the next planting only after the last harvest.
		count-=1
		local nextCrop=newCrop(data,crop,cropTime)
		nextCrop.WetAt,nextCrop.WetSource=entry.WetAt,entry.WetSource
		data.Crops[key]=nextCrop
	end
	data.FarmerSales[farmerId]={Crop=crop.Id,Count=count}
	Visual.Crop(runtime,id,data.Crops[key])
	setState(runtime.Owner,runtime)
end

local function farmerSell(runtime,farmerId)
	local data=runtime.Data
	local sale=data.FarmerSales[farmerId]
	local crop=sale and Catalog.Crops[sale.Crop]
	if not crop then return end
	local p=runtime.Owner
	local count=sale.Count
	local coins=count*Catalog.UnitPrice(crop,data.Bonuses[crop.Id])
	p.leaderstats.Cash.Value+=coins
	data.RebirthEarned+=coins
	data.FarmerSales[farmerId]=nil
	p:SetAttribute("QuestSold",(p:GetAttribute("QuestSold") or 0)+count)
	setState(p,runtime)
	farmerSale:FireClient(p,crop.Id,count,coins)
end

function Farms.StartWorkers()
	local elapsed=0
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		elapsed+=dt
		if elapsed<.08 then return end
		local step=math.min(elapsed,.25)
		elapsed=0
		local now=workspace:GetServerTimeNow()
		for p,runtime in active do
			if p:GetAttribute("ProfileReady") and next(runtime.Data.Farmers) then
				Workers.Step(runtime,step,now,nextFarmerPlot,farmerHarvest,farmerSell)
			end
		end
	end)
end

function Farms.GrantRebirth(p,rebirths,tokens)
	local runtime=active[p]
	if not runtime then return false end
	local data=runtime.Data
	data.Rebirths=math.min(1e9,data.Rebirths+rebirths)
	data.Tokens+=tokens
	setState(p,runtime)
	return true
end

function Farms.BuyLedge(p)
	local runtime=active[p]
	if not runtime then return "No farm is available." end
	local data=runtime.Data
	local terrace=Plots.ActiveTerrace(data)
	if not terrace then return "You already own every ledge." end
	local bought=0
	for _,id in Plots.Terraces[terrace] do
		if not Plots.Owns(data,id) then
			data.ExtraPlots[tostring(id)]=true
			paint(runtime,id,"Dirt")
			bought+=1
		end
	end
	refreshFrontier(runtime)
	setState(p,runtime)
	return "Bought ledge "..terrace.." ("..bought..(bought==1 and " tile)." or " tiles).")
end

function Farms.Warp(p)
	local runtime=active[p]
	if not runtime then return "No farm is available." end
	local now=workspace:GetServerTimeNow()
	local advanced=0
	for key,entry in runtime.Data.Crops do
		local cropNow=Catalog.CropTime(now,entry.WetAt,cans[entry.WetSource])
		if cropNow<entry.GrowAt then
			local crop=Catalog.Crops[entry.Kind]
			entry.Started,entry.GrowAt,entry.ReadyAt=cropNow-crop.Grow,cropNow,cropNow+crop.Ripen
		elseif cropNow<entry.ReadyAt then
			entry.ReadyAt=cropNow
		else
			continue
		end
		Visual.Crop(runtime,tonumber(key),entry)
		advanced+=1
	end
	if advanced==0 then return "No crops to warp." end
	setState(p,runtime)
	return "Warped "..advanced..(advanced==1 and " crop." or " crops.")
end

function Farms.ClaimTutorial(p)
	local runtime=active[p]
	if not runtime or not Tutorial.RewardReady(runtime.Data) then return end
	if space(p)<1 then return "Free one Bag space for your watering can." end
	local claimed=false
	require(script.Parent.ProfileStore).GrantReward(p,function()
		if active[p]~=runtime or not Tutorial.RewardReady(runtime.Data) or space(p)<1 then return false end
		p:SetAttribute("WateringCanUses",(p:GetAttribute("WateringCanUses") or 0)+cans.WateringCanUses.Uses)
		runtime.Data.TutorialRewardClaimed=true
		setState(p,runtime)
		claimed=true
		return true
	end)
	if claimed then return "Watering Can added to your Bag." end
end

function Farms.WelcomeSeen(p)
	local runtime=active[p]
	if not runtime or runtime.Data.WelcomeSeen then return end
	runtime.Data.WelcomeSeen=true
	setState(p,runtime)
end

function Farms.SkipTutorial(p)
	local runtime=active[p]
	if not runtime then return "No farm is available." end
	if runtime.Data.Tutorial~=Tutorial.Complete then runtime.Data.TutorialSkipped=true end
	refreshFrontier(runtime)
	setState(p,runtime)
	task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return "Tutorial skipped."
end

local function resetFields(p,runtime)
	for _,stock in p.FarmBag:GetChildren() do stock.Value=0 end
	resetPlotAppearance(runtime)
	clear(runtime)
end

function Farms.Reset(p)
	local runtime=active[p]
	if not runtime then return false end
	resetFields(p,runtime)
	for kind,prefix in Catalog.BonusAttributes do
		for id in runtime.Data[Catalog.BonusFields[kind]] do p:SetAttribute(prefix..id,nil) end
	end
	runtime.Data=newData()
	showRocks(runtime)
	refreshFrontier(runtime)
	p:SetAttribute("FarmPaidCoins",0)
	p:SetAttribute("FarmPaidGoldCredit",0)
	p:SetAttribute("GoldCredit",0)
	p.leaderstats.Cash.Value=Catalog.StartingCoins
	setState(p,runtime)
	return true
end

function Farms.Rebirth(p,doubleTokens)
	local runtime=active[p]
	if not runtime then return end
	local data=runtime.Data
	local cash=p.leaderstats.Cash
	local paid=math.min(cash.Value,p:GetAttribute("FarmPaidCoins") or 0)
	local tokens=FarmRebirth.Tokens(data.RebirthEarned,Config.RebirthRules)
	if tokens<=0 then return "Reach ◉ 10m in earned coins to rebirth." end
	if doubleTokens then
		local spent=Economy.SpendGems(p,Config.RebirthRules.DoubleGemCost)
		if not spent then return "You need 1,000 Gems to double your Rebirth Tokens." end
		tokens=FarmRebirth.Award(data.RebirthEarned,Config.RebirthRules,true)
	end
	data.Rebirths+=1
	data.Tokens+=tokens
	data.RebirthEarned=0
	cash.Value=paid+Catalog.StartingCoins
	p:SetAttribute("GoldCredit",p:GetAttribute("FarmPaidGoldCredit") or 0)
	p:SetAttribute("Bread",0)
	p:SetAttribute("PendingBread",0)
	p:SetAttribute("BreadUntil",0)
	for _,id in Config.UpgradeOrder do p:SetAttribute(id,0) end
	resetFields(p,runtime)
	data.Owned=Plots.Start
	table.clear(data.ExtraPlots)
	refreshFrontier(runtime)
	if Tutorial.Step(data)<Tutorial.Complete then
		data.Tutorial=Tutorial.Buy
		data.TutorialPlanted=0
		data.TutorialHarvested=0
	end
	table.clear(data.Crops)
	table.clear(data.Drops)
	table.clear(data.Farmers)
	table.clear(data.FarmerPlots)
	table.clear(data.FarmerSales)
	Sprint.Reset(p)
	local character=p.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	local spawn=runtime.Map:FindFirstChild("CampSpawn")
	if root and humanoid and spawn then
		humanoid.Sit=false
		local groundOffset=spawn.Size.Y/2+math.max(3,humanoid.HipHeight+root.Size.Y/2)
		root.CFrame=spawn.CFrame*CFrame.new(0,groundOffset,0)
		root.AssemblyLinearVelocity=Vector3.zero
		root.AssemblyAngularVelocity=Vector3.zero
	end
	setState(p,runtime)
	return "Rebirth complete. +"..Catalog.FormatCoins(tokens).." Rebirth Tokens."
end

return Farms
