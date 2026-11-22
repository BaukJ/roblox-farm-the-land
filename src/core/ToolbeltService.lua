local Rules=require(game.ReplicatedStorage.Mining.ToolbeltRules)
local Belt={}
local function write(player,slots,suppressed)
 local text=Rules.Encode(slots);local hidden=Rules.EncodeSuppressed(suppressed)
 if player:GetAttribute("ToolbeltSlots")~=text then player:SetAttribute("ToolbeltSlots",text) end
 if player:GetAttribute("ToolbeltSuppressed")~=hidden then player:SetAttribute("ToolbeltSuppressed",hidden) end
end
function Belt.Update(player)
 if player:GetAttribute("ProfileReady")~=true then return end
 write(player,Rules.Reconcile(player,Rules.Decode(player:GetAttribute("ToolbeltSlots")),Rules.Suppressed(player,player:GetAttribute("ToolbeltSuppressed"))))
end
function Belt.Edit(player,requested)
 if player:GetAttribute("ProfileReady")~=true then return false end
 local slots,hidden=Rules.Edit(player,Rules.Decode(player:GetAttribute("ToolbeltSlots")),Rules.Suppressed(player,player:GetAttribute("ToolbeltSuppressed")),requested)
 if not slots then return false end
 write(player,slots,hidden);return true
end
function Belt.Bind(player)
 local function update() Belt.Update(player) end
 for _,key in Rules.Supplies do player:GetAttributeChangedSignal(key):Connect(update) end
 player:GetAttributeChangedSignal("ProfileReady"):Connect(update)
 local farmBag=player:FindFirstChild("FarmBag")
 if farmBag then
  local queued=false
  local function stockChanged()
   if queued then return end
   queued=true
   task.defer(function()
    queued=false
    if player.Parent then update() end
   end)
  end
  for _,stock in farmBag:GetChildren() do stock.Changed:Connect(stockChanged) end
 end
 local function itemAdded(item) item:GetAttributeChangedSignal("Durability"):Connect(update);update() end
 player.Pickaxes.ChildAdded:Connect(itemAdded);player.Pickaxes.ChildRemoved:Connect(update)
 for _,item in player.Pickaxes:GetChildren() do itemAdded(item) end
 update()
end
return Belt
