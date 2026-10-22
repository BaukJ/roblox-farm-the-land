-- Per-player collision/appearance lets each player's unlocked passages persist independently.
local player=game.Players.LocalPlayer
local opened=player:WaitForChild("Shortcuts")
local map=workspace:WaitForChild("MiningValley")
local folder=Instance.new("Folder"); folder.Name="MyShortcutRocks"; folder.Parent=workspace
for _,barrier in ipairs(map:WaitForChild("Shortcuts"):GetChildren()) do
 local block=barrier:Clone(); block:ClearAllChildren(); block.Name=barrier.Name; block.Transparency=0; block.CanCollide=true; block.CanQuery=false; block.Parent=folder
 local cracks={}
 for i=1,7 do
  local crack=Instance.new("Part"); crack.Name="Cracked seam"; crack.Size=Vector3.new(.22,3.5,.12); crack.Anchored=true; crack.CanCollide=false; crack.CanQuery=false
  crack.Material=Enum.Material.Slate; crack.Color=Color3.fromRGB(45,55,53)
  crack.CFrame=barrier.CFrame*CFrame.new((i%3-1)*2.2,-7+(i-1)*2.1,12.08)*CFrame.Angles(0,0,i%2==0 and .5 or -.4); crack.Parent=folder; table.insert(cracks,crack)
 end
 local prompt=barrier:FindFirstChild("OpenPass",true)
 local sign=barrier:FindFirstChild("PassSign")
 local function update()
  local clear=opened:GetAttribute(barrier.Name)==true
  block.CanCollide=not clear; block.Transparency=clear and 1 or 0
  for _,crack in ipairs(cracks) do crack.Transparency=clear and 1 or 0 end
  prompt.Enabled=not clear
  if sign then for _,label in ipairs(sign:GetDescendants()) do if label:IsA("TextLabel") then label.Text=clear and "OPEN PASS\nShortcut to the next valley bend" or ("CRACKED PASS "..barrier.Name:sub(5).."\n"..barrier:GetAttribute("PickaxeName").." pickaxe • Hold R") end end end
 end
 opened:GetAttributeChangedSignal(barrier.Name):Connect(update); update()
end
