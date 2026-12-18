-- Jingles the Elf: a seasonal farm trader paid in candy canes. He is present only while the snow season is on.
local Players=game:GetService("Players")
local Shared=game.ReplicatedStorage.Mining
local Config=require(Shared.Config)
local Season=require(Shared.SnowSeason)
local Catalog=require(Shared.FarmCatalog)
local Rules=require(Shared.Rules)
local Progression=require(Shared.Progression)
local Drinks=require(script.Parent.DrinkTools)
local Profiles=require(script.Parent.ProfileStore)
local Economy=require(script.Parent.Economy)
local Market=require(script.Parent.FarmMarket)

local Service={}
local elf,anchor,home
local busy=setmetatable({},{__mode="k"})

local function save(player) task.spawn(Profiles.Save,player,false) end

-- The elf is placed by hand in the map. In order of preference: a model or part named or tagged Jingles,
-- anything with "elf" in its name, then a non-player character model (a Humanoid NPC).
local function rank(object)
	if not (object:IsA("Model") or object:IsA("BasePart")) or object:FindFirstAncestor("Christmas valley") then return end
	if Players:GetPlayerFromCharacter(object) then return end
	local name=object.Name:lower()
	if object:GetAttribute("Jingles")==true or name:find("jingles") then return 1 end
	if name:find("elf") and not name:find("shelf") and not name:find("self") then return 2 end
	if object:IsA("Model") and object:FindFirstChildOfClass("Humanoid") then return 3 end
end
local function findElf()
	local best,bestRank
	for _,object in workspace:GetDescendants() do
		local r=rank(object)
		-- Prefer the outermost match so a whole elf model wins over one of its own parts.
		if r and (not bestRank or r<bestRank) and not (best and object:IsDescendantOf(best) and r>=bestRank) then best,bestRank=object,r end
	end
	return best
end

local function leaderboardSpot()
	local frame,scale=Market.LeaderboardPlacement({CFrame=CFrame,Vector3=Vector3})
	local origin=frame*Vector3.new(-12,2*scale,-3)
	return CFrame.lookAt(origin,Vector3.new(0,origin.Y,0))
end

local function makeFallbackElf()
	local facing=leaderboardSpot()
	local model=Instance.new("Model")
	model.Name="Jingles"
	model:SetAttribute("GeneratedJingles",true)
	local function piece(name,size,offset,color,material,shape)
		local part=Instance.new("Part")
		part.Name=name;part.Size=size;part.CFrame=facing*CFrame.new(offset)
		part.Color=Color3.fromHex(color);part.Material=material or Enum.Material.SmoothPlastic
		part.Shape=shape or Enum.PartType.Block;part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false
		part.Parent=model
		return part
	end
	local red,green="C64043","327B58"
	piece("Boot",Vector3.new(.48,.35,.8),Vector3.new(-.32,.22,-.04),"49382F",Enum.Material.Leather)
	piece("Boot",Vector3.new(.48,.35,.8),Vector3.new(.32,.22,-.04),"49382F",Enum.Material.Leather)
	piece("Trousers",Vector3.new(.82,.74,.57),Vector3.new(0,.72,0),"477452",Enum.Material.Fabric)
	piece("Coat",Vector3.new(1.25,1.18,.78),Vector3.new(0,1.65,0),red,Enum.Material.Fabric)
	piece("Coat trim",Vector3.new(.19,1.13,.82),Vector3.new(0,1.68,-.03),"F5E8D0",Enum.Material.Fabric)
	piece("Scarf",Vector3.new(1.32,.25,.86),Vector3.new(0,2.27,0),green,Enum.Material.Fabric)
	piece("Head",Vector3.new(.88,.92,.83),Vector3.new(0,2.83,0),"F0C49B",Enum.Material.SmoothPlastic,Enum.PartType.Ball)
	local head=model:FindFirstChild("Head")
	for _,side in {-1,1} do
		piece("Eye",Vector3.new(.1,.13,.06),Vector3.new(side*.2,2.92,-.405),"28353A",nil,Enum.PartType.Ball)
		piece("Cheek",Vector3.new(.18,.12,.07),Vector3.new(side*.29,2.72,-.405),"E88B83",nil,Enum.PartType.Ball)
		local sleeve=piece("Sleeve",Vector3.new(.36,.98,.45),Vector3.new(side*.76,1.62,0),green,Enum.Material.Fabric)
		sleeve.CFrame=facing*CFrame.new(side*.76,1.62,0)*CFrame.Angles(0,0,side*.22)
		piece("Mitten",Vector3.new(.36,.35,.36),Vector3.new(side*.79,1.04,-.02),"EFC49C",nil,Enum.PartType.Ball)
	end
	piece("Hat brim",Vector3.new(1.16,.22,1.1),Vector3.new(0,3.32,0),"F7F4E9",Enum.Material.Snow,Enum.PartType.Cylinder).CFrame=facing*CFrame.new(0,3.32,0)*CFrame.Angles(0,0,math.pi/2)
	piece("Hat",Vector3.new(.9,.68,.86),Vector3.new(0,3.72,0),red,Enum.Material.Fabric,Enum.PartType.Ball)
	piece("Hat pom",Vector3.new(.28,.28,.28),Vector3.new(.34,4.02,-.02),"FFFFFF",Enum.Material.Snow,Enum.PartType.Ball)
	piece("Sack",Vector3.new(.65,.85,.55),Vector3.new(.88,1.27,.38),"9A6138",Enum.Material.Fabric,Enum.PartType.Ball)
	model.PrimaryPart=head
	model.Parent=workspace
	return model
