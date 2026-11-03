local Players=game:GetService("Players")
local Economy=require(script.Parent.Economy)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Access=require(game.ReplicatedStorage.Mining.AccessRules)
local Delivery={}
function Delivery.Bind(zone)
 local elapsed=0; local inside={}; local connection
 connection=game:GetService("RunService").Heartbeat:Connect(function(dt)
  elapsed+=dt; if elapsed<.2 then return end; elapsed=0
  if not zone.Parent then connection:Disconnect(); return end
  for _,player in ipairs(Players:GetPlayers()) do
   local character=player.Character
   local root=character and character:FindFirstChild("HumanoidRootPart")
   local humanoid=character and character:FindFirstChildOfClass("Humanoid")
   local near=false
   if root and humanoid and humanoid.Health>0 and player:GetAttribute("ProfileReady") and Access.Allowed(Progression.PlayerLevel(player),"OreDropOff") then
    local p=zone.CFrame:PointToObjectSpace(root.Position); local half=zone.Size/2
    near=math.abs(p.X)<=half.X and math.abs(p.Y)<=half.Y and math.abs(p.Z)<=half.Z
   end
   if near then
    local count=Economy.DepositAll(player)
    if count>0 then
     player:SetAttribute("DepositTipTriggered",true)
     game.ReplicatedStorage.Mining.Feedback:FireClient(player,"Stored "..count.." ore"..(count==1 and "" or "s").." in the warehouse.")
    elseif not inside[player] then
     game.ReplicatedStorage.Mining.Feedback:FireClient(player,"Ore drop-off • deposits automatically, up to warehouse capacity.")
    end
    inside[player]=true
   else inside[player]=nil end
  end
  for player in pairs(inside) do if not player.Parent then inside[player]=nil end end
 end)
 zone.Destroying:Connect(function() connection:Disconnect() end)
end
return Delivery
