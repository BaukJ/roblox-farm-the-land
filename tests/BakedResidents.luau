local fs=require('@lune/fs');local r=require('@lune/roblox')
local Rules=require('../src/ResidentRules');local Art=require('../src/ResidentModel')
local function load(source,extra)
 local f=assert(loadstring(source));setfenv(f,setmetatable(extra or {},{__index=getfenv()}));return f()
end
local Config=load(require('../tools/SourcePath').ConfigText(),{Color3=r.Color3})
-- Lune does not implement Model:ScaleTo. PickaxeModel resets WorldPivot to identity first,
-- so scaling each part's size and position about the origin is equivalent here.
local function scaleTo(model,scale)
 for _,p in model:GetDescendants() do if p:IsA('BasePart') then
  local at=p.CFrame;p.Size*=scale;p.CFrame=r.CFrame.new(at.Position*scale)*at.Rotation
 end end
end
local pickaxeSource=fs.readFile('src/core/PickaxeModel.lua'):gsub('local Config=require%(script.Parent.Config%)','')
pickaxeSource=pickaxeSource:gsub('model:ScaleTo%(scale%)','scaleTo(model,scale)')
local Pickaxe=load(pickaxeSource,{Config=Config,Color3=r.Color3,CFrame=r.CFrame,Vector3=r.Vector3,Instance=r.Instance,Enum=r.Enum,scaleTo=scaleTo})
local api=setmetatable({Pickaxe=Pickaxe},{__index=r})
local place=r.deserializePlace(fs.readFile('FarmTheLand.rbxlx'));local map=place:GetService('Workspace').MiningValley
local room=map.ExplorationRooms['Willow Clay Quarry'];local center=room:GetAttribute('Center')
local folder=r.Instance.new('Folder');folder.Name='ResidentAcceptance'
local colliders={}
for _,part in map:GetDescendants() do if part:IsA('BasePart') and part.CanCollide and (part.CFrame.Position-center).Magnitude<175 then table.insert(colliders,part) end end
local function solidAt(point,padding)
 for _,p in colliders do
  local at=p.CFrame:PointToObjectSpace(point);local half=p.Size/2
  if math.abs(at.X)<half.X+padding and math.abs(at.Y)<half.Y+padding and math.abs(at.Z)<half.Z+padding then return p end
 end
end
assert(#Rules.Residents==2)
local samples=0
for _,def in Rules.Residents do
 local rig=Art.Create(def,folder,api);assert(#rig.Parts>=45 and #rig.Parts<100,tostring(#rig.Parts))
 assert(rig.Head.ResidentName.MaxDistance==26)
 local duration=Rules.Duration(def);local previous
 for t=0,duration*2,.05 do
  local sample=Rules.Sample(def,t);assert(sample and Rules.InRoom(sample.X,sample.Z))
  local pos=center+r.Vector3.new(sample.X,0,sample.Z)
  for _,y in {1.2,3,5.7} do
   local obstacle=solidAt(pos+r.Vector3.new(0,y,0),.95)
   assert(not obstacle,string.format('%s route blocked at %.2f (%s) by %s',def.Id,t,tostring(pos),obstacle and obstacle:GetFullName() or ''))
  end
  assert((pos-map.ClayOutcrop1_2.CFrame.Position).Magnitude>27,'Tutorial Clay crowded')
  if previous then assert((pos-previous).Magnitude<.30,'Routine teleports') end;previous=pos
  local pose=Rules.Pose(sample.Action,sample.Time,sample.Speed,def.Phase)
  Art.Pose(rig,r.CFrame.lookAt(pos,r.Vector3.new(center.X+sample.LookX,center.Y,center.Z+sample.LookZ)),pose,r)
  samples+=1
 end
 for _,p in rig.Parts do assert(p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch) end
 for _,action in {'Mine','Rest','Inspect','Walk','Wave'} do
  Art.Pose(rig,r.CFrame.new(center),Rules.Pose(action,1,5.2,0),r)
  for _,p in rig.Parts do assert(p.CFrame.Position.X==p.CFrame.Position.X) end
 end
 Art.Pose(rig,r.CFrame.identity,Rules.Pose('Mine',1.15,0,0),r)
 local head=rig.Tool:FindFirstChild(def.Pickaxe=='Wooden' and 'RoughOakHead' or 'CopperShoulder')
 assert(math.abs(head.CFrame.RightVector.X)<.1,'Pickaxe sharp axis lies sideways across swing')
 assert(math.abs(head.CFrame.LookVector.X)>.98,'Pickaxe still striking broadside')
end
fs.writeFile('.tools/ResidentReview.rbxmx',r.serializeModel({folder},true))
print('PASS two actual resident models, real pickaxes, bounded continuous routines, tutorial clearance, conservative world obstacle samples, all poses and no physics interaction',samples)

