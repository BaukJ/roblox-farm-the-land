-- Small, quiet idle motion makes the staffed counters feel inhabited.
local RunService=game:GetService("RunService")
local map=workspace:WaitForChild("MiningValley")
if map:GetAttribute("FarmMarket") then return end
local folder=map:WaitForChild("ShopWorkers")
local arms={}
local function add(arm)
 if arm:IsA("BasePart") and arm.Name=="Right Arm" and not arms[arm] then
  arms[arm]={Part=arm,Rest=arm.CFrame,Phase=arm.Position.X*.13}
 end
end
folder.DescendantAdded:Connect(add)
folder.DescendantRemoving:Connect(function(arm) arms[arm]=nil end)
for _,part in ipairs(folder:GetDescendants()) do add(part) end
local time=0; local elapsed=0
RunService.RenderStepped:Connect(function(dt)
 time+=dt; elapsed+=dt; if elapsed<1/20 then return end; elapsed=0
 for _,arm in pairs(arms) do arm.Part.CFrame=arm.Rest*CFrame.new(0,1,0)*CFrame.Angles(math.sin(time*1.2+arm.Phase)*.09,0,.06)*CFrame.new(0,-1,0) end
end)
