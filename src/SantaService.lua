local Players=game:GetService("Players")
local remotes=game.ReplicatedStorage.Mining
local Clock=require(remotes.EventClock)
local Schedule=require(remotes.EventSchedule)
local Progression=require(remotes.Progression)
local Rules=require(remotes.Rules)
local Profiles=require(script.Parent.ProfileStore)
local Items=require(script.Parent.BagItems)
local Shop=require(script.Parent.ShopService)
local Farm=require(script.Parent.FarmService)
local Config=require(remotes.Config)
local SnowSeason=require(remotes.SnowSeason)

local Service={}
local range=12
local anchor
local cocoaAnchor
local cocoaVisits=setmetatable({},{__mode="k"})
local offerId=0
local cocoaCost=5
local visits=setmetatable({},{__mode="k"})
local busy=setmetatable({},{__mode="k"})

function Service.Offer(now,claimedYear)
 local season=Schedule.State("Christmas",now)
 if not season.Open then return end
 local year=season.SeasonYear
 local giftOpens=DateTime.fromUniversalTime(year,12,25,0,0,0).UnixTimestamp
 if now<giftOpens then return "Waiting",year end
 if (claimedYear or 0)>=year then return "Claimed",year end
 return "Ready",year
end

local function nearby(player,anchor)
 if not anchor or not anchor:IsDescendantOf(workspace) or not player.Parent
  or player:GetAttribute("ProfileReady")~=true or player:GetAttribute("Teleporting") then return false end
 local character=player.Character
 local root=character and character:FindFirstChild("HumanoidRootPart")
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 if not root or not humanoid or humanoid.Health<=0 or root.Anchored or humanoid.Sit then return false end
 local offset=anchor.Position-root.Position
 if offset.Magnitude>range then return false end
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Include
 params.FilterDescendantsInstances={workspace.MiningValley}
 params.RespectCanCollide=true
 local hit=workspace:Raycast(root.Position,offset,params)
 return not hit or hit.Instance:IsDescendantOf(anchor.Parent)
end

local function send(player,phase,year)
 remotes.Feedback:FireClient(player,"","SantaGift",{Phase=phase,Year=year})
end

function Service.Claim(player,offeredYear)
 local visit=visits[player]
 if busy[player] or not visit or visit.Phase~="Ready" or offeredYear~=visit.Year then return end
 local message
 local function eligible()
  local phase,year=Service.Offer(Clock.Now(),player:GetAttribute("SantaGiftYear"))
  if phase~="Ready" or year~=offeredYear or not nearby(player,anchor) then return false end
  if Rules.BagUsed(player)>=Progression.Capacity(player) then
   message="Make room in your bag for the Snow Pickaxe."
   return false
  end
  return true
 end
 if not eligible() then return message end
 busy[player]=true
 local awarded=false
 Profiles.GrantReward(player,function()
  if not eligible() then return false end
  Items.Pickaxe(player,"Snow")
  player.OwnedPickaxes:SetAttribute("Snow",true)
  player:SetAttribute("SantaGiftYear",offeredYear)
  awarded=true
  return true
 end)
 busy[player]=nil
 if awarded then
  if player.Parent then Shop.Give(player) end
  return
 end
 return message or "Try claiming your present again in a moment."
end

local function cocoaPhase(player)
 return (player:GetAttribute("Snowballs") or 0)>=cocoaCost and "CocoaOffer" or "CocoaGreeting"
end

local function sendCocoa(player,phase,id)
 remotes.Feedback:FireClient(player,"","MrsClaus",{Phase=phase,Year=id})
end

