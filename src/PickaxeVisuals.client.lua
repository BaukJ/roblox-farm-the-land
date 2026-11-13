-- Detailed geometry exists only for equipped tools, locally on each observer.
local Players=game:GetService("Players")
local Model=require(game.ReplicatedStorage:WaitForChild("Mining"):WaitForChild("PickaxeModel"))
local watching={}
local function addSnowfall(socket)
 local flakes=Instance.new("ParticleEmitter")
 flakes.Name="Pickaxe snowfall"
 flakes.Texture="rbxasset://textures/particles/sparkles_main.dds"
 flakes.Color=ColorSequence.new(Color3.fromRGB(242,250,255))
 flakes.LightEmission=.45
 flakes.Rate=12
 flakes.Lifetime=NumberRange.new(.85,1.35)
 flakes.Speed=NumberRange.new(.3,.7)
 flakes.SpreadAngle=Vector2.new(180,180)
 flakes.Acceleration=Vector3.new(.45,-3.8,0)
 flakes.Rotation=NumberRange.new(0,360)
 flakes.RotSpeed=NumberRange.new(-45,45)
 flakes.Size=NumberSequence.new(.17)
 flakes.Transparency=NumberSequence.new({
  NumberSequenceKeypoint.new(0,.2),
  NumberSequenceKeypoint.new(.6,.25),
  NumberSequenceKeypoint.new(1,1),
 })
 flakes.Parent=socket
end
local function toolAdded(character,tool)
 if not tool:IsA("Tool") or watching[tool] then return end
 watching[tool]=true
 task.spawn(function()
  local handle=tool:WaitForChild("Handle",5)
  local kind=tool:GetAttribute("PickaxeId")
  if not handle or not kind or tool.Parent~=character then watching[tool]=nil;return end
  local visuals=Model.Create(kind)
  for _,p in visuals:GetChildren() do if p:IsA("BasePart") then
   p.CFrame=handle.CFrame*CFrame.Angles(0,math.pi/2,0)*p.CFrame;p.Anchored=false
   local weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=p;weld.Parent=p
  end end
  if kind=="Snow" then addSnowfall(visuals.HeadSocket) end
  visuals.Parent=tool
  local style=Model.Style(kind)
  if style.Form=="Runeblade" then
   local glow=Instance.new("PointLight")
   glow.Name="Rune glow";glow.Color=style.Trim;glow.Range=8;glow.Brightness=.55;glow.Parent=visuals.HeadSocket
  elseif style.Gems>0 then
   local gem=visuals:FindFirstChild("SideGem")
   if gem then
    local best=style.Index==22
    local glow=Instance.new("PointLight");glow.Name="Gem glow";glow.Color=gem.Color
    glow.Range=best and 12 or 6+(style.Index-16)*.65
    glow.Brightness=best and .65 or .22+(style.Index-16)*.045
    glow.Shadows=true;glow.Parent=gem
   end
  end
  local handleTransparency=handle.Transparency;handle.Transparency=1
  local head=tool:FindFirstChild("PickHead");local headTransparency=head and head.Transparency
  if head then head.Transparency=1 end
  local changed
  local function cleanup()
   if tool.Parent==character then return end
   changed:Disconnect();visuals:Destroy();watching[tool]=nil
   handle.Transparency=handleTransparency;if head then head.Transparency=headTransparency end
  end
  changed=tool.AncestryChanged:Connect(cleanup);cleanup()
 end)
end
local function characterAdded(character)
 for _,tool in character:GetChildren() do toolAdded(character,tool) end
 character.ChildAdded:Connect(function(tool) toolAdded(character,tool) end)
end
local function bind(player)
 player.CharacterAdded:Connect(characterAdded)
 if player.Character then characterAdded(player.Character) end
end
Players.PlayerAdded:Connect(bind)
for _,player in Players:GetPlayers() do bind(player) end
