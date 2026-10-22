local player=game.Players.LocalPlayer
local picks=player:WaitForChild("Pickaxes")
local remotes=game.ReplicatedStorage.Mining
local Config=require(remotes.Config)
local StarterGui=game:GetService("StarterGui")
local Input=game:GetService("UserInputService")
local UI=require(remotes.UI)
local gui=Instance.new("ScreenGui"); gui.Name="ToolBar"; gui.ResetOnSpawn=false; gui.DisplayOrder=21; gui.Parent=player:WaitForChild("PlayerGui")
local bar=Instance.new("ScrollingFrame"); bar.Name="Tools"; bar.Size=UDim2.new(.72,0,0,73); bar.Position=UDim2.new(.11,0,1,-79); bar.BackgroundTransparency=1
bar.ScrollBarThickness=4; bar.ScrollingDirection=Enum.ScrollingDirection.X; bar.AutomaticCanvasSize=Enum.AutomaticSize.X; bar.CanvasSize=UDim2.new(); bar.Parent=gui
local layout=Instance.new("UIListLayout"); layout.FillDirection=Enum.FillDirection.Horizontal; layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Padding=UDim.new(0,5); layout.Parent=bar
local groups={}; local order={}
local function update()
 pcall(StarterGui.SetCoreGuiEnabled,StarterGui,Enum.CoreGuiType.Backpack,false)
 groups={}; order={}
 for _,item in ipairs(picks:GetChildren()) do
  local kind=item:GetAttribute("Kind"); local definition=Config.Pickaxes[kind]
  if definition then
   local group=groups[kind] or {Count=0}; groups[kind]=group; group.Count+=1
   if not group.Item or item:GetAttribute("Durability")>group.Item:GetAttribute("Durability") then group.Item=item end
   if item.Name==player:GetAttribute("EquippedPickaxeItem") then group.Equipped=item end
  end
 end
 for _,child in ipairs(bar:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
 for index,kind in ipairs(Config.PickaxeOrder) do
  local group=groups[kind]
  if group then
   table.insert(order,group.Equipped or group.Item)
   local item=group.Equipped or group.Item; local definition=Config.Pickaxes[kind]
   local small=UI.Compact(gui)
   local b=Instance.new("TextButton"); b.Name=kind; b.LayoutOrder=index; b.Size=small and UDim2.fromOffset(76,44) or UDim2.fromOffset(112,65)
   b.BackgroundColor3=group.Equipped and Color3.fromRGB(48,115,109) or Color3.fromRGB(35,46,57)
   b.TextColor3=Color3.fromRGB(245,235,207); b.Font=Enum.Font.GothamBold; b.TextSize=small and 10 or 12; b.TextWrapped=true
   b.Text=(#order<=9 and #order.." • " or "")..definition.Name.."\n"..item:GetAttribute("Durability").."/"..definition.Durability..(group.Count>1 and " • "..group.Count.." tools" or "")
   b.Parent=bar; b.Activated:Connect(function() remotes.ShopRequest:FireServer("EquipPickaxe",item.Name) end)
  end
 end
end
UI.Responsive(gui,function(small)
 bar.AnchorPoint=small and Vector2.new(.5,1) or Vector2.new()
 bar.Size=small and UDim2.new(.4,0,0,50) or UDim2.new(.72,0,0,73)
 bar.Position=small and UDim2.new(.48,0,1,-6) or UDim2.new(.11,0,1,-79)
 update()
end)
local function visibility() gui.Enabled=not player:GetAttribute("LocalShopActive") end
player:GetAttributeChangedSignal("LocalShopActive"):Connect(visibility);visibility()
local function watch(item) item.AttributeChanged:Connect(update); update() end
for _,item in ipairs(picks:GetChildren()) do watch(item) end
picks.ChildAdded:Connect(watch); picks.ChildRemoved:Connect(update); player:GetAttributeChangedSignal("EquippedPickaxeItem"):Connect(update)
local keys={Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four,Enum.KeyCode.Five,Enum.KeyCode.Six,Enum.KeyCode.Seven,Enum.KeyCode.Eight,Enum.KeyCode.Nine}
Input.InputBegan:Connect(function(input,processed)
 if processed or Input:GetFocusedTextBox() then return end
 for i,key in ipairs(keys) do if input.KeyCode==key and order[i] then remotes.ShopRequest:FireServer("EquipPickaxe",order[i].Name); return end end
end)
update()
