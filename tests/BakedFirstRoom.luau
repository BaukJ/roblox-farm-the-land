local fs=require('@lune/fs');local r=require('@lune/roblox');local B=require('../src/FirstRoom');local Visuals=require('../src/DepositVisuals')
local place=r.deserializePlace(fs.readFile('MiningValley-Shop.rbxlx'));local map=place:GetService('Workspace').MiningValley
local before=r.deserializePlace(fs.readFile('.tools/BeforeFirstRoom.rbxlx')):GetService('Workspace').MiningValley
local room=map.ExplorationRooms['Willow Clay Quarry'];local center=room:GetAttribute('Center')
local model=room['First room workings'];assert(B.Upgrade(map,r)==model)
local expected={ClayWall='Clay',ClayOutcrop1_2='Clay',ClayOutcrop1_3='Copper',CopperWall='Clay',CoalWall='Coal'}
for id,ore in expected do assert(map[id]:GetAttribute('OreType')==ore);assert(#Visuals.Veins(map[id])==15,id..' veins') end
local clayColor=Visuals.Veins(map.ClayWall)[1].Color
for _,vein in Visuals.Veins(map.CopperWall) do assert(vein.Color==clayColor) end
local willowSign
for _,part in map.Scenery:GetDescendants() do
 if part:IsA('BasePart') and part.Name=='ClaySign' and (part.CFrame.Position-map.CopperWall.CFrame.Position).Magnitude<10 then
  willowSign=part
  break
 end
end
assert(willowSign and willowSign:GetAttribute('FrontText')=='CLAY\n◉ 2 each')
assert(willowSign:GetAttribute('BackText')==willowSign:GetAttribute('FrontText'))
for _,label in willowSign:GetDescendants() do
 if label:IsA('TextLabel') then assert(label.Text==willowSign:GetAttribute('FrontText')) end
end
assert((map.ClayOutcrop1_2.CFrame.Position-before.CoalWall.CFrame.Position).Magnitude<.001)
assert((map.CopperWall.CFrame.Position-before.ClayOutcrop1_2.CFrame.Position).Magnitude<.001)
assert((map.CoalWall.CFrame.Position-(before.CopperWall.CFrame*r.CFrame.new(0,-1.5,3)).Position).Magnitude<.001)
local oldPads,newPads={},{}
for _,p in before.MinerSpots:GetChildren() do oldPads[p.Name]=true end
for _,p in map.MinerSpots:GetChildren() do assert(oldPads[p.Name]);newPads[p.Name]=true end
for id in oldPads do assert(newPads[id],'Saved placement ID removed') end
for id,deposit in {Clay_1='ClayWall',Clay_2='ClayOutcrop1_2',Coal_1='CoalWall'} do assert(map.MinerSpots[id]:GetAttribute('DepositName')==deposit) end
local count=0;for _,p in map.MinerSpots:GetChildren() do if (p.CFrame.Position-center).Magnitude<85 then count+=1;assert(p:GetAttribute('OreType')~='Copper') end end;assert(count==3)
-- Every distant authored part keeps its geometry/collision/material.
local function signature(p)return tostring(p.CFrame)..tostring(p.Size)..tostring(p.CanCollide)..tostring(p.Material)..tostring(p.Color)end
local after={};for _,p in map:GetDescendants() do if p:IsA('BasePart') then after[p:GetFullName()]=after[p:GetFullName()] or {};table.insert(after[p:GetFullName()],signature(p)) end end
local checked=0
for _,p in before:GetDescendants() do if p:IsA('BasePart') and (p.CFrame.Position-center).Magnitude>100 then
 local matches=after[p:GetFullName()];assert(matches and table.find(matches,signature(p)),'Outside geometry changed: '..p:GetFullName());checked+=1
end end
print('PASS first-room repeat, five faces/75 veins, three original saved spots, coal offset and '..checked..' outside-part preservation checks')
