-- Only covered mining spaces change ambient light; outdoor/village lighting stays as authored.
local Lighting=game:GetService("Lighting");local Run=game:GetService("RunService")
local player=game.Players.LocalPlayer;local map=workspace:WaitForChild("MiningValley")
local roofs={};local function added(p)if p:IsA("BasePart") and (p.Name=="Tunnel ceiling" or p.Name=="Cavern ceiling") then roofs[p]=true end end
for _,p in map:GetDescendants() do added(p) end;map.DescendantAdded:Connect(added);map.DescendantRemoving:Connect(function(p)roofs[p]=nil end)
local original={Ambient=Lighting.Ambient,OutdoorAmbient=Lighting.OutdoorAmbient,EnvironmentDiffuseScale=Lighting.EnvironmentDiffuseScale,EnvironmentSpecularScale=Lighting.EnvironmentSpecularScale}
local dark={Ambient=Color3.fromRGB(5,7,11),OutdoorAmbient=Color3.fromRGB(5,7,11),EnvironmentDiffuseScale=.08,EnvironmentSpecularScale=.1}
local elapsed=0;local inside=false
Run.Heartbeat:Connect(function(dt)
 elapsed+=dt;if elapsed<.2 then return end;elapsed=0
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 local list={};for p in roofs do if p.Parent then table.insert(list,p) end end
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances=list
 local covered=root and workspace:Raycast(root.Position,Vector3.new(0,180,0),params)~=nil or false
 if covered~=inside then inside=covered;player:SetAttribute("LocalCoveredMine",inside)
  game:GetService("TweenService"):Create(Lighting,TweenInfo.new(.5),inside and dark or original):Play()
 end
end)
local torches=workspace:WaitForChild("SharedTorches")
local Model=require(game.ReplicatedStorage.Mining.TorchModel)
local timer=0
Run.Heartbeat:Connect(function(dt)
 timer+=dt;if timer<.15 then return end;timer=0
 local now=workspace:GetServerTimeNow()
 for _,torch in torches:GetChildren() do
  local light=torch:FindFirstChild("Torch light",true);local fire=torch:FindFirstChild("Torch flame",true)
  local remaining=(torch:GetAttribute("ExpiresAt") or now)-now
  if light and fire then
   local brightness=Model.Brightness(remaining,now,torch:GetPivot().Position.X)
   light.Brightness=brightness;fire.Enabled=brightness>.4
  end
 end
end)
