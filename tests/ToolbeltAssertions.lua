local attrs={}
local picks={}
local p={GetAttribute=function(_,k) return attrs[k] end,FindFirstChild=function(_,k) return k=="Pickaxes" and picks or nil end}
function picks:GetChildren() local result={};for k,v in pairs(self) do if type(v)=="table" then table.insert(result,v) end end;return result end
function picks:FindFirstChild(k) return self[k] end
local function pick(id,kind) picks[id]={Name=id,GetAttribute=function(_,key) return key=="Kind" and (kind or "Wooden") or 100 end} end
pick("a","Wooden");pick("b","Copper");attrs.EquippedPickaxeItem="b";attrs.Bread=2
local slots,suppressed=Belt.Reconcile(p,Belt.Decode(nil),{})
assert(slots[1]=="PickaxeStack:Copper" and slots[2]=="PickaxeStack:Wooden" and slots[3]=="Bread")
local saved=Belt.Encode(slots);assert(Belt.Encode(Belt.Decode(saved))==saved)
local reordered=table.clone(slots);reordered[1],reordered[10]=reordered[10],reordered[1]
slots,suppressed=Belt.Edit(p,slots,suppressed,reordered);assert(slots[10]=="PickaxeStack:Copper" and slots[1]=="")
attrs.Bread=0;slots,suppressed=Belt.Reconcile(p,slots,suppressed);assert(table.find(slots,"Bread"),"Empty supply shortcut stays grey")
local removed=table.clone(slots);removed[table.find(removed,"Bread")]=""
slots,suppressed=Belt.Edit(p,slots,suppressed,removed);assert(not table.find(slots,"Bread"),"Removed empty shortcut disappears")
slots,suppressed=Belt.Reconcile(p,slots,suppressed);assert(not table.find(slots,"Bread"),"Empty bag never gains a fake supply")
attrs.Bread=1;slots,suppressed=Belt.Reconcile(p,slots,suppressed);assert(table.find(slots,"Bread"),"New supply auto-fills after zero shortcut removed")
removed=table.clone(slots);removed[table.find(removed,"Bread")]=""
slots,suppressed=Belt.Edit(p,slots,suppressed,removed);assert(suppressed.Bread and not table.find(slots,"Bread"))
local hidden=Belt.EncodeSuppressed(suppressed)
slots,suppressed=Belt.Reconcile(p,Belt.Decode(Belt.Encode(slots)),Belt.Suppressed(p,hidden));assert(not table.find(slots,"Bread"),"Dismissed owned item stays off after rejoin")
attrs.Bread=0;slots,suppressed=Belt.Reconcile(p,slots,suppressed);assert(not suppressed.Bread)
attrs.Bread=3;slots,suppressed=Belt.Reconcile(p,slots,suppressed);assert(table.find(slots,"Bread"))
picks.b=nil;slots,suppressed=Belt.Reconcile(p,slots,suppressed);assert(not table.find(slots,"PickaxeStack:Copper"),"Broken pickaxe shortcut disappears")
local forged=table.clone(slots);forged[10]="Pickaxe:other-player";assert(not Belt.Edit(p,slots,suppressed,forged))
forged[10]="TeleportCrystals";assert(not Belt.Edit(p,slots,suppressed,forged),"Cannot insert an empty unowned supply")
forged[10]=slots[1];assert(not Belt.Edit(p,slots,suppressed,forged),"No duplicate shortcut references")
assert(not Belt.Edit(p,slots,suppressed,{[11]="Bread"}))
for i=1,15 do pick("extra"..i,Config.PickaxeOrder[i]) end
slots,suppressed=Belt.Reconcile(p,slots,suppressed);local n=0;for i,key in slots do assert(i<=10);if key~="" then n+=1 end end;assert(n==10,"Overflow stays in bag rather than extra slots")
local before={};for _,item in picks:GetChildren() do before[item.Name]=item end
removed=table.clone(slots);removed[1]="";Belt.Edit(p,slots,suppressed,removed)
for id,item in before do assert(picks[id]==item,"Removing shortcut must never delete a possession") end
print("PASS saved toolbelt ordering/holes, ten-slot cap, auto-fill, empty supply retention/removal/refill, ownership and possession safety")
