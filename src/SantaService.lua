local Players=game:GetService("Players")
local remotes=game.ReplicatedStorage.Mining
local Clock=require(remotes.EventClock)
local Schedule=require(remotes.EventSchedule)
local Progression=require(remotes.Progression)
local Rules=require(remotes.Rules)
local Profiles=require(script.Parent.ProfileStore)
local Items=require(script.Parent.BagItems)
local Shop=require(script.Parent.ShopService)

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
 if not Schedule.State("Christmas",now).Open then return end
 local date=DateTime.fromUnixTimestamp(now):ToUniversalTime()
 local year=date.Month==12 and date.Year or date.Year-1
 if (claimedYear or 0)>=year then return "Claimed",year end
 if date.Month==12 and date.Day<25 then return "Waiting",year end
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

return Service