function Service.Exchange(player,id)
 local visit=cocoaVisits[player]
 if not visit or visit.Id~=id or visit.Phase~="CocoaOffer" or visit.Busy then return end
 local function eligible()
  return cocoaVisits[player]==visit and nearby(player,cocoaAnchor)
   and Schedule.State("Christmas",Clock.Now()).Open and cocoaPhase(player)=="CocoaOffer"
 end
 if not eligible() then return end
 visit.Busy=true
 local exchanged=false
 Profiles.GrantReward(player,function()
  if not eligible() then return false end
  player:SetAttribute("Snowballs",player:GetAttribute("Snowballs")-cocoaCost)
  player:SetAttribute("HotChocolates",(player:GetAttribute("HotChocolates") or 0)+1)
  exchanged=true
  visit.Phase="Exchanged"
  if player.Parent then sendCocoa(player,"Close",id) end
  return true
 end)
 visit.Busy=false
 if not exchanged and eligible() then return "Try again in a moment." end
end

function Service.Start(scene,winter)
 if anchor or cocoaAnchor then return end
 local santa=scene and scene:FindFirstChild("Santa Claus")
 anchor=santa and santa:FindFirstChild("Torso")
 local lodge=winter and winter:FindFirstChild("Holly Lodge")
 local mrs=lodge and lodge:FindFirstChild("Mrs. Claus")
 cocoaAnchor=mrs and mrs:FindFirstChild("Face")
 if not anchor and not cocoaAnchor then return end
 task.spawn(function()
  while task.wait(.3) do
   local now=Clock.Now()
   local christmasOpen=Schedule.State("Christmas",now).Open
   for _,player in Players:GetPlayers() do
    local cocoa=cocoaVisits[player]
    if christmasOpen and nearby(player,cocoaAnchor) then
     local phase=cocoaPhase(player)
     if not cocoa or (cocoa.Phase~=phase and cocoa.Phase~="Exchanged" and not cocoa.Busy) then
      offerId+=1
      cocoaVisits[player]={Phase=phase,Id=offerId}
      sendCocoa(player,phase,offerId)
     end
    elseif cocoa then
     cocoaVisits[player]=nil
     sendCocoa(player,"Close",cocoa.Id)
    end
    local phase,year
    if nearby(player,anchor) then phase,year=Service.Offer(now,player:GetAttribute("SantaGiftYear")) end
    local old=visits[player]
    if phase and (not old or old.Phase~=phase or old.Year~=year) then
     visits[player]={Phase=phase,Year=year}
     send(player,phase,year)
    elseif not phase and old then
     visits[player]=nil
     send(player,"Close")
    end
   end
  end
 end)
end

local farmTalkers=setmetatable({},{__mode="k"})
local farmJobs=setmetatable({},{__mode="k"})
local farmJobId=0
local farmRouteRadius=52
local farmRouteGroundY=-.12
local farmTemplate
local function inSnowSeason()
	return SnowSeason.Active(Clock.Now()) and remotes:GetAttribute("SnowSeason")==true
end

local function nearFarmRoute(player)
	if not player or player:GetAttribute("ProfileReady")~=true or player:GetAttribute("Teleporting") then return false end
	local character=player.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health<=0 or root.Anchored or humanoid.Sit then return false end
	local radius=Vector2.new(root.Position.X,root.Position.Z).Magnitude
	return math.abs(radius-farmRouteRadius)<=14 and math.abs(root.Position.Y-farmRouteGroundY)<=20
end

local function farmSend(player,phase,message,extra)
	if not player or not player.Parent then return end
	local payload={Phase=phase,Balance=player:GetAttribute("CandyCanes") or 0,Price=Config.SantaSnowfall.CandyCanes}
	if extra then for key,value in extra do payload[key]=value end end
	remotes.Feedback:FireClient(player,message or "","SantaFarm",payload)
end

local function save(player)
	if player and player.Parent and player:GetAttribute("ProfileReady")==true then task.spawn(Profiles.Save,player,false) end
end

local function refund(player,job,message)
	if not job or job.Refunded then return end
	job.Refunded=true
	if player and player.Parent then
		player:SetAttribute("CandyCanes",(player:GetAttribute("CandyCanes") or 0)+job.Price)
		farmSend(player,"Error",message or "Santa had to turn back. Your candy canes were returned.")
		save(player)
	end
end

