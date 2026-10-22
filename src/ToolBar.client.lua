-- Roblox CoreGui owns the toolbelt. This handle-free tool is the Bag shortcut.
local player=game.Players.LocalPlayer
local StarterGui=game:GetService("StarterGui")
local gui=player:WaitForChild("PlayerGui"):WaitForChild("GameInterface")
local toggle=gui:WaitForChild("ToggleBag")
local function enable()
 local ok=pcall(StarterGui.SetCoreGuiEnabled,StarterGui,Enum.CoreGuiType.Backpack,true)
 if not ok then task.delay(.5,enable) end
end
enable()
local function attach(backpack)
 if backpack:FindFirstChild("Bag") then return end
 local bag=Instance.new("Tool");bag.Name="Bag";bag.ToolTip="Open your bag";bag.RequiresHandle=false;bag.CanBeDropped=false
 bag:SetAttribute("BagShortcut",true)
 bag.Equipped:Connect(function()
  -- A slot tap opens the menu immediately, without needing another use/tap.
  task.defer(function()
   if bag.Parent==player.Character then bag.Parent=backpack end
   toggle:Fire()
  end)
 end)
 bag.Parent=backpack
end
player.ChildAdded:Connect(function(child) if child:IsA("Backpack") then attach(child) end end)
attach(player:WaitForChild("Backpack"))
