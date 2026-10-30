-- Only covered mining spaces change ambient light; outdoor/village lighting stays as authored.
local Lighting=game:GetService("Lighting");local Run=game:GetService("RunService")
local player=game.Players.LocalPlayer;local map=workspace:WaitForChild("MiningValley")
local roofs={};local function added(p)if p:IsA("BasePart") and (p.Name=="Tunnel ceiling" or p.Name=="Cavern ceiling") then roofs[p]=true end end
for _,p in map:GetDescendants() do added(p) end;map.DescendantAdded:Connect(added);map.DescendantRemoving:Connect(function(p)roofs[p]=nil end)
local original={Ambient=Lighting.Ambient,OutdoorAmbient=Lighting.OutdoorAmbient,EnvironmentDiffuseScale=Lighting.EnvironmentDiffuseScale,EnvironmentSpecularScale=Lighting.EnvironmentSpecularScale,ClockTime=Lighting.ClockTime,Brightness=Lighting.Brightness,ExposureCompensation=Lighting.ExposureCompensation,FogColor=Lighting.FogColor,FogStart=Lighting.FogStart,FogEnd=Lighting.FogEnd}
local moon={Ambient=Color3.fromRGB(85,94,111),OutdoorAmbient=Color3.fromRGB(110,123,143),EnvironmentDiffuseScale=.5,EnvironmentSpecularScale=.35,ClockTime=.2,Brightness=1.7,ExposureCompensation=.08,FogColor=Color3.fromRGB(55,65,79),FogStart=12,FogEnd=58}
local air=Lighting:FindFirstChildOfClass('Atmosphere');local airOriginal=air and {Density=air.Density,Offset=air.Offset,Color=air.Color,Decay=air.Decay,Haze=air.Haze}
if not air then air=Instance.new('Atmosphere');air.Density=0;air.Parent=Lighting;airOriginal={Density=0,Offset=air.Offset,Color=air.Color,Decay=air.Decay,Haze=air.Haze} end
local grade=Instance.new('ColorCorrectionEffect');grade.Name='Local forest moonlight';grade.Saturation=-.2;grade.Contrast=.07;grade.TintColor=Color3.fromRGB(207,221,246);grade.Enabled=false;grade.Parent=Lighting
local mode;local lightTween;local airTween
local dark={Ambient=Color3.fromRGB(5,7,11),OutdoorAmbient=Color3.fromRGB(5,7,11),EnvironmentDiffuseScale=.08,EnvironmentSpecularScale=.1}
-- Atmosphere suppresses distance fog, so detach it locally only inside the woods.
local sightLights={}
local function sightAdded(v)
 if v:IsA('PointLight') and (v.Name=='Torch light' or v:GetAttribute('ForestSightLight')) then sightLights[v]=true end
end
for _,v in workspace:GetDescendants() do sightAdded(v) end
workspace.DescendantAdded:Connect(sightAdded);workspace.DescendantRemoving:Connect(function(v)sightLights[v]=nil end)
local function forestSight(root)
 local boost=0;local now=workspace:GetServerTimeNow()
 for light in sightLights do
  local holder=light.Parent
  if holder and holder:IsA('BasePart') and light.Enabled and light.Brightness>0 then
   local valid=true;local ancestor=holder
   while ancestor and ancestor~=workspace do
    local expires=ancestor:GetAttribute('ExpiresAt') or ancestor:GetAttribute('BurnUntil')
    if expires and expires<=now then valid=false;break end
    ancestor=ancestor.Parent
   end
   local distance=(holder.Position-root.Position).Magnitude;local reach=light:GetAttribute('ForestSightLight') and 30 or 26
   if valid and distance<reach then
    local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude
    ray.FilterDescendantsInstances={player.Character,holder}
    local obstruction=workspace:Raycast(root.Position,holder.Position-root.Position,ray)
    if not obstruction or (obstruction.Position-holder.Position).Magnitude<1 then
     boost=math.max(boost,(light:GetAttribute('ForestSightLight') and 32 or 52)*(1-distance/reach))
    end
   end
  end
 end
 return 58+boost
end
local elapsed=0;local inside=false
Run.Heartbeat:Connect(function(dt)
 elapsed+=dt;if elapsed<.2 then return end;elapsed=0
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 local list={};for p in roofs do if p.Parent then table.insert(list,p) end end
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances=list
 local covered=root and workspace:Raycast(root.Position,Vector3.new(0,180,0),params)~=nil or false
 local forest=map:FindFirstChild('Halloween forest');local frame=forest and forest:GetAttribute('ForestFrame');local at=root and frame and frame:PointToObjectSpace(root.Position)
 local seasonal=at~=nil and math.abs(at.X)<=130 and at.Z>=0 and at.Z<=290
 local nextMode=seasonal and 'Forest' or covered and 'Mine' or 'Village'
 if nextMode~=mode then
  mode=nextMode;player:SetAttribute('LocalHalloweenForest',seasonal);grade.Enabled=seasonal;if seasonal then air.Parent=nil else air.Parent=Lighting end
  if lightTween then lightTween:Cancel() end;if airTween then airTween:Cancel() end
  local values=table.clone(original);if seasonal then values=moon elseif covered then for k,v in dark do values[k]=v end end
  lightTween=game:GetService('TweenService'):Create(Lighting,TweenInfo.new(.5),values);lightTween:Play()
  airTween=game:GetService('TweenService'):Create(air,TweenInfo.new(.5),seasonal and {Density=.28,Offset=.15,Color=Color3.fromRGB(149,165,184),Decay=Color3.fromRGB(59,70,92),Haze=1.5} or airOriginal);airTween:Play()
 end
 if seasonal and root then
  local target=forestSight(root)
  Lighting.FogEnd+=(target-Lighting.FogEnd)*.35;Lighting.FogStart=12
  player:SetAttribute('LocalForestSightRange',Lighting.FogEnd)
 else player:SetAttribute('LocalForestSightRange',nil) end
 if covered~=inside then inside=covered;player:SetAttribute("LocalCoveredMine",inside)

 end
end)
local torches=workspace:WaitForChild("SharedTorches")
local Model=require(game.ReplicatedStorage.Mining.TorchModel)
local timer=0
local function flicker(torch,remaining,now,threshold,seed)
 local light=torch:FindFirstChild("Torch light",true);local fire=torch:FindFirstChild("Torch flame",true)
 if light and fire then
  local brightness=Model.Brightness(remaining,now,seed,threshold)
  light.Enabled=remaining>0;light.Brightness=brightness;fire.Enabled=brightness>.4
 end
end
Run.Heartbeat:Connect(function(dt)
 timer+=dt;if timer<.15 then return end;timer=0
 local now=workspace:GetServerTimeNow()
 for _,torch in torches:GetChildren() do
  local remaining=(torch:GetAttribute("ExpiresAt") or now)-now
  flicker(torch,remaining,now,torch:GetAttribute("FlickerSeconds") or 150,torch:GetPivot().Position.X)
 end
 for _,other in game.Players:GetPlayers() do
  local character=other.Character;local tool=character and character:FindFirstChildOfClass("Tool")
  if tool and tool:GetAttribute("TorchTool") then flicker(tool,(tool:GetAttribute("BurnUntil") or now)-now,now,30,other.UserId) end
 end
end)