function Service.CloseFarm(player)
	if farmTalkers[player] then
		farmTalkers[player]=nil
		farmSend(player,"Close")
	end
end

function Service.TalkFarm(player)
	if not inSnowSeason() or not nearFarmRoute(player) or farmJobs[player] then return end
	farmTalkers[player]=true
	farmSend(player,"Open")
end

function Service.BuySnowfall(player)
	local price=Config.SantaSnowfall.CandyCanes
	if not inSnowSeason() then return "Santa only visits when the snow is here." end
	if not farmTalkers[player] or not nearFarmRoute(player) then return "Talk to Santa before ordering a snowfall." end
	if farmJobs[player] then return "Santa is already on his way to your farm." end
	local target,fieldCenter,fieldSize,fieldHeight,fieldFrame=Farm.SnowfallTarget(player)
	if not target then return "Your farm is still loading." end
	local balance=player:GetAttribute("CandyCanes") or 0
	if balance<price then return "You need "..price.." candy canes for a snowfall." end
	player:SetAttribute("CandyCanes",balance-price)
	farmTalkers[player]=nil
	farmJobId+=1
	local job={Id=farmJobId,Price=price,Target=target,FieldCenter=fieldCenter,FieldSize=fieldSize,FieldHeight=fieldHeight}
	farmJobs[player]=job
	farmSend(player,"Traveling",nil,{JobId=job.Id,Target=job.Target,FieldCenter=job.FieldCenter,FieldSize=job.FieldSize,FieldHeight=job.FieldHeight,FieldFrame=fieldFrame})
	save(player)
	task.delay(90,function()
		if farmJobs[player]~=job then return end
		farmJobs[player]=nil
		refund(player,job)
	end)
	return nil
end

function Service.Arrived(player,jobId)
	local job=farmJobs[player]
	if not job or job.Id~=jobId or not inSnowSeason() then return end
	local watered=Farm.ApplySnowfall(player)
	if watered==nil then
		farmJobs[player]=nil
		refund(player,job,"Your farm was not ready for the snowfall. Your candy canes were returned.")
		return
	end
	farmJobs[player]=nil
	farmSend(player,"Complete","Snowfall delivered.",{Watered=watered})
	task.delay(3,function()
		if player.Parent and not farmJobs[player] then farmSend(player,"Close") end
	end)
end

function Service.Cleanup(player)
	farmTalkers[player]=nil
	local job=farmJobs[player]
	farmJobs[player]=nil
	if job then refund(player,job) end
end

local function cancelSeasonalVisits()
	for player in farmTalkers do farmTalkers[player]=nil;farmSend(player,"Close") end
	for player,job in farmJobs do
		farmJobs[player]=nil
		refund(player,job,"The snow has stopped. Your candy canes were returned.")
	end
end

function Service.StartFarm()
	if farmTemplate then return end
	local scene=game.ServerStorage:FindFirstChild("Santa and sleigh")
	local source=scene and scene:FindFirstChild("Santa Claus")
	if not source or not source:IsA("Model") then
		warn("Santa: missing the bundled Santa Claus model.")
		return
	end
	local old=remotes:FindFirstChild("FarmSantaTemplate")
	if old then old:Destroy() end
	farmTemplate=source:Clone()
	farmTemplate.Name="FarmSantaTemplate"
	local sound=farmTemplate:FindFirstChild("Santa Ho Ho Ho",true)
	if not sound then
		sound=Instance.new("Sound")
		sound.Name="Santa Ho Ho Ho"
		sound.SoundId="rbxassetid://138079767"
		sound.Volume=.8
		sound.RollOffMinDistance=8
		sound.RollOffMaxDistance=100
		sound.Parent=farmTemplate:FindFirstChild("Torso") or farmTemplate
	end
	farmTemplate.Parent=remotes
	remotes:GetAttributeChangedSignal("SnowSeason"):Connect(function()
		if not inSnowSeason() then cancelSeasonalVisits() end
	end)
end

return Service
