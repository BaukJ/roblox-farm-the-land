local fs=require('@lune/fs');local r=require('@lune/roblox');local H=require('../src/CopperHollow')
local Visuals=require('../src/DepositVisuals')
local game=r.deserializePlace(fs.readFile('MiningValley-Shop.rbxlx'));local map=game:GetService('Workspace').MiningValley
local room=map.ExplorationRooms['Copper Cart Hollow'];local geometry=room['Hollow expansion'];local area=0
assert(room:GetAttribute('FloorShape')=='Asymmetric quarry' and room:GetAttribute('HollowVersion')==H.Version)
local function parts(model)
 local result={}
 for _,p in model:GetDescendants() do if p:IsA('BasePart') then
  table.insert(result,p.Name..'|'..tostring(p.CFrame)..'|'..tostring(p.Size)..'|'..tostring(p.CanCollide)..'|'..tostring(p.CanQuery))
 end end
 table.sort(result);return table.concat(result,'\n')
end
for _,p in geometry:GetChildren() do if p:IsA('BasePart') then
 assert(p.Anchored and not p.CanTouch)
 if p.Name=='Hollow floor' then area+=p.Size.X*p.Size.Z;assert(p.Material==r.Enum.Material.Rock);assert(p.CanCollide and p.CanQuery and p.CFrame.UpVector.Y>.999) end
 if p.Name=='Rusty cart rail' or p.Name=='Railway sleeper' then assert(not p.CanCollide and not p.CanQuery) end
end end
assert(area>math.pi*58^2*1.15,'Room floor should be substantially larger')
assert(geometry:GetAttribute('CaveLength')==48)
local f=geometry:GetAttribute('CaveFrame');local b=f:PointToObjectSpace(map.BauxiteWall.CFrame.Position)
assert(b.X>=16 and b.Z>=30 and b.Z<=40,'Bauxite not inside the cave')
assert(f:PointToObjectSpace(map.Scenery.BauxiteSign.CFrame.Position).X>=20,'Sign not left of cave')
assert(#map['Rockfall remnants']:GetChildren()==80,'Permanent verge rubble on ten rockfalls')
local before=parts(map);assert(H.Upgrade(map,r)==geometry and before==parts(map),'Repeated upgrade changes scenery')
local baseline=require('@lune/process').args[1] or '.tools/BeforeCopperHollow.rbxlx'
local original=r.deserializePlace(fs.readFile(baseline)):GetService('Workspace').MiningValley
local copper,extra,limestone=map.CopperOutcrop2_3,map.CopperOutcrop2_4,map.LimestoneWall
assert(copper:GetAttribute('OreType')=='Copper' and extra:GetAttribute('OreType')=='Copper' and limestone:GetAttribute('OreType')=='Limestone')
assert(copper.CFrame:PointToObjectSpace(extra.CFrame.Position).X>18)
for _,wall in {copper,extra,limestone} do assert(#Visuals.Veins(wall)==15) end
assert(#map.MinerSpots:GetChildren()==#original.MinerSpots:GetChildren())
assert(map.MinerSpots.Copper_1:GetAttribute('DepositName')==copper.Name)
for _,pad in map.MinerSpots:GetChildren() do assert(pad:GetAttribute('DepositName')~=extra.Name) end
if original.ExplorationRooms[room.Name]:GetAttribute('HollowVersion')==7 then
 assert(copper.CFrame==original.LimestoneWall.CFrame and limestone.CFrame==original.CopperOutcrop2_3.CFrame,'Outdoor faces did not exchange sites')
 local old=original.MinerSpots.Copper_1
 local offset=original.CopperOutcrop2_3.CFrame:PointToObjectSpace(old:GetAttribute('WallContact'))
 assert((copper.CFrame:PointToObjectSpace(map.MinerSpots.Copper_1:GetAttribute('WallContact'))-offset).Magnitude<.001)
 assert(parts(geometry)==parts(original.ExplorationRooms[room.Name]['Hollow expansion']),'Cave or rail geometry changed')
end
for _,other in original.ExplorationRooms:GetChildren() do if other:GetAttribute('Index')~=2 then
 assert(parts(other)==parts(map.ExplorationRooms[other.Name]),'Changed another room: '..other.Name)
end end
for _,pad in original.MinerSpots:GetChildren() do
 local current=map.MinerSpots:FindFirstChild(pad.Name);assert(current and current:GetAttribute('OreType')==pad:GetAttribute('OreType'),'Saved pad ID lost')
 if pad.Name~='Bauxite_1' and pad.Name~='Bauxite_2' and pad.Name~='Copper_1' then assert(current.CFrame==pad.CFrame,'Unrelated pad moved') end
end
for _,gate in original.Shortcuts:GetChildren() do assert(parts(gate)==parts(map.Shortcuts[gate.Name]) and gate.CFrame==map.Shortcuts[gate.Name].CFrame,'Passage progress geometry changed') end
local fresh=H.Upgrade(original,r)
local function physical(m)local list={};for _,p in m:GetDescendants() do if p:IsA("BasePart") then table.insert(list,p) end end;return list end
local aa,bb=physical(fresh),physical(geometry);assert(#aa==#bb)
for i,p in aa do
 local q=bb[i];assert(p.Name==q.Name and (p.Size-q.Size).Magnitude<.002,"Fresh shape differs")
 local a,b={p.CFrame:GetComponents()},{q.CFrame:GetComponents()}
 for k,v in a do assert(math.abs(v-b[k])<.002,"Fresh geometry differs beyond serialization tolerance") end
end
print('PASS Copper Hollow: swapped faces, extra manual copper, stable pad/gate IDs, preserved room geometry and non-tripping rails')