end

local function anchorPart(model)
	if model:IsA("BasePart") then return model end
	return model:FindFirstChild("Head",true) or model.PrimaryPart or model:FindFirstChild("HumanoidRootPart",true) or model:FindFirstChildWhichIsA("BasePart",true)
end

function Service.Present()
	return elf~=nil and anchor~=nil and elf:IsDescendantOf(workspace) and Shared:GetAttribute(Season.Attribute)==true
end

local function near(player)
	if not Service.Present() or player:GetAttribute("ProfileReady")~=true or player:GetAttribute("Teleporting") then return false end
	local character=player.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	return root~=nil and humanoid~=nil and humanoid.Health>0 and (root.Position-anchor.Position).Magnitude<=Config.JinglesRange
end

local function space(player)
	return Progression.Capacity(player)-Rules.BagUsed(player)
end

function Service.Greet(player)
	if busy[player] or not near(player) then return end
	busy[player]=true
	local first=player:GetAttribute("JinglesMet")~=true
	if first then
		player:SetAttribute("JinglesMet",true)
		player:SetAttribute("CandyCanes",(player:GetAttribute("CandyCanes") or 0)+1)
		save(player)
	end
	busy[player]=nil
	Shared.Feedback:FireClient(player,"","Jingles",{Phase="Greeting",First=first,Anchor=anchor})
end

local function offer(id)
	for _,entry in Config.JinglesOffers do if entry.Id==id then return entry end end
end

function Service.Name(id)
	local crop=Catalog.Item(id)
	if crop then return crop.Name end
	if id=="SuperBoosts" then return "Super-boost" end
	if Config.ChristmasLights[id] then return Config.ChristmasLights[id].Name end
	local can=Config.FarmWateringCans[id]
	return can and can.Name or id
end

function Service.Buy(player,id)
	local entry=typeof(id)=="string" and offer(id)
	if not entry then return end
	if not near(player) then return "Visit Jingles to shop." end
	if busy[player] then return end
	if Config.ChristmasLights[id] and (player:GetAttribute("ChristmasLightsUntil") or 0)>workspace:GetServerTimeNow() then
		return "You already have lights."
	end
	local balance=player:GetAttribute("CandyCanes") or 0
	if balance<entry.Price then return "You need more candy canes." end
	if not Config.ChristmasLights[id] and space(player)<1 then return "Your Bag is full." end
	if Config.ChristmasLights[id] then
		local ok,message=require(script.Parent.FarmService).ActivateChristmasLights(player,id)
		if not ok then return message end
		player:SetAttribute("CandyCanes",balance-entry.Price)
		player:SetAttribute("PurchaseSoundSequence",(player:GetAttribute("PurchaseSoundSequence") or 0)+1)
		save(player)
		return "Bought "..Config.ChristmasLights[id].Name.."."
	end
	busy[player]=true
	player:SetAttribute("CandyCanes",balance-entry.Price)
	local crop=Catalog.Item(id)
	local first
	if crop then
		first=player.FarmBag[id].Value==0
		player.FarmBag[id].Value+=1
	elseif id=="SuperBoosts" then
		first=(player:GetAttribute("SuperBoosts") or 0)==0
		player:SetAttribute("SuperBoosts",(player:GetAttribute("SuperBoosts") or 0)+1)
		Drinks.Sync(player)
	else
		first=(player:GetAttribute(id) or 0)==0
		player:SetAttribute(id,(player:GetAttribute(id) or 0)+Config.FarmWateringCans[id].Uses)
	end
	if first then
		if id=="SuperBoosts" then Drinks.Equip(player,"SuperBoostTool")
		elseif not crop or Catalog.Plantable(id) then require(script.Parent.FarmService).Equip(player,id,true) end
	end
	player:SetAttribute("PurchaseSoundSequence",(player:GetAttribute("PurchaseSoundSequence") or 0)+1)
	busy[player]=nil
	save(player)
	local name=Service.Name(id)
	if not Config.FarmWateringCans[id] then name=name:sub(1,1):lower()..name:sub(2) end
	return "Bought 1 "..name.."."
