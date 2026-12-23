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
local farmJobId=0
local farmRouteRadius=52
local farmRouteGroundY=-.12
local farmRouteSpeed=5.76
local farmTemplate
local farmJob
local activeFarmSnowfalls={}
local farmTravelSeconds=Config.SantaSnowfall.ArrivalSeconds
local farmSnowSeconds=Config.SantaSnowfall.Duration
local farmSaluteSeconds=Config.SantaSnowfall.SaluteSeconds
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
	local payload={Phase=phase,Balance=player:GetAttribute("CandyCanes") or 0,
		Price=Config.SantaSnowfall.CandyCanes,FriendPrice=Config.SantaSnowfall.FriendCandyCanes}
	if extra then for key,value in extra do payload[key]=value end end
	remotes.Feedback:FireClient(player,message or "","SantaFarm",payload)
end

local function farmJobPayload(job)
	return {
		JobId=job.Id,Target=job.Target,FieldCenter=job.FieldCenter,FieldSize=job.FieldSize,
		FieldHeight=job.FieldHeight,FieldFrame=job.FieldFrame,StartedAt=job.StartedAt,
		TravelSeconds=farmTravelSeconds,SnowSeconds=farmSnowSeconds,SaluteSeconds=farmSaluteSeconds,
		ReturnSeconds=job.ReturnSeconds,
		SnowfallStartedAt=job.SnowfallStartedAt,SnowfallUntil=job.SnowfallUntil,
		BuyerUserId=job.Buyer.UserId,TargetUserId=job.TargetPlayer.UserId,
		TargetName=job.TargetPlayer.DisplayName,Price=job.Price,
	}
end

local function farmBroadcast(phase,job,message,extra)
	local payload={Phase=phase}
	if job then for key,value in farmJobPayload(job) do payload[key]=value end end
	if extra then for key,value in extra do payload[key]=value end end
	remotes.Feedback:FireAllClients(message or "","SantaFarm",payload)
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

local function cancelFarmJob(job,message)
	if not job or farmJob~=job then return end
	farmJob=nil
	if not job.Applied then refund(job.Buyer,job,message) end
	farmBroadcast("Error",job,message or "Santa had to turn back. The snowfall was cancelled.")
end

function Service.CloseFarm(player)
	if not farmTalkers[player] then return end
	farmTalkers[player]=nil
	farmSend(player,"Close")
end

function Service.TalkFarm(player)
	if farmJob or not inSnowSeason() or not nearFarmRoute(player) then return end
	farmTalkers[player]=true
	farmSend(player,"Open",nil,{MyPrice=Config.SantaSnowfall.CandyCanes,
		FriendPrice=Config.SantaSnowfall.FriendCandyCanes})
end

local returnOffers=setmetatable({},{__mode="k"})
function Service.OpenReturn(player)
	if not returnOffers[player] or not inSnowSeason() then return end
	farmTalkers[player]="Return"
	farmSend(player,"ReturnOpen")
end

