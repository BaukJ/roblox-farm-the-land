local fs=require('@lune/fs');local r=require('@lune/roblox');local Builder=require('../src/ChristmasWorld')
local game=r.deserializePlace(fs.readFile('MiningValley-Shop.rbxlx'));local map=game:GetService('Workspace').MiningValley
local world=map['Christmas valley'];assert(Builder.Upgrade(map,r)==world)
local baseline=r.deserializePlace(fs.readFile(require('@lune/process').args[1] or '.tools/BeforeChristmas.rbxlx')):GetService('Workspace').MiningValley
local function signature(root)
 local rows={};local list=root:GetDescendants();table.insert(list,root)
 for _,p in list do if p:IsA('BasePart') and not p:FindFirstAncestor('Christmas gate') then
  table.insert(rows,p:GetFullName()..tostring(p.CFrame)..tostring(p.Size)..tostring(p.CanCollide)..tostring(p.Color)..tostring(p.Material))
 end end
 table.sort(rows);return table.concat(rows,'\n')
end
for _,child in baseline:GetChildren() do if child.Name~='Christmas valley' then assert(map:FindFirstChild(child.Name) and signature(child)==signature(map[child.Name]),'Existing world changed: '..child.Name) end end
local days={};local elves=0;local boughs=0
for _,v in world:GetDescendants() do
 if v:IsA('BasePart') then
  if v:GetAttribute('AdventDay') then local day=v:GetAttribute('AdventDay');assert(day>=1 and day<=25 and not days[day]);days[day]=true;assert(v:FindFirstChildOfClass('ProximityPrompt')) end
  if v.Name=='Fir bough' then boughs+=1 end
  if v.Name~='Winter boundary' and v.Name~='Perimeter snow hill' then assert(v.CFrame.Position.X>=-532 and v.CFrame.Position.X<=-140 and v.CFrame.Position.Z>=-90 and v.CFrame.Position.Z<=280,'Christmas art outside region: '..v.Name) end
 end
 if v:IsA('Model') and v:GetAttribute('ChristmasElf') then elves+=1 end
end
for day=1,25 do assert(days[day]) end
assert(elves==7 and boughs>1000)
assert(world['Holly Lodge'] and not world:FindFirstChild('Starfall Lodge') and world['Grand Christmas tree'])
local seats,hills,hearths,hats,rightTrees=0,0,0,0,0
for _,v in world:GetDescendants() do
 if v:IsA('Seat') then seats+=1;assert(v.CanTouch and not v.Disabled and v.CanCollide,'Seats must support native touch sitting');assert(v:GetAttribute('EnergyRestBench')==true and v:GetAttribute('EnergyRecoveryMultiplier')==5 and v:GetAttribute('BenchShopAccess')==false) end
 if v.Name=='Perimeter snow hill' then
  hills+=1;assert(v.Parent==world['Snow mounds'] and v.CanCollide and v.CanQuery and v:GetAttribute('SnowMound')==true)
  local at=world:GetAttribute('SeasonFrame'):PointToObjectSpace(v.CFrame.Position)
  assert(at.Z-v.Size.Z/2>=0 and at.Z+v.Size.Z/2<=418 and at.X-v.Size.X/2>=-133 and at.X+v.Size.X/2<=218,'Snow hills must stay on the winter floor')
 end
 if v:IsA('Fire') then hearths+=1 end
 if v.Name=='Conical elf hat' then hats+=1;assert(v:IsA('Part') and v.Shape==r.Enum.PartType.Cylinder) end
 assert(v.Name~='Pointed elf hat','Retired wedge hats must not remain')
 if v.Name=='Fir trunk' then
  local at=world:GetAttribute('SeasonFrame'):PointToObjectSpace(v.CFrame.Position)
  if at.X<0 and at.Z<345 then rightTrees+=1;assert(at.X<=-68 and at.X>=-74,'Right tree line must follow the widened edge') end
 end
end
assert(hats==168 and rightTrees>=24,'Seven round cone hats and widened right tree line')
assert(not world['Holly Lodge']:FindFirstChild('Lodge welcome board'))
local lodgeAt=world:GetAttribute('SeasonFrame'):PointToObjectSpace(world['Holly Lodge']['Lodge floor'].CFrame.Position);assert(lodgeAt.X==91,'Lodge must be on the left while entering along +Z')
assert(seats==6 and hills==35 and hearths==1,'Lodge seats, fireplaces and all 35 perimeter mounds')
assert(world:GetAttribute('SeasonMinX')==-95 and world:GetAttribute('SeasonMaxX')==180)
assert(world:GetAttribute('SeasonHalfWidth')==180 and world:GetAttribute('SeasonDepth')==380)
assert(not world:FindFirstChildWhichIsA('SpawnLocation',true))
assert(game:GetService('ReplicatedStorage').Mining.AdventRules and game:GetService('ServerScriptService').AdventService)
local scene=world['Santa and sleigh']
local Santa=require('../src/SantaWorld')
local team=scene['Sleigh team']
local models=0
for _,model in team:GetChildren() do
 if model:IsA('Model') then
  models+=1
  local solid=0
  for _,part in model:GetDescendants() do
   if part:IsA('BasePart') and part.Transparency<1 then
    assert(part.Anchored and part.CanCollide and part.CanQuery and not part:GetAttribute('SantaDecoration'))
    solid+=1
   end
  end
  assert(solid>0)
 end
end
assert(models>=3 and Santa.Install(world)==scene,'The sleigh team must remain solid on repeat install')
print('PASS baked Christmas repeat, 25 gifts, seven elves, fir artwork, lodges, region, no extra spawn and every pre-existing world object preserved')
