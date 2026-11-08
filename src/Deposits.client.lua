local shared=game.ReplicatedStorage.Mining
local DepositRules=require(shared.DepositRules)
local DepositVisuals=require(shared.DepositVisuals)
local Tween=game:GetService("TweenService")
local map=workspace:WaitForChild("MiningValley")
local tracked={}
local queued=false
local function untrack(wall,record)
 for _,connection in record.Connections do connection:Disconnect() end
 for part,entry in record.Veins do
  if entry.Tween then entry.Tween:Cancel() end
  if part.Parent then part.Size=entry.Size;part.Transparency=entry.Transparency end
 end
 tracked[wall]=nil
end
local function apply(wall,record,animate)
 for part,entry in record.Veins do
  if not part:IsDescendantOf(map) then if entry.Tween then entry.Tween:Cancel() end;record.Veins[part]=nil end
 end
 local veins=DepositVisuals.Veins(wall)
 for index,part in veins do
  local entry=record.Veins[part]
  if not entry then entry={Size=part.Size,Transparency=part.Transparency};record.Veins[part]=entry end
  local amount=wall:GetAttribute("OreBlock"..index)
  local fraction=type(amount)=="number" and math.clamp(amount/DepositRules.PerBlock,0,1) or 1
  if entry.Fraction~=fraction then
   entry.Fraction=fraction
   if entry.Tween then entry.Tween:Cancel() end
   -- Volume follows remaining ore; the final fragment shrinks to a tiny speck.
   local scale=math.max(.01,fraction^(1/3))
   local goal={Size=entry.Size*scale,Transparency=fraction==0 and 1 or entry.Transparency}
   if animate then entry.Tween=Tween:Create(part,TweenInfo.new(.24,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),goal);entry.Tween:Play()
   else part.Size=goal.Size;part.Transparency=goal.Transparency end
  end
 end
end
local function scan()
 queued=false
 for wall,record in tracked do if wall.Parent~=map then untrack(wall,record) end end
 for _,wall in map:GetChildren() do
  if wall:IsA("BasePart") and wall:GetAttribute("OreType") then
   local record=tracked[wall]
   if not record then
    record={Veins={},Connections={}};tracked[wall]=record
    for i=1,DepositRules.Blocks do table.insert(record.Connections,wall:GetAttributeChangedSignal("OreBlock"..i):Connect(function() apply(wall,record,true) end)) end
   end
   apply(wall,record,false)
  end
 end
end
local function queue()
 if queued then return end;queued=true
 -- Coalesce streamed siblings; existing authored veins retain their base sizes.
 task.delay(.1,scan)
end
local function changed(part)
 if part.Parent==map or part:IsA("BasePart") and part.Name:sub(-5)==" vein" then queue() end
end
map.DescendantAdded:Connect(changed);map.DescendantRemoving:Connect(changed)
scan()
script.Destroying:Connect(function() for wall,record in tracked do untrack(wall,record) end end)
