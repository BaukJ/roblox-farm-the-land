local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Items=require(script.Parent.BagItems)
local Codec={}
local function count(n,max) return Rules.Integer(n,max or 1e9) and n or 0 end
function Codec.Capture(player)
 local data={Version=2,Pickaxes={},EquippedItem=player:GetAttribute("EquippedPickaxeItem"),Cash=player.leaderstats.Cash.Value,Equipped=player:GetAttribute("EquippedPickaxe"),Owned={},Upgrades={},Inventory={},Warehouse={},Miners={},Placements={}}
 for id in pairs(Config.Pickaxes) do if player.OwnedPickaxes:GetAttribute(id) then data.Owned[id]=true end end
 for id in pairs(Config.Upgrades) do data.Upgrades[id]=player:GetAttribute(id) or 0 end
 for id in pairs(Config.Ores) do data.Inventory[id]=player.Inventory[id].Value; data.Warehouse[id]=player.Warehouse[id].Value end
 for _,v in ipairs(player.Pickaxes:GetChildren()) do data.Pickaxes[v.Name]={Kind=v:GetAttribute("Kind"),Durability=v:GetAttribute("Durability")} end
 for _,v in ipairs(player.Miners:GetChildren()) do data.Miners[v.Name]={Build=v:GetAttribute("Build"),HeadDurability=v:GetAttribute("HeadDurability")} end
 for _,record in ipairs(player.Placements:GetChildren()) do
  data.Placements[record.Name]={HeadDurability=record:GetAttribute("HeadDurability"),ItemId=record:GetAttribute("ItemId"),Build=record:GetAttribute("Build"),Stored=record:GetAttribute("Stored") or 0,Progress=record:GetAttribute("Progress") or 0}
 end
 data.Shortcuts=player:FindFirstChild("Shortcuts") and player.Shortcuts:GetAttributes() or {}
 return data
end
function Codec.Apply(player,data)
 if data==nil then return true end
 if typeof(data)~="table" or (data.Version~=1 and data.Version~=2) then return false end
 player:SetAttribute("StarterGranted",true)
 local shortcuts=player:FindFirstChild("Shortcuts")
 if shortcuts and typeof(data.Shortcuts)=="table" then
  for _,id in ipairs(Config.PassageIds) do
   shortcuts:SetAttribute(id,data.Shortcuts[id]==true)
   shortcuts:SetAttribute(id.."Hits",data.Shortcuts[id]==true and 10 or math.min(9,count(data.Shortcuts[id.."Hits"])))
  end
 end
 player.leaderstats.Cash.Value=count(data.Cash,1e12)
 local owned=typeof(data.Owned)=="table" and data.Owned or {}
 for id in pairs(Config.Pickaxes) do player.OwnedPickaxes:SetAttribute(id,id=="Wooden" or owned[id]==true) end
 player:SetAttribute("EquippedPickaxe",Config.Pickaxes[data.Equipped] and player.OwnedPickaxes:GetAttribute(data.Equipped) and data.Equipped or "Wooden")
 local upgrades=typeof(data.Upgrades)=="table" and data.Upgrades or {}
 for id,definition in pairs(Config.Upgrades) do player:SetAttribute(id,math.min(count(upgrades[id]),definition.MaxLevel)) end
 if data.Version==1 then
  for _,kind in ipairs(Config.PickaxeOrder) do
   if kind=="Wooden" or owned[kind]==true then
    local item=Items.Pickaxe(player,kind)
    if kind==data.Equipped then player:SetAttribute("EquippedPickaxeItem",item.Name) end
   end
  end
 else
  local picks=typeof(data.Pickaxes)=="table" and data.Pickaxes or {}
  for id,record in pairs(picks) do
   if typeof(id)=="string" and #id<=64 and typeof(record)=="table" and Config.Pickaxes[record.Kind] and count(record.Durability)>0 then
    local item=Items.Pickaxe(player,record.Kind,count(record.Durability),id)
    if id==data.EquippedItem then player:SetAttribute("EquippedPickaxeItem",item.Name); player:SetAttribute("EquippedPickaxe",record.Kind) end
   end
  end
 end
 local bag=typeof(data.Inventory)=="table" and data.Inventory or {}
 local warehouse=typeof(data.Warehouse)=="table" and data.Warehouse or {}
 for id in pairs(Config.Ores) do player.Inventory[id].Value=count(bag[id]); player.Warehouse[id].Value=count(warehouse[id]) end
 local miners=typeof(data.Miners)=="table" and data.Miners or {}
 for key,record in pairs(miners) do
  if data.Version==1 then
   if Rules.Build(key) then for _=1,count(record,10000) do Items.Miner(player,key) end end
  elseif typeof(key)=="string" and #key<=64 and typeof(record)=="table" and Rules.Build(record.Build) then Items.Miner(player,record.Build,key,record.HeadDurability) end
 end
 local placements=typeof(data.Placements)=="table" and data.Placements or {}
 for spot,record in pairs(placements) do
  if typeof(spot)=="string" and typeof(record)=="table" then
   local ore,index=spot:match("^([%w]+)_(%d+)$")
   local build=Rules.Build(record.Build)
   local workshop=Config.WorkshopSpots[spot]
   if build and (workshop or Config.Ores[ore] and (index=="1" or index=="2") and Rules.Yield(Config.Heads[build.Head].Strength,ore)>0) then
    local value=Instance.new("Folder"); value.Name=spot
    value:SetAttribute("Build",record.Build)
    value:SetAttribute("HeadDurability",math.min(typeof(record.HeadDurability)=="number" and count(record.HeadDurability) or Config.Heads[build.Head].Durability,Config.Heads[build.Head].Durability))
    value:SetAttribute("ItemId",typeof(record.ItemId)=="string" and record.ItemId or game:GetService("HttpService"):GenerateGUID(false))
    value:SetAttribute("Stored",math.min(count(record.Stored),Config.Baskets[build.Basket].Capacity))
    local progress=record.Progress
    value:SetAttribute("Progress",typeof(progress)=="number" and progress==progress and math.clamp(progress,0,Config.Engines[build.Engine].Interval) or 0)
    value.Parent=player.Placements
   end
  end
 end
 return true
end
return Codec
