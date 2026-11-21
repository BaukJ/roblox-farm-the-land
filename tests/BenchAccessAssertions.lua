local Access=require('../src/core/BenchAccess')
local map={};local ready=true
local human={Health=100};local tagged=true;local inside=true;local isSeat=true
local seat={Occupant=human,IsA=function()return isSeat end,GetAttribute=function()return tagged end,IsDescendantOf=function(_,target)return inside and target==map end}
human.SeatPart=seat
local player={GetAttribute=function(_,name)return name=='ProfileReady' and ready or name=='Resting' end,Character={FindFirstChildOfClass=function()return human end}}
for _,name in {'PickaxeShop','UpgradeShop','SellShop','WarehouseShop','TempleShop'} do assert(Access.Allows(player,map,name),name) end
for _,name in {'MinersShop','made-up-shop'} do assert(not Access.Allows(player,map,name),name) end
human.SeatPart=nil;assert(not Access.Allows(player,map,'UpgradeShop'),'Resting flag alone must not allow shopping');human.SeatPart=seat
seat.Occupant=nil;assert(not Access.Allows(player,map,'UpgradeShop'));seat.Occupant=human
tagged=false;assert(not Access.Allows(player,map,'UpgradeShop'));tagged=true
inside=false;assert(not Access.Allows(player,map,'UpgradeShop'));inside=true
isSeat=false;assert(not Access.Allows(player,map,'UpgradeShop'));isSeat=true
ready=false;assert(not Access.Allows(player,map,'UpgradeShop'));ready=true
human.Health=0;assert(not Access.Allows(player,map,'UpgradeShop'))
print('PASS bench shop whitelist, real occupied village seat, forged Resting, unready and dead guards')

human.Health=100;seat.GetAttribute=function(_,k)if k=='BenchShopAccess' then return false end;return true end
assert(not Access.Allows(player,map,'SellShop'),'Remote quarry seat cannot grant village shopping')
print('PASS quarry bench cannot grant remote village shop access')