end

function Service.BuyCandyCanesWithGems(player,id)
	if not Config.FarmMode or player:GetAttribute("ProfileReady")~=true then return "Your progress is still loading." end
	local offer
	for _,entry in Config.FarmCandyGemOffers do if entry.Id==id then offer=entry;break end end
	if not offer then return "That candy cane bundle is not available." end
	if busy[player] then return end
	busy[player]=true
	local paid,message=Economy.SpendGems(player,offer.GemPrice)
	if not paid then busy[player]=nil;return message end
	player:SetAttribute("CandyCanes",(player:GetAttribute("CandyCanes") or 0)+offer.Amount)
	player:SetAttribute("PurchaseSoundSequence",(player:GetAttribute("PurchaseSoundSequence") or 0)+1)
	busy[player]=nil
	save(player)
	return offer.Name.." bought."
end

function Service.UseBoost(player)
	if player:GetAttribute("ProfileReady")~=true or (player:GetAttribute("SuperBoosts") or 0)<1 then return "You have no super-boosts." end
	if not Drinks.Equipped(player,"SuperBoostTool") then return "Equip a super-boost first." end
	local now=workspace:GetServerTimeNow()
	if (player:GetAttribute("SuperBoostUntil") or 0)>now then return "Your super-boost is still going." end
	player:SetAttribute("SuperBoosts",player:GetAttribute("SuperBoosts")-1)
	player:SetAttribute("SuperBoostUntil",now+Config.SuperBoost.Duration)
	player:SetAttribute("ConsumedKind","SuperBoost")
	player:SetAttribute("ConsumedSequence",(player:GetAttribute("ConsumedSequence") or 0)+1)
	save(player)
	return "Super-boost! Double speed for 2 minutes."
end

local function setup(found)
	-- Keep authored elves beside the board as well as the generated fallback.
	local spot=leaderboardSpot()
	if found:IsA("Model") then
		found:PivotTo(spot)
		local bounds,size=found:GetBoundingBox()
		found:PivotTo(found:GetPivot()+Vector3.yAxis*(spot.Position.Y-(bounds.Position.Y-size.Y/2)))
	elseif found:IsA("BasePart") then
		found.CFrame=spot*CFrame.new(0,found.Size.Y/2,0)
	end
	local part=anchorPart(found)
	if not part then return false end
	elf,anchor,home=found,part,found.Parent
	elf:SetAttribute("Jingles",true)
	print("Jingles the Elf: using "..elf:GetFullName())
	-- Keep him standing where he was placed.
	local humanoid=elf:IsA("Model") and elf:FindFirstChildWhichIsA("Humanoid",true)
	if humanoid then
		local root=elf:FindFirstChild("HumanoidRootPart",true) or elf.PrimaryPart
		if root then root.Anchored=true end
	else
		if elf:IsA("BasePart") then elf.Anchored=true end
		for _,piece in elf:GetDescendants() do if piece:IsA("BasePart") then piece.Anchored=true end end
	end
	local prompt=Instance.new("ProximityPrompt")
	prompt.Name="ChatToJingles"
	prompt.ActionText="Chat"
	prompt.ObjectText="Jingles the Elf"
	prompt.MaxActivationDistance=10
	prompt.RequiresLineOfSight=false
	prompt.Parent=anchor
	prompt.Triggered:Connect(Service.Greet)
	local function apply()
		elf.Parent=Shared:GetAttribute(Season.Attribute)==true and home or game.ServerStorage
	end
	Shared:GetAttributeChangedSignal(Season.Attribute):Connect(apply)
	apply()
	return true
end

function Service.Start()
	Players.PlayerRemoving:Connect(function(player) busy[player]=nil end)
	local found=findElf() or makeFallbackElf()
	if found and setup(found) then return end
	warn("Jingles the Elf: no elf found in Workspace yet. Name the elf model Jingles.")
	-- Pick him up if he is added later.
	local connection
	connection=workspace.DescendantAdded:Connect(function(object)
		if elf or not rank(object) or rank(object)>2 then return end
		task.defer(function()
			if not elf and object.Parent and setup(object) then connection:Disconnect() end
		end)
	end)
end

return Service
