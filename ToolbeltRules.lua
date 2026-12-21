-- Saved shortcuts reference possessions; they never create inventory or tools.
local Rules=require(script.Parent.Rules)
local Config=require(script.Parent.Config)
local Farm=Config.Features.Crops and require(script.Parent.FarmCatalog)
local Belt={Limit=10,Supplies={"Torches","Bread","EnergyDrinks","TeleportCrystals","SpannerUses","Snowballs","HotChocolates"}}
if Farm then
 Belt.Supplies={"TeleportCrystals","SuperBoosts"}
 for _,key in Config.FarmWateringBagOrder do table.insert(Belt.Supplies,key) end
 for _,key in Config.FarmClearingToolOrder do table.insert(Belt.Supplies,key) end
 -- Energy supplies, where the game has them.
 if Config.Features.Energy and Config.Features.Consumables then
  for _,key in {"Bread","EnergyDrinks","HotChocolates"} do table.insert(Belt.Supplies,key) end
  if Config.Features.Cake then table.insert(Belt.Supplies,"Cake") end
 end
end
if Config.Features.EnergyFudge then table.insert(Belt.Supplies,"EnergyFudge") end
function Belt.IsSupply(key) return table.find(Belt.Supplies,key)~=nil end
function Belt.IsOre(key)
 return typeof(key)=="string" and key:match("^Ore:(.+)$")~=nil and Config.Ores[key:sub(5)]~=nil
end
function Belt.IsFarmItem(key)
 return Farm and Farm.Item(key)~=nil
end
function Belt.Has(player,key)
 if Belt.IsFarmItem(key) then
  local inventory=player:FindFirstChild("FarmBag")
  local stock=inventory and inventory:FindFirstChild(key)
  return stock~=nil and stock.Value>0
 end
 if Belt.IsOre(key) then local bag=player:FindFirstChild("Inventory");local ore=bag and bag:FindFirstChild(key:sub(5));return ore~=nil and ore.Value>0 end
 if Belt.IsSupply(key) then return (player:GetAttribute(key) or 0)>0 end
 if typeof(key)~="string" then return false end
 local kind=Rules.PickaxeKey(player,key):match("^PickaxeStack:(.+)$")
 local stack=kind and Rules.PickaxeStack(player,kind)
 return stack~=nil and stack.Count>0
end
function Belt.Owned(player)
 local result={}
 if Farm then
  for _,kind in {"Seed","Produce"} do
   for _,category in Farm.Categories do
    for _,crop in Farm.Order[category] do
     local key=kind..":"..crop.Id
     if Farm.Plantable(key) and Belt.Has(player,key) then table.insert(result,key) end
    end
   end
  end
  for _,key in Belt.Supplies do if Belt.Has(player,key) then table.insert(result,key) end end
  return result
 end
 local picks=player:FindFirstChild("Pickaxes")
 if picks then
  local items=picks:GetChildren()
  table.sort(items,function(a,b) return a.Name<b.Name end)
  local used={};local equipped=player:GetAttribute("EquippedPickaxeItem")
  local function add(item)
   local key="PickaxeStack:"..tostring(item:GetAttribute("Kind"))
   if not used[key] and Belt.Has(player,key) then table.insert(result,key);used[key]=true end
  end
  local selected=equipped and picks:FindFirstChild(equipped);if selected then add(selected) end
  for _,item in items do add(item) end
 end
 for _,key in Belt.Supplies do if Belt.Has(player,key) then table.insert(result,key) end end
 return result
end
function Belt.Decode(text)
 local result=table.create(10,"")
 if typeof(text)=="string" and #text<=2048 then
  local entries=string.split(text,",")
  for i=1,10 do result[i]=entries[i] or "" end
 end
 return result
end
function Belt.Encode(slots) return table.concat(slots,",",1,10) end
function Belt.Suppressed(player,text)
 local result={}
 if typeof(text)=="string" and #text<=32768 then
  for _,key in string.split(text,",") do key=Rules.PickaxeKey(player,key);if Belt.Has(player,key) then result[key]=true end end
 end
 return result
end
function Belt.EncodeSuppressed(suppressed)
 local result={};for key in suppressed do table.insert(result,key) end;table.sort(result);return table.concat(result,",")
end
function Belt.Reconcile(player,slots,suppressed)
 if Farm then suppressed={} end
 local used={}
 for i=1,10 do
  local key=Rules.PickaxeKey(player,slots[i] or "")
  if key~="" and not used[key] and (Belt.Has(player,key) or not Farm and (Belt.IsSupply(key) or Belt.IsOre(key))) then used[key]=true else key="" end
  slots[i]=key
 end
 for key in suppressed do if not Belt.Has(player,key) or used[key] then suppressed[key]=nil end end
 for _,key in Belt.Owned(player) do
  if not used[key] and not suppressed[key] then
   for i=1,10 do if slots[i]=="" then slots[i]=key;used[key]=true;break end end
  end
 end
 return slots,suppressed
end
function Belt.Edit(player,old,suppressed,requested)
 if typeof(requested)~="table" then return end
 for index,value in requested do if typeof(index)~="number" or index%1~=0 or index<1 or index>10 or typeof(value)~="string" or #value>80 then return end end
 local seen={};local nextSlots={}
 for i=1,10 do
  local key=requested[i]
  if typeof(key)~="string" then return end
  if key~="" then
   if seen[key] or not Belt.Has(player,key) and (Farm or not ((Belt.IsSupply(key) or Belt.IsOre(key)) and table.find(old,key))) then return end
   seen[key]=true
  end
  nextSlots[i]=key
 end
 for _,key in old do if key~="" and not seen[key] and Belt.Has(player,key) then suppressed[key]=true end end
 for key in seen do suppressed[key]=nil end
 return Belt.Reconcile(player,nextSlots,suppressed)
end
return Belt
