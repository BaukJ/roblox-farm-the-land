local fs=require('@lune/fs');local r=require('@lune/roblox');local H=require('../src/CopperHollow')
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
local original=r.deserializePlace(fs.readFile('.tools/BeforeCopperHollow.rbxlx')):GetService('Workspace').MiningValley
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
print('PASS Copper Hollow: floor area',math.floor(area),'stable upgrade/fresh geometry, ten other rooms, all saved pad/gate IDs and non-tripping rails')
