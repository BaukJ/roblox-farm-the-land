local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Codec={}
local function count(n,max) return Rules.Integer(n,max or 1e9) and n or 0 end
function Codec.Capture(player)
 local data={Version=1,Cash=player.leaderstats.Cash.Value,Equipped=player:GetAttribute("EquippedPickaxe"),Owned={},Upgrades={},Inventory={},Warehouse={},Miners={},Placements={}}
 for id in pairs(Config.Pickaxes) do if player.OwnedPickaxes:GetAttribute(id) then data.Owned[id]=true end end
 for id in pairs(Config.Upgrades) do data.Upgrades[id]=player:GetAttribute(id) or 0 end
 for id in pairs(Config.Ores) do data.Inventory[id]=player.Inventory[id].Value; data.Warehouse[id]=player.Warehouse[id].Value end
 for _,v in ipairs(player.Miners:GetChildren()) do data.Miners[v.Name]=v.Value end
 for _,record in ipairs(player.Placements:GetChildren()) do
  data.Placements[record.Name]={Build=record:GetAttribute("Build"),Stored=record:GetAttribute("Stored") or 0,Progress=record:GetAttribute("Progress") or 0}
 end
 data.Shortcuts=player:FindFirstChild("Shortcuts") and player.Shortcuts:GetAttributes() or {}
 return data
end
function Codec.Apply(player,data)
 if data==nil then return true end
 if typeof(data)~="table" or data.Version~=1 then return false end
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
 local bag=typeof(data.Inventory)=="table" and data.Inventory or {}
 local warehouse=typeof(data.Warehouse)=="table" and data.Warehouse or {}
 for id in pairs(Config.Ores) do player.Inventory[id].Value=count(bag[id]); player.Warehouse[id].Value=count(warehouse[id]) end
 local miners=typeof(data.Miners)=="table" and data.Miners or {}
 for key,n in pairs(miners) do
  if Rules.Build(key) and count(n,10000)>0 then local value=Instance.new("IntValue"); value.Name=key; value.Value=n; value.Parent=player.Miners end
 end
 local placements=typeof(data.Placements)=="table" and data.Placements or {}
 for spot,record in pairs(placements) do
  if typeof(spot)=="string" and typeof(record)=="table" then
   local ore,index=spot:match("^([%w]+)_(%d+)$")
   local build=Rules.Build(record.Build)
   if Config.Ores[ore] and (index=="1" or index=="2") and build and Rules.Yield(Config.Heads[build.Head].Strength,ore)>0 then
    local value=Instance.new("Folder"); value.Name=spot
    value:SetAttribute("Build",record.Build)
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
