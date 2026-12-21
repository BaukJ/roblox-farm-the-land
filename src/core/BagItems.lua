local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Http=game:GetService("HttpService")
local Items={}
function Items.LoseCarried(player)
 player:SetAttribute("SpiderLegs",0)
 for _,ore in player.Inventory:GetChildren() do ore.Value=0 end
 player.Pickaxes:ClearAllChildren();player.Miners:ClearAllChildren()
 player:SetAttribute("TorchBurnUntil",nil);player:SetAttribute("TorchWear","");player:SetAttribute("Torches",0);player:SetAttribute("TeleportCrystals",0);player:SetAttribute("TeleportOrbOneCharge",0);player:SetAttribute("TeleportOrbTwoCharges",0);player:SetAttribute("EnergyDrinks",0);Rules.DrinkWrite(player,{0,0,0});player:SetAttribute("Bread",0);player:SetAttribute("Cake",0);player:SetAttribute("CakeOneUse",0);player:SetAttribute("CakeTwoUses",0)
 player:SetAttribute("Snowballs",0)
 if Config.Features.EnergyFudge then player:SetAttribute("EnergyFudge",0) end
 player:SetAttribute("HotChocolates",0);player:SetAttribute("CocoaOneSip",0)
 player:SetAttribute("EquippedPickaxeItem",nil);player:SetAttribute("EquippedPickaxe",nil);player:SetAttribute("SpannerUses",0)
end
-- Retain stable IDs where possible, including the equipped tool. Merge wear without repairing it.
function Items.NormalizePickaxes(player,kind,totalOverride)
 if not kind then for id in pairs(Config.Pickaxes) do Items.NormalizePickaxes(player,id) end;return end
 local d=Config.Pickaxes[kind];if not d then return end
 local rules=require(game.ReplicatedStorage.Mining.Rules)
 local stack=rules.PickaxeStack(player,kind);local total=totalOverride or stack.Total
 local items={};local selected=player:GetAttribute("EquippedPickaxeItem")
 for _,item in player.Pickaxes:GetChildren() do if item:GetAttribute("Kind")==kind then table.insert(items,item) end end
 table.sort(items,function(a,b)
  if a==b then return false end
  if a.Name==selected or b.Name==selected then return a.Name==selected end
  local x,y=a:GetAttribute("Durability") or 0,b:GetAttribute("Durability") or 0
  return x<y or x==y and a.Name<b.Name
 end)
 -- Migrate old per-item shortcuts before redundant IDs disappear.
 for _,attr in {"ToolbeltSlots","ToolbeltSuppressed"} do
  local text=player:GetAttribute(attr)
  if typeof(text)=="string" then
   local keys=string.split(text,",");for i,key in keys do keys[i]=rules.PickaxeKey(player,key) end
   local nextText=table.concat(keys,",");if nextText~=text then player:SetAttribute(attr,nextText) end
  end
 end
 local count=math.ceil(total/d.Durability)
 for i,item in items do
  if i<=count then item:SetAttribute("Durability",i==1 and total-(count-1)*d.Durability or d.Durability)
  else item:Destroy() end
 end
 if count==0 and player:GetAttribute("EquippedPickaxe")==kind then player:SetAttribute("EquippedPickaxeItem",nil);player:SetAttribute("EquippedPickaxe",nil) end
 return items[1] and items[1].Parent and items[1] or nil
end
function Items.Pickaxe(player,kind,durability,id,deferMerge)
 local definition=Config.Pickaxes[kind]; if not definition then return end
 local item=Instance.new("Folder"); item.Name=id or Http:GenerateGUID(false)
 item:SetAttribute("Kind",kind)
 item:SetAttribute("Durability",math.clamp(durability or definition.Durability,0,definition.Durability))
 item.Parent=player.Pickaxes; if deferMerge then return item end;return Items.NormalizePickaxes(player,kind)
end
function Items.Miner(player,build,id,durability,payments)
 local item=Instance.new("Folder"); item.Name=id or Http:GenerateGUID(false)
 item:SetAttribute("Build",build)
 local definition=require(game.ReplicatedStorage.Mining.Rules).Build(build)
 local max=Config.Heads[definition.Head].Durability
 if typeof(durability)~="number" or durability~=durability then durability=max end
 item:SetAttribute("HeadDurability",math.clamp(math.floor(durability),0,max))
 local rules=require(game.ReplicatedStorage.Mining.Rules)
 for kind,paid in (payments or rules.PartPayments(definition)) do if rules.Integer(paid,1e12) then item:SetAttribute("Paid"..kind,paid) end end
 item.Parent=player.Miners; return item
end
function Items.Best(player,kind)
 local best
 for _,item in ipairs(player.Pickaxes:GetChildren()) do
  if item:GetAttribute("Kind")==kind and (item:GetAttribute("Durability") or 0)>0 and (not best or item:GetAttribute("Durability")<best:GetAttribute("Durability")) then best=item end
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
 local kind=item:GetAttribute("Kind")
 local stack=require(game.ReplicatedStorage.Mining.Rules).PickaxeStack(player,kind)
 local total=math.max(0,stack.Total-cost)
 Items.NormalizePickaxes(player,kind,total)
 if math.ceil(total/stack.Max)<stack.Count then
  player:SetAttribute("BreakTipTriggered",true)
  return true
 end
end
return Items
