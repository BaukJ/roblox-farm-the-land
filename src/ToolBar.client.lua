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
 for _,v in backpack:GetChildren() do if v:GetAttribute("BagShortcut") then return end end
 local bag=Instance.new("Tool");bag.Name="Bag";bag.ToolTip="Open your bag";bag.RequiresHandle=false;bag.CanBeDropped=false
 bag:SetAttribute("BagShortcut",true)
 bag.Equipped:Connect(function()
  -- A slot tap opens the menu immediately, without needing another use/tap.
  task.defer(function()
   if bag.Parent==player.Character then bag.Parent=backpack end
   toggle:Fire()
  end)
 end)
 local Rules=require(game.ReplicatedStorage.Mining.Rules)
 local Progression=require(game.ReplicatedStorage.Mining.Progression)
 local connection
 local function update()
  if not bag.Parent then return end
  bag.Name="Bag "..Rules.BagUsed(player).."/"..Progression.Capacity(player)
 end
 bag.Parent=backpack
 connection=game:GetService("RunService").Heartbeat:Connect(update)
 bag.Destroying:Connect(function() connection:Disconnect() end)
 update()
end
player.ChildAdded:Connect(function(child) if child:IsA("Backpack") then attach(child) end end)
attach(player:WaitForChild("Backpack"))
