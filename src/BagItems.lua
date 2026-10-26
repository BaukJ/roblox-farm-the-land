local Config=require(game.ReplicatedStorage.Mining.Config)
local Http=game:GetService("HttpService")
local Items={}
function Items.LoseCarried(player)
 for _,ore in player.Inventory:GetChildren() do ore.Value=0 end
 player.Pickaxes:ClearAllChildren();player.Miners:ClearAllChildren()
 player:SetAttribute("TeleportCrystals",0);player:SetAttribute("TeleportOrbOneCharge",0);player:SetAttribute("TeleportOrbTwoCharges",0);player:SetAttribute("EnergyDrinks",0);player:SetAttribute("Bread",0)
 player:SetAttribute("EquippedPickaxeItem",nil);player:SetAttribute("EquippedPickaxe",nil)
end
function Items.Pickaxe(player,kind,durability,id)
 local definition=Config.Pickaxes[kind]; if not definition then return end
 local item=Instance.new("Folder"); item.Name=id or Http:GenerateGUID(false)
 item:SetAttribute("Kind",kind)
 item:SetAttribute("Durability",math.clamp(durability or definition.Durability,0,definition.Durability))
 item.Parent=player.Pickaxes; return item
end
function Items.Miner(player,build,id,durability)
 local item=Instance.new("Folder"); item.Name=id or Http:GenerateGUID(false)
 item:SetAttribute("Build",build)
 local definition=require(game.ReplicatedStorage.Mining.Rules).Build(build)
 local max=Config.Heads[definition.Head].Durability
 if typeof(durability)~="number" or durability~=durability then durability=max end
 item:SetAttribute("HeadDurability",math.clamp(math.floor(durability),0,max))
 item.Parent=player.Miners; return item
end
function Items.Best(player,kind)
 local best
 for _,item in ipairs(player.Pickaxes:GetChildren()) do
  if item:GetAttribute("Kind")==kind and (item:GetAttribute("Durability") or 0)>0 and (not best or item:GetAttribute("Durability")>best:GetAttribute("Durability")) then best=item end
 end
 return best
end
function Items.Equipped(player)
 local item=player.Pickaxes:FindFirstChild(player:GetAttribute("EquippedPickaxeItem") or "")
 local tool=player.Character and player.Character:FindFirstChildOfClass("Tool")
 return item and tool and tool:GetAttribute("ItemId")==item.Name and item or nil
end
function Items.CanHit(player,cost)
 local item=Items.Equipped(player)
 -- A final swing may exhaust the remaining durability; never strand a one-point tool.
 return item and cost>0 and (item:GetAttribute("Durability") or 0)>0 or false
end
function Items.Wear(player,cost)
 local item=Items.Equipped(player); if not item then return end
 item:SetAttribute("Durability",math.max(0,item:GetAttribute("Durability")-cost))
 if item:GetAttribute("Durability")==0 then
  local tool=player.Character:FindFirstChildOfClass("Tool"); if tool then tool:Destroy() end
  item:Destroy(); player:SetAttribute("EquippedPickaxeItem",nil); player:SetAttribute("EquippedPickaxe",nil)
  player:SetAttribute("BreakTipTriggered",true)
  return true
 end
end
return Items
