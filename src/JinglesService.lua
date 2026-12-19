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

-- The original elf is bundled in ServerStorage so every build uses the same model.
local function leaderboardSpot()
	local frame,scale=Market.LeaderboardPlacement({CFrame=CFrame,Vector3=Vector3})
	local origin=frame*Vector3.new(-12,2*scale,-3)
	return CFrame.lookAt(origin,Vector3.new(0,origin.Y,0))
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
	-- Place the original elf beside the leaderboard.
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
	-- Keep the original rig and its accessories together at the market.
	if elf:IsA("BasePart") then elf.Anchored=true end
	for _,piece in elf:GetDescendants() do
		if piece:IsA("BasePart") then
			piece.Anchored=true
			piece.CanCollide=false
		end
	end
	local nameplate=Instance.new("BillboardGui")
	nameplate.Name="JinglesName"
	nameplate.Size=UDim2.fromOffset(120,24)
	nameplate.StudsOffsetWorldSpace=Vector3.new(0,2.1,0)
	nameplate.MaxDistance=32
	nameplate.LightInfluence=0
	nameplate.Parent=anchor
	local name=Instance.new("TextLabel")
	name.Text="Jingles"
	name.Size=UDim2.fromScale(1,1)
	name.BackgroundTransparency=1
	name.Font=Enum.Font.GothamBold
	name.TextSize=18
	name.TextColor3=Color3.new(1,1,1)
	name.TextStrokeTransparency=.35
	name.Parent=nameplate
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
	if elf then return end
	local template=game:GetService("ServerStorage"):FindFirstChild("JinglesTemplate")
	if not template or not template:IsA("Model") then
		warn("Jingles the Elf: the elf is unavailable.")
		return
	end
	local found=template:Clone()
	found.Name="Jingles"
	found.Parent=workspace
	if not setup(found) then found:Destroy() end
end

return Service
