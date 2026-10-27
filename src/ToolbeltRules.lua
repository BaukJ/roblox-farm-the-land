-- Saved shortcuts reference possessions; they never create inventory or tools.
local Belt={Limit=10,Supplies={"Bread","EnergyDrinks","TeleportCrystals"}}
function Belt.IsSupply(key) return key=="Bread" or key=="EnergyDrinks" or key=="TeleportCrystals" end
function Belt.Has(player,key)
 if Belt.IsSupply(key) then return (player:GetAttribute(key) or 0)>0 end
 if typeof(key)~="string" then return false end
 local id=key:match("^Pickaxe:(.+)$")
 local picks=player:FindFirstChild("Pickaxes");local item=id and picks and picks:FindFirstChild(id)
 return item~=nil and (item:GetAttribute("Durability") or 0)>0
end
function Belt.Owned(player)
 local result={};local picks=player:FindFirstChild("Pickaxes")
 if picks then
  local items=picks:GetChildren()
  table.sort(items,function(a,b) return a.Name<b.Name end)
  local equipped=player:GetAttribute("EquippedPickaxeItem")
  if equipped and Belt.Has(player,"Pickaxe:"..equipped) then table.insert(result,"Pickaxe:"..equipped) end
  for _,item in items do if item.Name~=equipped and (item:GetAttribute("Durability") or 0)>0 then table.insert(result,"Pickaxe:"..item.Name) end end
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
  for _,key in string.split(text,",") do if Belt.Has(player,key) then result[key]=true end end
 end
 return result
end
function Belt.EncodeSuppressed(suppressed)
 local result={};for key in suppressed do table.insert(result,key) end;table.sort(result);return table.concat(result,",")
end
function Belt.Reconcile(player,slots,suppressed)
 local used={}
 for i=1,10 do
  local key=slots[i] or ""
  if key~="" and not used[key] and (Belt.IsSupply(key) or Belt.Has(player,key)) then used[key]=true else key="" end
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
   if seen[key] or not Belt.Has(player,key) and not (Belt.IsSupply(key) and table.find(old,key)) then return end
   seen[key]=true
  end
  nextSlots[i]=key
 end
 for _,key in old do if key~="" and not seen[key] and Belt.Has(player,key) then suppressed[key]=true end end
 for key in seen do suppressed[key]=nil end
 return Belt.Reconcile(player,nextSlots,suppressed)
end
return Belt
