local attrs={ProfileReady=true}
local function folder()
 local f={children={}}
 function f:GetChildren() return self.children end
 function f:ClearAllChildren() for _,v in self.children do self[v.Name]=nil end;self.children={} end
 function f:FindFirstChild(name) return self[name] end
 return f
end
local function value(f,name,n)
 local v={Name=name,Value=n,IsA=function(_,kind) return kind=="IntValue" end}
 f[name]=v;table.insert(f.children,v);return v
end
local p={Inventory=folder(),Warehouse=folder(),Pickaxes=folder(),Miners=folder(),Placements=folder(),leaderstats={Cash={Value=1000}}}
function p.leaderstats:FindFirstChild(id) return self[id] end
function p:GetAttribute(id) return attrs[id] end
function p:SetAttribute(id,v) attrs[id]=v end
function p:FindFirstChild(id) return self[id] end
for id in Config.Ores do value(p.Inventory,id,0);value(p.Warehouse,id,0) end
workspace={FindFirstChild=function() return {FindFirstChild=function() return {} end} end}
Mining.Near=function() return true end
local near="UpgradeShop"
Shop.Near=function(_,name) return name==near end
Shop.BuyUpgrade(p,"Run");assert(not attrs.Run,"Personal upgrade purchased at item shop")
near="TempleShop"
Shop.BuyUpgrade(p,"BagCapacity");assert(not attrs.BagCapacity,"Item upgrade purchased at temple")
p.Inventory.Clay.Value=4;p.Warehouse.Clay.Value=5
Shop.BuyUpgrade(p,"Run")
assert(attrs.Run==1 and p.leaderstats.Cash.Value==875 and p.Inventory.Clay.Value==0 and p.Warehouse.Clay.Value==3,"Upgrade payment must prefer bag ore")
attrs.Run=9;p.leaderstats.Cash.Value=1e9
Shop.BuyUpgrade(p,"Run");assert(attrs.Run==9 and p.leaderstats.Cash.Value==1e9,"Cash alone bypassed final ore")
local quote=Progression.UpgradeQuote(p,"Run");p.Warehouse.Diamond.Value=quote.Ores.Diamond
Shop.BuyUpgrade(p,"Run");assert(attrs.Run==10 and p.Warehouse.Diamond.Value==0 and p.leaderstats.Cash.Value==1e9-quote.Cash)
local cash=p.leaderstats.Cash.Value;Shop.BuyUpgrade(p,"Run");assert(p.leaderstats.Cash.Value==cash,"Over-cap purchase")
Shop.BuyUpgrade(p,"MiningSpeed");assert(not attrs.MiningSpeed,"Hidden upgrade purchased")
p.Inventory.Copper.Value=7;p.Warehouse.Copper.Value=11
Mining.Sell(p,{}, {Copper=3},"Warehouse");assert(p.Inventory.Copper.Value==7 and p.Warehouse.Copper.Value==8 and p.leaderstats.Cash.Value==cash+18)
cash=p.leaderstats.Cash.Value
Mining.Sell(p,{}, {Copper=9},"Warehouse");assert(p.Warehouse.Copper.Value==8 and p.leaderstats.Cash.Value==cash)
Mining.Sell(p,{}, {Copper=1},"Fake");assert(p.leaderstats.Cash.Value==cash)
Mining.Sell(p,{}, {Copper=2},"Bag");assert(p.Inventory.Copper.Value==5 and p.Warehouse.Copper.Value==8)
local warehouseBefore=Rules.Count(p.Warehouse);cash=p.leaderstats.Cash.Value
p.Pickaxes.children={{Name="pick"}};p.Miners.children={{Name="miner"}};p.Placements.children={{Name="installed"}}
Items.LoseCarried(p)
assert(Rules.Count(p.Inventory)==0 and #p.Pickaxes:GetChildren()==0 and #p.Miners:GetChildren()==0)
assert(p.leaderstats.Cash.Value==cash and Rules.Count(p.Warehouse)==warehouseBefore and #p.Placements:GetChildren()==1,"Death damaged protected progress")
Items.Pickaxe=function(player) local item={Name="wood"..#player.Pickaxes.children};table.insert(player.Pickaxes.children,item);return item end
Shop.Equip=function() end
near="PickaxeShop"
p.leaderstats.Cash.Value=10
Shop.BuyOrEquip(p,"Wooden");Shop.BuyOrEquip(p,"Wooden")
assert(p.leaderstats.Cash.Value==0 and #p.Pickaxes:GetChildren()==2,"Wooden tools must always cost five")
Shop.BuyOrEquip(p,"Wooden");assert(#p.Pickaxes:GetChildren()==2,"Free tool with no cash")
print("PASS upgrade resource/cash/cap checks, bag-first payments, warehouse sales isolation, death losses and paid wooden tools")
