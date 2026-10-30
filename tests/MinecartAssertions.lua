local function player()
 local p={Attributes={ProfileReady=true},Inventory={},Warehouse={},leaderstats={Cash={Value=5000}}}
 for _,ore in Config.InventoryOreOrder do p.Inventory[ore]={Value=0};p.Warehouse[ore]={Value=0} end
 local cargo={Attributes={}}
 function cargo:GetAttribute(k)return self.Attributes[k]end
 function cargo:SetAttribute(k,v)self.Attributes[k]=v end
 function p:GetAttribute(k)return self.Attributes[k]end
 function p:SetAttribute(k,v)self.Attributes[k]=v end
 function p:FindFirstChild(k)if k=="MinecartOres" then return cargo end end
 return p,cargo
end
local p,cargo=player();p.Warehouse.Bauxite.Value=20
assert(not Cart.Buy(p,true) and p.leaderstats.Cash.Value==5000,"Warehouse Bauxite cannot pay")
p.Inventory.Bauxite.Value=20
assert(not Cart.Buy(p,false) and p.Inventory.Bauxite.Value==20,"Range guard")
p.leaderstats.Cash.Value=4999;assert(not Cart.Buy(p,true) and p.Inventory.Bauxite.Value==20,"Rejected purchase charges nothing")
p.leaderstats.Cash.Value=5000;assert(Cart.Buy(p,true));assert(p.Inventory.Bauxite.Value==0 and p.leaderstats.Cash.Value==0 and p:GetAttribute("MinecartTipTriggered"))
p.Inventory.Bauxite.Value=20;p.leaderstats.Cash.Value=5000
assert(not Cart.Buy(p,true) and p.leaderstats.Cash.Value==5000 and p.Inventory.Bauxite.Value==20,"Duplicate purchase cannot charge again")
p.Inventory.Clay.Value=110;p.Inventory.Mud.Value=10
assert(Cart.LoadBag(p)==100 and Cart.Count(cargo)==100 and p.Inventory.Clay.Value==10 and p.Inventory.Bauxite.Value==20)
assert(Cart.LoadBag(p)==0,"Full cart leaves remaining bag ore")
p.Warehouse.Bauxite.Value=0
assert(Cart.Deposit(p,70)==70 and Cart.Count(cargo)==30 and p.Warehouse.Clay.Value==70 and p:GetAttribute("QuestDeposited")==70)
assert(Cart.Deposit(p,70)==0 and Cart.Count(cargo)==30,"Full warehouse must preserve cart contents")
assert(Cart.Deposit(p,100)==30 and Cart.Count(cargo)==0 and p:GetAttribute("QuestDeposited")==100)
assert(Cart.LoadBag(p)==40 and p.Inventory.Mud.Value==0 and p.Inventory.Bauxite.Value==0)
local snapshot=Cart.Capture(p);local q,target=player();Cart.Restore(q,snapshot,target)
assert(Cart.Count(target)==40 and q:GetAttribute("MinecartOwned") and not q:GetAttribute("PushingMinecart"))
Cart.Restore(q,{Owned=true,Ores={Clay=120},Position={X=0,Y=0,Z=100,Yaw=1}},target);assert(Cart.Count(target)==120 and q:GetAttribute("MinecartZ")==100)
assert(Cart.LoadBag(q)==0,"Saved overflow is preserved, never grows")
assert(not Cart.Position({X=math.huge,Y=0,Z=0,Yaw=0}) and not Cart.Position({X=0,Y=-999,Z=0,Yaw=0}))
p:SetAttribute("ProfileReady",false);assert(Cart.LoadBag(p)==0 and Cart.Deposit(p,1000)==0 and not Cart.Buy(p,true))
print("PASS minecart bag-only payment, exact-once purchase, 100-ore load, warehouse capacity/quest accounting, cargo save/overflow and unready guards")
