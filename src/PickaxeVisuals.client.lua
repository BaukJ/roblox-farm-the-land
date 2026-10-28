-- Detailed geometry exists only for equipped tools, locally on each observer.
local Players=game:GetService("Players")
local Model=require(game.ReplicatedStorage:WaitForChild("Mining"):WaitForChild("PickaxeModel"))
local watching={}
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
  visuals.Parent=tool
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
