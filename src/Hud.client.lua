local player=game.Players.LocalPlayer
local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local compact=require(game.ReplicatedStorage.Mining.NumberFormat).Compact
local UI=require(game.ReplicatedStorage.Mining.UI)
local bag=player:WaitForChild("Inventory")
local miners=player:WaitForChild("Miners")
local cash=player:WaitForChild("leaderstats"):WaitForChild("Cash")
local gui=Instance.new("ScreenGui"); gui.Name="MiningHUD"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local label=Instance.new("TextLabel"); label.Size=UDim2.new(.58,0,0,88); label.Position=UDim2.new(0,12,1,-180)
label.BackgroundColor3=Color3.fromRGB(23,30,39); label.BackgroundTransparency=.12; label.TextColor3=Color3.new(1,1,1)
label.Font=Enum.Font.Gotham; label.TextSize=14; label.TextWrapped=true; label.Parent=gui
local message="E: mine • F: manage miners • B: bag"
local revision=0
local function refresh()
 label.Visible=not player:GetAttribute("LocalShopActive")
 if UI.Compact(gui) then
  label.Text="$"..compact(cash.Value).."   •   Bag "..Rules.BagUsed(player).."/"..Progression.Capacity(player)
  return
 end
 label.Text="MINING VALLEY   $"..compact(cash.Value).."   Bag "..Rules.BagUsed(player).."/"..Progression.Capacity(player).."\n"..message.."\n"..(player:GetAttribute("SaveStatus") or "Loading progress…")
end
UI.Responsive(gui,function(small)
 label.AnchorPoint=small and Vector2.new(.5,0) or Vector2.new()
 label.Size=small and UDim2.fromOffset(210,24) or UDim2.new(.58,0,0,88)
 label.Position=small and UDim2.new(.5,0,0,30) or UDim2.new(0,12,1,-180)
 label.TextSize=small and 12 or 14;refresh()
end)
local function watch(folder)
 for _,v in ipairs(folder:GetChildren()) do if v:IsA("IntValue") then v.Changed:Connect(refresh) end end
 folder.ChildAdded:Connect(function(v) if v:IsA("IntValue") then v.Changed:Connect(refresh) end; refresh() end)
 folder.ChildRemoved:Connect(refresh)
end
watch(bag); watch(miners); watch(player:WaitForChild("Pickaxes"))
cash.Changed:Connect(refresh); player.AttributeChanged:Connect(refresh)
game.ReplicatedStorage.Mining.Feedback.OnClientEvent:Connect(function(text)
 revision+=1; local own=revision; message=text; refresh()
 task.delay(text:match("^%+%d+ ") and .65 or 3,function() if revision==own then message="E: mine • F: miners • B: bag"; refresh() end end)
end)
refresh()
