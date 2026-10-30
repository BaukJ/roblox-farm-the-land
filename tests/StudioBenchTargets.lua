-- CLIENT read-only hit-target checks in disposable Studio Play.
assert(game:GetService('RunService'):IsStudio())
local map=workspace.MiningValley;local Click=require(game.ReplicatedStorage.Mining.VillageClick)
local board=map['Village leaderboard'];local frame,size=board:GetBoundingBox();local probes=0
local origins={}
for _,v in map:GetDescendants() do if v:IsA('Seat') and v:GetAttribute('EnergyRestBench') and v:GetAttribute('BenchShopAccess')~=false then table.insert(origins,v.Position+Vector3.new(0,4,0)) end end
assert(#origins>0,'Village bench origins')
for _,origin in origins do for _,x in {-.45,0,.45} do for _,y in {-.45,0,.45} do
 local target=frame:PointToWorldSpace(Vector3.new(size.X*x,size.Y*y,0))
 assert(Click.Target(map,Ray.new(origin,(target-origin).Unit))=='Leaderboard','Full board from bench');probes+=1
end end end
for _,v in board:GetDescendants() do if v:IsA('SurfaceGui') then assert(not v.Active,'Parchment captures world clicks') end end
for _,key in {'PickaxeShop','UpgradeShop','SellShop','WarehouseShop'} do
 local counter=map[key];local warehouse=key=='WarehouseShop';local f=warehouse and counter:GetAttribute('WarehouseFrame') or counter.CFrame*CFrame.new(0,-2,8)
 for _,side in {-1,1} do local x=side*(warehouse and 24 or 19);local y=warehouse and 27 or 23
  local origin=f:PointToWorldSpace(Vector3.new(x,y,-40));local target=f:PointToWorldSpace(Vector3.new(x,y,0))
  assert(Click.Target(map,Ray.new(origin,(target-origin).Unit))==key,'Expanded shop target '..key);probes+=1
 end
end
print('PASS bench browsing: '..probes..' board/expanded shop rays; parchment does not capture clicks')
