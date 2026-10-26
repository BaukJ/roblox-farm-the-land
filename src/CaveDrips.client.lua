-- Cosmetic only. Native streaming supplies/removes tips; no replicated drip parts.
local TweenService=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local random=Random.new()
local active={}
local Audio=require(game.ReplicatedStorage.Mining.Audio)
local function cosmetic(name,size,at)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=CFrame.new(at)
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
 p.Color=Color3.fromRGB(154,206,211);p.Material=Enum.Material.SmoothPlastic;p.Transparency=.2
 p.Parent=workspace;Debris:AddItem(p,2);return p
end
local function drip(marker)
 local start=marker.WorldPosition;local target=marker:GetAttribute("Landing")
 if not target then return end
 local drop=cosmetic("Falling cave drop",Vector3.new(.13,.34,.13),start);drop.Shape=Enum.PartType.Ball
 local duration=math.sqrt(2*(start.Y-target.Y)/workspace.Gravity)
 local fall=TweenService:Create(drop,TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=target})
 fall:Play();fall.Completed:Once(function()
  drop:Destroy();if not marker:IsDescendantOf(workspace) then return end
  local ripple=cosmetic("Cave drip ripple",Vector3.new(.035,.25,.25),target+Vector3.new(0,.055,0))
  local sound=Audio.Play("CaveSplash",ripple);if sound then sound.RollOffMinDistance=2;sound.RollOffMaxDistance=22 end
  ripple.Shape=Enum.PartType.Cylinder;ripple.CFrame*=CFrame.Angles(0,0,math.pi/2)
  -- Use a thin flat circular splash; quick fade keeps the pooled surface subtle.
  TweenService:Create(ripple,TweenInfo.new(.65),{Size=Vector3.new(.035,1.8,1.8),Transparency=1}):Play()
  Debris:AddItem(ripple,2)
 end)
end
local function watch(object)
 if not object:IsA("Attachment") or not object:GetAttribute("CaveDrip") or active[object] then return end
 active[object]=true
 task.spawn(function()
  while object:IsDescendantOf(workspace) do
   task.wait(random:NextNumber(3,5))
   local camera=workspace.CurrentCamera
   if camera and object:IsDescendantOf(workspace) and (camera.CFrame.Position-object.WorldPosition).Magnitude<140 then drip(object) end
  end
  active[object]=nil
 end)
end
workspace.DescendantAdded:Connect(watch)
for _,object in workspace:GetDescendants() do watch(object) end
