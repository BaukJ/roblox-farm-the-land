-- Small, quiet idle motion makes the staffed counters feel inhabited.
local RunService=game:GetService("RunService")
local folder=workspace:WaitForChild("MiningValley"):WaitForChild("ShopWorkers")
local arms={}
for i,worker in ipairs(folder:GetChildren()) do
 local arm=worker:FindFirstChild("Right Arm")
 if arm then table.insert(arms,{Part=arm,Rest=arm.CFrame,Phase=i*1.3}) end
end
local time=0; local elapsed=0
RunService.RenderStepped:Connect(function(dt)
 time+=dt; elapsed+=dt; if elapsed<1/20 then return end; elapsed=0
 for _,arm in ipairs(arms) do arm.Part.CFrame=arm.Rest*CFrame.new(0,1,0)*CFrame.Angles(math.sin(time*1.2+arm.Phase)*.09,0,.06)*CFrame.new(0,-1,0) end
end)
