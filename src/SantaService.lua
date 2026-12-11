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

local farmSanta
local farmPrompt
local farmTorso
local farmTalker
local farmJob
local farmRouteIndex=1
local farmRoute={}
local farmOffsets={}
local farmShoulders={}
local farmHips={}
local farmFootOffset=0
local farmMap
local lastFarmPose=CFrame.new()
local farmSoundId="rbxassetid://138079767"
local farmWalkSpeed=7.2
local function inSnowSeason()
	return SnowSeason.Active(Clock.Now()) and remotes:GetAttribute("SnowSeason")==true
end

local function farmNearRoute(player)
	if not player or player:GetAttribute("ProfileReady")~=true or player:GetAttribute("Teleporting") or #farmRoute==0 then return false end
	local character=player.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health<=0 or root.Anchored or humanoid.Sit then return false end
	local position=Vector3.new(root.Position.X,0,root.Position.Z)
	local nearest=math.huge
	for index,start in farmRoute do
		local finish=farmRoute[index%#farmRoute+1]
		local segment=finish-start
		local alpha=math.clamp((position-start):Dot(segment)/segment:Dot(segment),0,1)
		nearest=math.min(nearest,(position-(start+segment*alpha)).Magnitude)
	end
	return nearest<=14 and math.abs(root.Position.Y-farmTorso.Position.Y)<=20
end

local function farmSend(player,phase,message)
	if player and player.Parent then
		remotes.Feedback:FireClient(player,message or "","SantaFarm",{
			Phase=phase,Balance=player:GetAttribute("CandyCanes") or 0,Price=Config.SantaSnowfall.CandyCanes,
		})
	end
end

local function ringPoint(index)
	return farmRoute[(index-1)%#farmRoute+1]
end

local function farmGroundPosition()
	return Vector3.new(farmTorso.Position.X,farmTorso.Position.Y+farmFootOffset,farmTorso.Position.Z)
end

local function closestRing(position)
	local closest,distance=1,math.huge
	for index,point in farmRoute do
		local candidate=Vector3.new(point.X,position.Y,point.Z)
		local current=(candidate-position).Magnitude
		if current<distance then closest,distance=index,current end
	end
	return closest
end

local function drawFarmSanta(position,direction,elapsed,raise)
	local flat=Vector3.new(direction.X,0,direction.Z)
	if flat.Magnitude<.01 then flat=lastFarmPose.LookVector else flat=flat.Unit end
	local current=farmGroundPosition()
	local moving=(Vector3.new(position.X,0,position.Z)-Vector3.new(current.X,0,current.Z)).Magnitude>.01
	local walking=moving and not raise
	if farmSanta:GetAttribute("SantaWalking")~=walking then farmSanta:SetAttribute("SantaWalking",walking) end
	local saluting=raise>0
	if farmSanta:GetAttribute("SantaSaluting")~=saluting then farmSanta:SetAttribute("SantaSaluting",saluting) end
	local stride=walking and math.sin(elapsed*math.pi*3.1)*.43 or 0
	local bob=walking and math.abs(math.sin(elapsed*math.pi*3.1))*.09 or 0
	local torsoPosition=Vector3.new(position.X,position.Y-farmFootOffset+bob,position.Z)
	local torsoFrame=CFrame.lookAt(torsoPosition,torsoPosition+flat)
	lastFarmPose=torsoFrame
	farmSanta:PivotTo(torsoFrame)
	farmTorso.CFrame=torsoFrame
	for part,offset in farmOffsets do
		if part==farmTorso or not part.Parent then continue end
		if farmShoulders[part] then
			local shoulder=farmShoulders[part]
			local lift=raise and shoulder.Sign*(1.92*raise) or 0
			local swing=walking and -shoulder.Sign*stride*.54 or 0
			part.CFrame=torsoFrame*CFrame.new(shoulder.Position)*CFrame.Angles(swing,0,lift)*shoulder.ToPart
		elseif farmHips[part] then
			local hip=farmHips[part]
			local swing=walking and hip.Sign*stride or 0
			part.CFrame=torsoFrame*CFrame.new(hip.Position)*CFrame.Angles(swing,0,0)*hip.ToPart
		else
			part.CFrame=torsoFrame*offset
		end
	end
end

local function visibleFarmSanta(visible)
	if not farmSanta then return end
	if visible then
		if farmSanta.Parent~=farmMap then farmSanta.Parent=farmMap end
		farmPrompt.Enabled=farmTalker==nil and farmJob==nil
	else
		farmPrompt.Enabled=false
		if farmTalker then farmSend(farmTalker,"Close") end
		farmTalker=nil
		if farmJob and farmJob.Player.Parent then
			farmJob.Player:SetAttribute("CandyCanes",(farmJob.Player:GetAttribute("CandyCanes") or 0)+farmJob.Price)
			farmSend(farmJob.Player,"Error","Santa has gone home. Your candy canes were returned.")
			task.spawn(Profiles.Save,farmJob.Player,false)
		end
		farmJob=nil
		farmSanta:SetAttribute("SantaWorking",false)
		farmSanta.Parent=game.ServerStorage
	end
end

function Service.CloseFarm(player)
	if farmTalker~=player or farmJob then return end
	farmTalker=nil
	farmSend(player,"Close")
	if farmPrompt then farmPrompt.Enabled=inSnowSeason() end
end

function Service.TalkFarm(player)
	if not inSnowSeason() or not farmNearRoute(player) then return end
	if farmJob or farmTalker then
		farmSend(player,"Error","Santa is helping another farmer right now.")
		return
	end
	farmTalker=player
	if farmPrompt then farmPrompt.Enabled=false end
	farmSend(player,"Open")
end

function Service.BuySnowfall(player)
	local price=Config.SantaSnowfall.CandyCanes
	if not inSnowSeason() then return "Santa only visits when the snow is here." end
	if farmTalker~=player or not farmNearRoute(player) then return "Talk to Santa before ordering a snowfall." end
	if farmJob then return "Santa is already on his way to a farm." end
	local target=Farm.SnowfallTarget(player)
	if not target then return "Your farm is still loading." end
	local balance=player:GetAttribute("CandyCanes") or 0
	if balance<price then return "You need "..price.." candy canes for a snowfall." end
	player:SetAttribute("CandyCanes",balance-price)
	farmPrompt.Enabled=false
	local current=closestRing(farmTorso.Position)
	local destination=closestRing(target)
	local forward=(destination-current)%#farmRoute
	local backward=(current-destination)%#farmRoute
	local step=forward<=backward and 1 or -1
	local distance=math.min(forward,backward)
	local points={}
	for offset=1,distance do table.insert(points,ringPoint(current+step*offset)) end
	table.insert(points,target)
	farmJob={Player=player,Target=target,Points=points,Next=1,Price=price,Stage="Travel",Paid=true}
	farmSanta:SetAttribute("SantaWorking",true)
	farmTalker=nil
	farmSend(player,"Traveling")
	task.spawn(Profiles.Save,player,false)
	return nil
end

function Service.StartFarm(map)
	if farmSanta then return end
	local scene=game.ServerStorage:FindFirstChild("Santa and sleigh")
	local source=scene and scene:FindFirstChild("Santa Claus")
	if not source or not source:IsA("Model") then
		warn("Santa: missing the bundled Santa Claus model.")
		return
	end
	farmMap=map
	farmSanta=source:Clone()
	farmSanta.Name="Farm Santa"
	farmTorso=farmSanta:FindFirstChild("Torso")
	if not farmTorso then farmSanta:Destroy();farmSanta=nil;return end
	farmSanta.PrimaryPart=farmTorso
	local pivot=farmTorso.CFrame
	local bounds,size=farmSanta:GetBoundingBox()
	farmFootOffset=(bounds.Position.Y-size.Y/2)-pivot.Position.Y
	for _,item in farmSanta:GetDescendants() do
		if item:IsA("BasePart") then
			farmOffsets[item]=pivot:ToObjectSpace(item.CFrame)
			item.Anchored=true;item.CanCollide=false;item.CanTouch=false
		elseif item:IsA("JointInstance") or item:IsA("WeldConstraint") then
			item:Destroy()
		end
	end
	for _,entry in {{"Left Arm",-1,true},{"Right Arm",1,true},{"Left Leg",-1,false},{"Right Leg",1,false}} do
		local part=farmSanta:FindFirstChild(entry[1])
		if part and farmOffsets[part] then
			local isArm=entry[3]
			local joint=Vector3.new(entry[2]*(isArm and farmTorso.Size.X/2 or farmTorso.Size.X/4),isArm and farmTorso.Size.Y/4 or -farmTorso.Size.Y/2,0)
			local pose={Position=joint,ToPart=CFrame.new(joint):ToObjectSpace(farmOffsets[part]),Sign=entry[2]}
			if isArm then farmShoulders[part]=pose else farmHips[part]=pose end
		end
	end
	farmPrompt=Instance.new("ProximityPrompt")
	farmPrompt.Name="TalkToSanta"
	farmPrompt.ActionText="Talk"
	farmPrompt.ObjectText="Santa Claus"
	farmPrompt.MaxActivationDistance=10
	farmPrompt.RequiresLineOfSight=false
	farmPrompt.HoldDuration=0
	farmPrompt.Parent=farmTorso
	farmPrompt.Triggered:Connect(function(player)
		Service.TalkFarm(player)
	end)
	farmSanta.Parent=game.ServerStorage
	local radius,points=52,16
	for index=1,points do
		local angle=(index-1)*math.pi*2/points
		farmRoute[index]=Vector3.new(math.cos(angle)*radius,0,math.sin(angle)*radius)
	end
	local sound=Instance.new("Sound")
	sound.Name="Santa Ho Ho Ho"
	sound.SoundId=farmSoundId
	sound.Volume=.8
	sound.RollOffMinDistance=8
	sound.RollOffMaxDistance=100
	sound.Parent=farmTorso
	remotes:GetAttributeChangedSignal("SnowSeason"):Connect(function()
		visibleFarmSanta(inSnowSeason())
	end)
	visibleFarmSanta(inSnowSeason())
	local last=ringPoint(farmRouteIndex)
	drawFarmSanta(last,Vector3.new(1,0,0),0,0)
	task.spawn(function()
		local elapsed=0
		while task.wait(.05) do
			if not inSnowSeason() then
				visibleFarmSanta(false)
				continue
			end
			visibleFarmSanta(true)
			elapsed+=.05
			if farmJob then
				local job=farmJob
				if job.Player.Parent==nil then
					farmSanta:SetAttribute("SantaWorking",false)
					farmJob=nil
					farmPrompt.Enabled=true
					continue
				end
				if job.Stage=="Travel" then
					local target=job.Points and job.Points[job.Next] or job.Target
					local current=farmGroundPosition()
					local offset=target-current
					if offset.Magnitude<=farmWalkSpeed*.05 then
						drawFarmSanta(target,offset,elapsed,0)
						if job.Points and job.Next<#job.Points then job.Next+=1 else
							job.Stage="Salute";job.SaluteAt=os.clock()
							farmSanta:FindFirstChild("Santa Ho Ho Ho",true):Play()
						end
					else
						local delta=offset.Unit*farmWalkSpeed*.05
						last=current+delta
						drawFarmSanta(last,offset,elapsed,0)
					end
				elseif job.Stage=="Salute" then
					local alpha=math.clamp((os.clock()-job.SaluteAt)/.35,0,1)
					drawFarmSanta(farmGroundPosition(),lastFarmPose.LookVector,elapsed,alpha)
					if os.clock()-job.SaluteAt>=2.35 then
						local watered=Farm.ApplySnowfall(job.Player)
						if watered==nil then
							job.Player:SetAttribute("CandyCanes",(job.Player:GetAttribute("CandyCanes") or 0)+job.Price)
							farmSend(job.Player,"Error","Your farm is unavailable. Your candy canes were returned.")
							task.spawn(Profiles.Save,job.Player,false)
						else
							task.spawn(Profiles.Save,job.Player,false)
							farmSend(job.Player,"Complete","Ho ho ho! Snowfall is watering crops across your field.")
							task.delay(3,function() if job.Player.Parent then farmSend(job.Player,"Close") end end)
						end
						farmTalker=nil
						farmPrompt.Enabled=true
						farmRouteIndex=closestRing(farmGroundPosition())
						farmSanta:SetAttribute("SantaWorking",false)
						farmJob=nil
					end
				end
			elseif farmTalker then
				if not farmNearRoute(farmTalker) then
					local player=farmTalker;farmTalker=nil;farmSend(player,"Close");farmPrompt.Enabled=true
				end
				drawFarmSanta(farmGroundPosition(),lastFarmPose.LookVector,elapsed,0)
			else
				local target=ringPoint(farmRouteIndex)
				local current=farmGroundPosition()
				local offset=target-current
				if offset.Magnitude<=farmWalkSpeed*.05 then
					farmRouteIndex=farmRouteIndex%#farmRoute+1
					target=ringPoint(farmRouteIndex)
					offset=target-current
				end
				local delta=offset.Unit*math.min(farmWalkSpeed*.05,offset.Magnitude)
				last=current+delta
				drawFarmSanta(last,offset,elapsed,0)
			end
		end
	end)
end

return Service