function Service.BuySnowfall(player,targetUserId)
	if not inSnowSeason() then return "Santa only visits when the snow is here." end
	local returning=farmTalkers[player]=="Return" and returnOffers[player]
	if not returning and (not farmTalkers[player] or not nearFarmRoute(player)) then return "Talk to Santa before ordering a snowfall." end
	if returning and targetUserId==nil then return "Choose another player in this server." end
	if farmJob then return "Santa is already heading to a field." end
	local targetPlayer=player
	if targetUserId~=nil then
		if typeof(targetUserId)~="number" or targetUserId%1~=0 then return "Choose a player from this server." end
		targetPlayer=Players:GetPlayerByUserId(targetUserId)
		if not targetPlayer or targetPlayer==player then return "Choose another player in this server." end
	end
	if targetPlayer:GetAttribute("ProfileReady")~=true then return "That player's farm is still loading." end
	local price=targetPlayer==player and Config.SantaSnowfall.CandyCanes or Config.SantaSnowfall.FriendCandyCanes
	local target,fieldCenter,fieldSize,fieldHeight,fieldFrame=Farm.SnowfallTarget(targetPlayer)
	if not target then return targetPlayer==player and "Your farm is still loading." or "That farm is still loading." end
	local balance=player:GetAttribute("CandyCanes") or 0
	if balance<price then return "You need "..price.." candy canes for a snowfall." end
	player:SetAttribute("CandyCanes",balance-price)
	if returning then returnOffers[player]=nil end
	for talker in farmTalkers do farmTalkers[talker]=nil end
	farmJobId+=1
	local job={Id=farmJobId,Buyer=player,TargetPlayer=targetPlayer,Price=price,Target=target,
		FieldCenter=fieldCenter,FieldSize=fieldSize,FieldHeight=fieldHeight,FieldFrame=fieldFrame,
		StartedAt=workspace:GetServerTimeNow()}
	local targetRadius=Vector2.new(target.Position.X,target.Position.Z).Magnitude
	job.ReturnSeconds=math.abs(targetRadius-farmRouteRadius)/farmRouteSpeed
	farmJob=job
	farmBroadcast("Traveling",job,nil)
	save(player)
	task.delay(math.max(0,job.StartedAt+farmTravelSeconds-workspace:GetServerTimeNow()),function()
		if farmJob~=job then return end
		if not inSnowSeason() or not targetPlayer.Parent or targetPlayer:GetAttribute("ProfileReady")~=true then
			cancelFarmJob(job,"The farm was not ready for the snowfall. Your candy canes were returned.")
			return
		end
		local snowfallUntil=Farm.ApplySnowfall(targetPlayer)
		if snowfallUntil==nil then
			cancelFarmJob(job,"The farm was not ready for the snowfall. Your candy canes were returned.")
			return
		end
		job.Applied=true
		if targetPlayer~=player then
			returnOffers[targetPlayer]=true
			remotes.Feedback:FireClient(player,"You delivered snowfall to "..targetPlayer.DisplayName)
			remotes.Feedback:FireClient(targetPlayer,"Snowfall received from "..player.DisplayName..". Return the favour?","SantaGift",{Phase="ReturnNotice"})
		else
			remotes.Feedback:FireClient(player,"Snowfall delivered.")
		end
		job.SnowfallStartedAt=job.StartedAt+farmTravelSeconds
		job.SnowfallUntil=snowfallUntil
		activeFarmSnowfalls[targetPlayer.UserId]=farmJobPayload(job)
		save(targetPlayer)
		farmBroadcast("Arrived",job,nil,{SnowfallUntil=snowfallUntil})
		task.delay(math.max(0,job.SnowfallStartedAt+farmSaluteSeconds+job.ReturnSeconds-workspace:GetServerTimeNow()),function()
			if farmJob~=job then return end
			farmJob=nil
			farmBroadcast("Complete",job,nil,{SnowfallUntil=snowfallUntil})
		end)
		task.delay(math.max(0,snowfallUntil-workspace:GetServerTimeNow()),function()
			local latest=activeFarmSnowfalls[targetPlayer.UserId]
			if latest and latest.JobId==job.Id then activeFarmSnowfalls[targetPlayer.UserId]=nil end
		end)
	end)
	return nil
end

function Service.Cleanup(player)
	returnOffers[player]=nil
	farmTalkers[player]=nil
	if farmJob and (farmJob.Buyer==player or farmJob.TargetPlayer==player) then
		cancelFarmJob(farmJob,"Santa had to turn back. The snowfall was cancelled.")
	end
	local snowfall=activeFarmSnowfalls[player.UserId]
	if snowfall then
		activeFarmSnowfalls[player.UserId]=nil
		farmBroadcast("StopStorm",nil,nil,{TargetUserId=player.UserId,JobId=snowfall.JobId})
	end
end

local function cancelSeasonalVisits()
	for player in farmTalkers do farmTalkers[player]=nil;farmSend(player,"Close") end
	if farmJob then cancelFarmJob(farmJob,"The snow has stopped. Your candy canes were returned.") end
	table.clear(activeFarmSnowfalls)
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
	Players.PlayerAdded:Connect(function(player)
		task.spawn(function()
			for _=1,120 do
				if not player.Parent then return end
				if player:GetAttribute("ProfileReady")==true then
					local job=farmJob
					if job and inSnowSeason() then farmSend(player,"Traveling",nil,farmJobPayload(job)) end
					for _,snowfall in activeFarmSnowfalls do
						if inSnowSeason() then farmSend(player,"Storm",nil,snowfall) end
					end
					return
				end
				task.wait(.5)
			end
		end)
	end)
	remotes:GetAttributeChangedSignal("SnowSeason"):Connect(function()
		if not inSnowSeason() then cancelSeasonalVisits() end
	end)
end

return Service
