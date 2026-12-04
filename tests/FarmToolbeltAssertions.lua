-- The toolbelt in a game that grows crops: seeds, plantable produce and the game's own supplies.
local attrs={TeleportCrystals=1,WateringCanUses=10,Bread=2,EnergyDrinks=1}
local stock={}
local bag={FindFirstChild=function(_,k) return stock[k] end}
local p={GetAttribute=function(_,k) return attrs[k] end,FindFirstChild=function(_,k) return k=="FarmBag" and bag or nil end}
local grain=FarmCatalog.Order.Grains[1].Id
local seed,produce="Seed:"..grain,"Produce:"..grain
stock[seed]={Value=3};stock[produce]={Value=2}
local slots,suppressed=Belt.Reconcile(p,Belt.Decode(nil),{})
assert(slots[1]==seed and slots[2]==produce,"Seeds, then plantable produce, fill the belt first")
assert(slots[3]=="TeleportCrystals" and slots[4]=="WateringCanUses","Then the game's own supplies")
if Config.Features.Energy and Config.Features.Consumables then
 assert(slots[5]=="Bread" and slots[6]=="EnergyDrinks" and slots[7]=="","Energy supplies follow when the game has energy")
else
 assert(slots[5]=="" and not table.find(slots,"Bread") and not table.find(slots,"EnergyDrinks"),"Supplies this game does not sell stay off the belt")
end
local saved=Belt.Encode(slots);assert(Belt.Encode(Belt.Decode(saved))==saved)
local reordered=table.clone(slots);reordered[1],reordered[10]=reordered[10],reordered[1]
slots,suppressed=Belt.Edit(p,slots,suppressed,reordered)
assert(slots[10]==seed and slots[1]=="","A moved item keeps its new slot and is not refilled")
local forged=table.clone(slots);forged[1]="Seed:NotACrop"
assert(Belt.Edit(p,slots,suppressed,forged)==nil,"Items the player does not hold are rejected")
local duplicate=table.clone(slots);duplicate[1]=seed
assert(Belt.Edit(p,slots,suppressed,duplicate)==nil,"An item cannot fill two slots")
stock[seed].Value=0;attrs.TeleportCrystals=0
slots=Belt.Reconcile(p,slots,suppressed)
assert(not table.find(slots,seed) and not table.find(slots,"TeleportCrystals"),"Used-up items leave the belt")
assert(table.find(slots,produce) and table.find(slots,"WateringCanUses"),"Held items stay")
print("PASS farm toolbelt: seeds and produce first, game supplies only, reordering, forged and duplicate rejection, used-up removal")
