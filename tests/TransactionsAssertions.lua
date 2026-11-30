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
do
 local coins="You need 2k coins"
 local copper="You need 8 Copper in your bag or warehouse"
 local ok,reason=Economy.Afford(p,{Cash=2000,Ores={}})
 assert(not ok and reason==coins)
 p.Inventory.Copper.Value=3;p.Warehouse.Copper.Value=4
 ok,reason=Economy.Spend(p,{Cash=2000,Ores={Copper=8}})
 assert(not ok and reason==copper.."\n"..coins)
 assert(p.leaderstats.Cash.Value==1000 and p.Inventory.Copper.Value==3 and p.Warehouse.Copper.Value==4)
 ok,reason=Economy.Afford(p,{Cash=1000,Ores={Copper=8}})
 assert(not ok and reason==copper)
 p.Warehouse.Copper.Value=5
 assert(Economy.Afford(p,{Cash=1000,Ores={Copper=8}}))
 p.Inventory.Copper.Value=0;p.Warehouse.Copper.Value=0
 local capacity=Progression.WarehouseCapacity(p)
 p.Warehouse.Clay.Value=capacity-2;p.Inventory.Clay.Value=5
 local moved,warning=Economy.DepositAll(p)
 assert(moved==2 and warning=="Warehouse full" and p.Inventory.Clay.Value==3)
 moved,warning=Economy.DepositAll(p)
 assert(moved==0 and warning=="Warehouse full" and p.Inventory.Clay.Value==3)
 assert(Economy.Transfer(p,"Clay",1)=="Warehouse full")
 assert(p.Inventory.Clay.Value==3 and p.Warehouse.Clay.Value==capacity)
 Economy.Transfer(p,"Clay",-1)
 assert(p.Inventory.Clay.Value==4 and p.Warehouse.Clay.Value==capacity-1)
 moved,warning=Economy.DepositAll(p)
 assert(moved==1 and warning=="Warehouse full")
 p.Warehouse.Clay.Value=0;p.Inventory.Clay.Value=0
 moved,warning=Economy.DepositAll(p)
 assert(moved==0 and warning==nil)
 attrs.QuestDeposited=nil
 print("PASS purchase shortages, warehouse reaches/full/retry/withdrawal and ore conservation")
end
if not Config.Features.Crops then
workspace={GetServerTimeNow=os.clock,FindFirstChild=function() return {FindFirstChild=function() return {} end} end}
Mining.Near=function() return true end
assert(not Shop.Near(p,"WarehouseShop"),"Warehouse counter must reject level 1")
attrs.XP=Progression.XPForLevel(5)
assert(Shop.Near(p,"WarehouseShop"),"Warehouse counter must open at level 5")
assert(not Shop.BuyOreDropOff(p),"Drop-off must reject level 5")
attrs.XP=Progression.XPForLevel(7)
local nearWarehouse=Shop.Near
Shop.Near=function() return false end
assert(not Shop.BuyOreDropOff(p),"Drop-off must require the warehouse counter")
Shop.Near=nearWarehouse
p.leaderstats.Cash.Value=499
assert(not Shop.BuyOreDropOff(p) and not attrs.OreDropOffOwned,"Drop-off must reject insufficient cash")
p.leaderstats.Cash.Value=1000
assert(Shop.BuyOreDropOff(p) and attrs.OreDropOffOwned and p.leaderstats.Cash.Value==500)
assert(not Shop.BuyOreDropOff(p) and p.leaderstats.Cash.Value==500,"Drop-off must charge only once")
p.leaderstats.Cash.Value=1000
local near="UpgradeShop"
attrs.XP=Progression.XPForLevel(Config.MaxPlayerLevel)
Shop.Near=function(_,name) return name==near end
local cashBefore=p.leaderstats.Cash.Value
assert(Shop.BuyUpgrade(p,"SurveyorCompass")=="Unknown upgrade.")
assert(p.leaderstats.Cash.Value==cashBefore and not attrs.SurveyorCompass)
Shop.BuyUpgrade(p,"Run");assert(not attrs.Run,"Personal upgrade purchased at item shop")
near="TempleShop"
Shop.BuyUpgrade(p,"BagCapacity");assert(not attrs.BagCapacity,"Item upgrade purchased at temple")
p.Inventory.Clay.Value=4;p.Warehouse.Clay.Value=11
Shop.BuyUpgrade(p,"Run")
assert(attrs.QuestTemple==1 and attrs.Run==1 and p.leaderstats.Cash.Value==900 and p.Inventory.Clay.Value==4 and p.Warehouse.Clay.Value==11,"Personal upgrades should use cash and levels")
local templeBefore=attrs.QuestTemple
near="UpgradeShop";Shop.BuyUpgrade(p,"WarehouseCapacity");assert(not attrs.WarehouseCapacity,"Warehouse space sold at item shop")
near="WarehouseShop";Shop.BuyUpgrade(p,"WarehouseCapacity");assert(p.Inventory.Clay.Value==0 and p.Warehouse.Clay.Value==3,"Warehouse material payment must prefer bag")
assert(attrs.QuestTemple==templeBefore,'Item shop upgrade is not a temple quest')
near="TempleShop"
attrs.AutoRun=0;attrs.Run=0;local priorCash=p.leaderstats.Cash.Value
Shop.BuyUpgrade(p,"AutoRun");assert(attrs.AutoRun==0 and p.leaderstats.Cash.Value==priorCash,"Auto-run requires Run")
attrs.Run=1;Shop.BuyUpgrade(p,"AutoRun");assert(attrs.AutoRun==1)
p.leaderstats.Cash.Value=10000;attrs.XP=Progression.XPForLevel(13)
Shop.BuyUpgrade(p,"AutoMine");assert(not attrs.AutoMine,"Auto-mine level gate")
attrs.XP=Progression.XPForLevel(14);Shop.BuyUpgrade(p,"AutoMine");assert(attrs.AutoMine==1 and p.leaderstats.Cash.Value==7500)
attrs.XP=Progression.XPForLevel(Config.MaxPlayerLevel)
attrs.Run=29;p.leaderstats.Cash.Value=1e9
Shop.BuyUpgrade(p,"Run");assert(attrs.Run==29 and p.leaderstats.Cash.Value==1e9,"Cash alone bypassed final ore")
local quote=Progression.UpgradeQuote(p,"Run");p.Warehouse.Diamond.Value=quote.Ores.Diamond
Shop.BuyUpgrade(p,"Run");assert(attrs.Run==30 and p.Warehouse.Diamond.Value==0 and p.leaderstats.Cash.Value==1e9-quote.Cash)
local templeBefore=attrs.QuestTemple
local cash=p.leaderstats.Cash.Value;Shop.BuyUpgrade(p,"Run");assert(p.leaderstats.Cash.Value==cash,"Over-cap purchase")
assert(attrs.QuestTemple==templeBefore,'Failed upgrade cannot count for a quest')
near="UpgradeShop";Shop.BuyUpgrade(p,"MiningSpeed");assert(not attrs.MiningSpeed,"Mining speed sold outside temple")
near="TempleShop";attrs.XP=Progression.XPForLevel(4)
Shop.BuyUpgrade(p,"MiningSpeed");assert(not attrs.MiningSpeed and p.leaderstats.Cash.Value==cash,"Mining speed level gate")
attrs.XP=Progression.XPForLevel(5);p.leaderstats.Cash.Value=149
Shop.BuyUpgrade(p,"MiningSpeed");assert(not attrs.MiningSpeed and p.leaderstats.Cash.Value==149,"Mining speed cash gate")
p.leaderstats.Cash.Value=150;Shop.BuyUpgrade(p,"MiningSpeed");assert(attrs.MiningSpeed==1 and p.leaderstats.Cash.Value==0)
attrs.XP=Progression.XPForLevel(Progression.UpgradeLevel("MiningSpeed",2))-1;p.leaderstats.Cash.Value=1e9
Shop.BuyUpgrade(p,"MiningSpeed");assert(attrs.MiningSpeed==1 and p.leaderstats.Cash.Value==1e9,"Next speed rank gate")
local maxSpeed=Config.Upgrades.MiningSpeed.MaxLevel
attrs.XP=Progression.XPForLevel(Config.MaxPlayerLevel);attrs.MiningSpeed=maxSpeed-1
Shop.BuyUpgrade(p,"MiningSpeed");assert(attrs.MiningSpeed==maxSpeed-1 and p.leaderstats.Cash.Value==1e9,"Final speed rank needs Diamond")
local speedQuote=Progression.UpgradeQuote(p,"MiningSpeed");p.Warehouse.Diamond.Value=speedQuote.Ores.Diamond
Shop.BuyUpgrade(p,"MiningSpeed");assert(attrs.MiningSpeed==maxSpeed and p.Warehouse.Diamond.Value==0 and p.leaderstats.Cash.Value==1e9-speedQuote.Cash)
local afterSpeed=p.leaderstats.Cash.Value;Shop.BuyUpgrade(p,"MiningSpeed");assert(attrs.MiningSpeed==maxSpeed and p.leaderstats.Cash.Value==afterSpeed,"Mining speed cap")
p.leaderstats.Cash.Value=cash
p.Inventory.Copper.Value=7;p.Warehouse.Copper.Value=11
attrs.TutorialStep=2;Mining.Sell(p,{}, {Copper=3},"Warehouse");assert(attrs.TutorialStep==3,"First successful sale advances introduction");assert(p.Inventory.Copper.Value==7 and p.Warehouse.Copper.Value==8 and p.leaderstats.Cash.Value==cash+18)
cash=p.leaderstats.Cash.Value
Mining.Sell(p,{}, {Copper=9},"Warehouse");assert(p.Warehouse.Copper.Value==8 and p.leaderstats.Cash.Value==cash)
Mining.Sell(p,{}, {Copper=1},"Fake");assert(p.leaderstats.Cash.Value==cash)
Mining.Sell(p,{}, {Copper=2},"Bag");assert(p.Inventory.Copper.Value==5 and p.Warehouse.Copper.Value==8)
attrs.ChecklistStep=3;p.Inventory.Clay.Value=6
local tutorialSaleMessage,tutorialSale=Mining.Sell(p,{}, {Clay=6},"Bag")
assert(tutorialSale and tutorialSaleMessage=="Sold ore for ◉ 12" and attrs.ChecklistStep==4,"Completing the tutorial Clay sale is identified for closing the whole Sell screen")
local _,ordinarySale=Mining.Sell(p,{}, {Copper=1},"Bag");assert(not ordinarySale,"Later sales do not trigger tutorial screen closure")
near="TempleShop";attrs.ChecklistStep=4;attrs.XP=Progression.XPForLevel(2);p.leaderstats.Cash.Value=1000
local continuousMessage,continuousSave,continuousTutorial=Shop.BuyUpgrade(p,"ContinuousMining")
assert(continuousMessage=="Continuous mining upgraded to level 1!" and not continuousSave and continuousTutorial and attrs.ChecklistStep==5,"Tutorial Continuous Mining purchase completes its step and signals screen closure")
local _,_,ordinaryContinuous=Shop.BuyUpgrade(p,"ContinuousMining");assert(not ordinaryContinuous,"Later temple purchases do not trigger tutorial closure")
attrs.ChecklistStep=7;attrs.XP=Progression.XPForLevel(3);attrs.Run=0;p.leaderstats.Cash.Value=1000
local runMessage,runSave,runTutorial=Shop.BuyUpgrade(p,"Run")
assert(runMessage=="Run upgraded to level 1!" and not runSave and runTutorial and attrs.ChecklistStep==8,"Tutorial Run purchase advances its step and signals screen closure")
local _,_,ordinaryRun=Shop.BuyUpgrade(p,"Run");assert(not ordinaryRun,"Later running upgrades do not trigger tutorial closure")
local warehouseBefore=Rules.Count(p.Warehouse);cash=p.leaderstats.Cash.Value
p.Pickaxes.children={{Name="pick"}};p.Miners.children={{Name="miner"}};p.Placements.children={{Name="installed"}}
local permanentXP=attrs.XP
Items.LoseCarried(p)
assert(attrs.XP==permanentXP,"Death lost permanent XP")
assert(Rules.Count(p.Inventory)==0 and #p.Pickaxes:GetChildren()==0 and #p.Miners:GetChildren()==0)
assert(p.leaderstats.Cash.Value==cash and Rules.Count(p.Warehouse)==warehouseBefore and #p.Placements:GetChildren()==1,"Death damaged protected progress")
Items.Pickaxe=function(player) local item={Name="wood"..#player.Pickaxes.children};table.insert(player.Pickaxes.children,item);return item end
do
 local novice=Config.Pickaxes.Novice
 assert(novice.EnergyCost==2 and novice.MiningDuration==0.9)
 assert(Rules.Yield(novice.Strength,"Coal")>0 and Rules.Yield(novice.Strength,"Limestone")==0)
 assert(table.find(Config.CarriedPickaxeOrder,"Novice") and not table.find(Config.PickaxeOrder,"Novice"))
 local grant,nearShop=Items.Pickaxe,Shop.Near
 Shop.Near=function() return true end
 assert(Shop.BuyOrEquip(p,"Novice")=="Unknown pickaxe.")
 Shop.Near=nearShop
 Items.Pickaxe=function(player,kind)
  assert(player==p and kind=="Novice")
  return grant(player)
 end
 attrs.ChecklistStep=0
 assert(not ChecklistService.DeliverNovice(p))
 attrs.ChecklistStep=22
 local clay=p.Inventory.Clay
 local previousClay=clay.Value
 clay.Value+=Progression.Capacity(p)-Rules.BagUsed(p)
 assert(not ChecklistService.DeliverNovice(p) and not attrs.NovicePickaxeGranted)
 clay.Value-=1
 assert(ChecklistService.DeliverNovice(p) and attrs.NovicePickaxeGranted)
 table.remove(p.Pickaxes.children)
 clay.Value=previousClay
 assert(not ChecklistService.DeliverNovice(p),"Losing the prize must not grant another copy")
 attrs.ChecklistStep=nil;attrs.NovicePickaxeGranted=nil
 Items.Pickaxe=grant
end
local equippedKind,nextEquippedKind=nil,"Wooden"
local equipCalls={}
Items.Equipped=function()
 return equippedKind and {GetAttribute=function(_,key) return key=="Kind" and equippedKind or nil end} or nil
end
Shop.Equip=function(_,itemId)
 table.insert(equipCalls,itemId)
 equippedKind=nextEquippedKind
end
near="PickaxeShop"
p.leaderstats.Cash.Value=10
attrs.ChecklistStep=1;attrs.TutorialStep=0
local tutorialPickaxeMessage,tutorialPickaxe=Shop.BuyOrEquip(p,"Wooden")
assert(tutorialPickaxe and tutorialPickaxeMessage=="Wooden pickaxe bought and equipped!" and attrs.ChecklistStep==2,"Successful tutorial pickaxe purchase is identified and advances the checklist")
assert(attrs.TutorialStep==1 and #equipCalls==1,"A newly bought pickaxe auto-equips")
nextEquippedKind="Wooden"
local _,ordinaryPickaxe=Shop.BuyOrEquip(p,"Wooden");assert(not ordinaryPickaxe,"Later purchases do not trigger tutorial shop closure")
assert(#equipCalls==1 and equippedKind=="Wooden","Buying the already-equipped pickaxe tier leaves it equipped")
assert(p.leaderstats.Cash.Value==0 and #p.Pickaxes:GetChildren()==2 and attrs.QuestBought_Wooden==2,"Wooden tools must always cost five and count only paid purchases")
Shop.BuyOrEquip(p,"Wooden");assert(#p.Pickaxes:GetChildren()==2 and attrs.QuestBought_Wooden==2,"Failed purchase cannot count for a quest")
attrs.XP=Progression.XPForLevel(4);p.leaderstats.Cash.Value=500;nextEquippedKind="Copper"
Shop.BuyOrEquip(p,"Copper")
assert(#equipCalls==2 and equippedKind=="Copper","Buying a different pickaxe tier equips that tier")
print("PASS upgrade resource/cash/cap checks, bag-first payments, warehouse sales isolation, death losses and paid wooden tools")

-- XP is awarded by the real completed-hit method, never multiplied by yield.
attrs.XP=0;attrs.Level=1
local tool={GetAttribute=function() return "Titanium" end}
p.Character={FindFirstChildOfClass=function() return tool end}
local actualCheck=Mining.Check
Mining.Check=function() return true end
local wallAttrs={OreType="Clay"}
local wall={GetAttribute=function(_,key) return wallAttrs[key] end,SetAttribute=function(_,key,value) wallAttrs[key]=value end}
p.Inventory.Clay.Value=0;local message,hit,award=Mining.Mine(p,wall)
assert(attrs.TutorialStep==2,"Successful first ore advances introduction")
assert(hit and award==5 and p.Inventory.Clay.Value==5 and attrs.XP==2,"Five clay must grant only two XP and confirm five fragments")
Mining.Mine(p,wall);assert(attrs.XP==2,"Throttled hit granted XP")
Mining.Cleanup(p);p.Inventory.Clay.Value=Progression.Capacity(p)
Mining.Mine(p,wall);assert(attrs.XP==2,"Full bag granted XP")
p.Inventory.Clay.Value=0;Mining.Cleanup(p)
wallAttrs.OreType="Copper"
Mining.Mine(p,wall);assert(attrs.XP==5,"Copper hit must grant three XP")
Mining.Check=function() return false,"Too far" end
Mining.Cleanup(p);Mining.Mine(p,wall);assert(attrs.XP==5,"Rejected hit granted XP")
Mining.Check=function() return true end
wallAttrs.OreType="Clay"
for _,free in {1,3} do
 Mining.Cleanup(p);p.Inventory.Copper.Value=0;p.Inventory.Clay.Value=0
 p.Inventory.Clay.Value=Progression.Capacity(p)-Rules.BagUsed(p)-free
 local _,ok,count=Mining.Mine(p,wall)
 assert(ok and count==free and Rules.BagUsed(p)==Progression.Capacity(p),"Cosmetic receipt must match the capacity-limited award")
end
Mining.Cleanup(p);local _,full,count=Mining.Mine(p,wall);assert(not full and count==nil,"Full bag must not create a cosmetic award")
attrs.XP=5;p.Inventory.Clay.Value=0
attrs.DoubleXPOwned=true;local oldXP=attrs.XP;Progression.AddMiningXP(p,"Copper");assert(attrs.XP==oldXP+6,"Verified pass doubles per-hit XP");Progression.AddMiningXP(p,"Mud");assert(attrs.XP==oldXP+6,"Mud cannot grant doubled XP");attrs.DoubleXPOwned=false
tool.GetAttribute=function() return "Emberfang" end
for _,legacy in {false,true} do
 attrs.DoubleXPOwned=legacy;oldXP=attrs.XP
 Mining.Cleanup(p)
 local _,success=Mining.Mine(p,wall)
 assert(success and attrs.XP==oldXP+4,"Special pickaxe doubles ore XP without stacking")
end
attrs.DoubleXPOwned=false
tool.GetAttribute=function() return "Titanium" end
for level=1,Config.MaxPlayerLevel do
 attrs.XP=Progression.XPForLevel(level);assert(Progression.PlayerLevel(p)==level)
 if level>1 then attrs.XP-=1;assert(Progression.PlayerLevel(p)==level-1) end
end
attrs.XP=0;local before=p.leaderstats.Cash.Value
near="PickaxeShop";Shop.BuyOrEquip(p,"Copper");assert(p.leaderstats.Cash.Value==before,"Level gate bypassed")
attrs.XP=Progression.XPForLevel(8)
local storedCopper=p.Warehouse.Copper.Value
p.Warehouse.Copper.Value=0
p.leaderstats.Cash.Value=450
p.Inventory.Clay.Value=Progression.Capacity(p)-Rules.BagUsed(p)
assert(Shop.BuyOrEquip(p,"Iron")=="You need 8 Copper in your bag or warehouse\nYou need 2k coins")
assert(p.leaderstats.Cash.Value==450 and not attrs.QuestBought_Iron,"A rejected pickaxe purchase cannot charge or advance a quest")
p.Inventory.Clay.Value=0;p.Warehouse.Copper.Value=storedCopper;p.leaderstats.Cash.Value=before;attrs.XP=0
assert(Economy.PurchaseMiner(p,"H1|E1|B1|F1"):find("Requires level"),"Miner level gate bypassed")
assert(not next(Config.Pickaxes.Copper.Costs) and Config.Pickaxes.Copper.RequiredLevel==4)
print("PASS per-hit XP independent of yield, rejection guards, level boundaries and server purchase gates")

Items.CanHit=function() return true end
local coal={GetAttribute=function(_,key) if key=="OreType" then return "Coal" end end,SetAttribute=function() end}
local normalTool=tool.GetAttribute
tool.GetAttribute=function() return "Snow" end
local snow=Config.Pickaxes.Snow
assert(snow.Strength==Config.Ores.Coal.Strength and snow.Durability==Config.Pickaxes.Iron.Durability)
assert(Shop.BuyOrEquip(p,"Snow")=="Unknown pickaxe.","The Santa gift cannot be bought")
local canMine,locked=actualCheck(p,coal)
assert(not canMine and locked=="You need to be level 12 to mine Coal.")
attrs.XP=Progression.XPForLevel(8)
assert(not actualCheck(p,coal),"Unlocking Iron does not unlock Coal")
attrs.XP=Progression.XPForLevel(Config.Ores.Coal.RequiredLevel)
Energy.Reset(p);Energy.SpendMining(p,99)
assert(not actualCheck(p,coal),"Snow cannot swing on one energy")
Energy.AddEnergy(p,1)
assert(actualCheck(p,coal),"Snow can mine coal at level 12 on exactly two energy")
tool.GetAttribute=normalTool
attrs.XP=0
local used,toolLock=actualCheck(p,wall)
assert(not used and toolLock=="You need to be level 63 to use the Titanium pickaxe.","A saved tool must obey its own level even on Clay")
attrs.XP=Progression.XPForLevel(Config.Pickaxes.Titanium.RequiredLevel)
Energy.Reset(p);Energy.SpendMining(p,91)
local allowed,reason=actualCheck(p,wall)
assert(not allowed and reason:find("energy"),"Ore mining allowed insufficient energy")
Energy.AddEnergy(p,1);assert(actualCheck(p,wall),"Exact pickaxe energy rejected")
Energy.SpendMining(p,10);assert(not actualCheck(p,wall),"Ore mining allowed zero energy")
local gates={};local map={Shortcuts=gates,FindFirstChild=function(_,id) return id=="Shortcuts" and gates end}
workspace.FindFirstChild=function() return map end
local marks={};p.Shortcuts={GetAttribute=function(_,id) return marks[id] end,SetAttribute=function(_,id,v) marks[id]=v end}
local strength=3
local gate={Name="Road1",Parent=gates,GetAttribute=function(_,id) if id=="RequiredStrength" then return strength end end}
local canBreak,reason=Shortcuts.Check(p,gate)
assert(not canBreak and reason:find("energy"),"Passage mining allowed zero energy")
Energy.Reset(p)
for _,id in Config.PickaxeOrder do
 local pick=Config.Pickaxes[id]
 strength=pick.Tier+1
 tool.GetAttribute=function() return id end
 if pick.RequiredLevel>1 then
  attrs.XP=Progression.XPForLevel(pick.RequiredLevel)-1
  local message,success=Shortcuts.Hit(p,gate)
  assert(not success and message=="You need to be level "..pick.RequiredLevel.." to break this wall." and not marks.Road1Hits)
 end
 attrs.XP=Progression.XPForLevel(pick.RequiredLevel)
 assert(Shortcuts.Check(p,gate),"The matching shop pickaxe must work at the wall's level")
end
strength=3
attrs.XP=Progression.XPForLevel(4)
tool.GetAttribute=normalTool
local _,lockedTool=Shortcuts.Check(p,gate)
assert(lockedTool==toolLock,"A low-tier wall must still enforce the equipped pickaxe's level")
tool.GetAttribute=function() return "Snow" end
strength=4
local _,snowLock=Shortcuts.Check(p,gate)
assert(snowLock=="You need to be level 8 to break this wall.")
attrs.XP=Progression.XPForLevel(8)
for i=1,Config.PassageHits-1 do local _,ok=Shortcuts.Hit(p,gate);assert(ok and not marks.Road1 and marks.Road1Hits==i) end
local _,cleared=Shortcuts.Hit(p,gate);assert(cleared and marks.Road1 and marks.Road1Hits==5)
assert(not Shortcuts.Check(p,gate),"Opened passage accepted another hit")
-- Exhaust the same real shared ledger used by the completed-hit method.
local remaining=Deposits.Remaining(wall)
tool.GetAttribute=normalTool
attrs.XP=Progression.XPForLevel(Config.Pickaxes.Titanium.RequiredLevel)
Deposits.Take(wall,remaining-2)
Mining.Cleanup(p);Mining.Check=function() return true end
p.Inventory.Clay.Value=0
local xpBefore=attrs.XP
local _,partial,received=Mining.Mine(p,wall)
assert(partial and received==2 and p.Inventory.Clay.Value==2 and attrs.XP==xpBefore+2,"Last deposit ores must cap the award while granting XP once")
Mining.Cleanup(p);local emptyMessage,emptySuccess=Mining.Mine(p,wall)
assert(not emptySuccess and emptyMessage=="There are no ores left at this deposit. Come back later" and attrs.XP==xpBefore+2,"Empty deposit cannot award ore or XP")
Mining.Check=actualCheck
local emptyAllowed,emptyReason=Mining.Check(p,wall)
assert(not emptyAllowed and emptyReason==emptyMessage,"Empty deposit must reject starting a cycle")
print("PASS real ore/passage energy gates and five-hit passage clearing")
else
 -- One upgrade stall sells every upgrade in UpgradeOrder.
 workspace={GetServerTimeNow=os.clock,FindFirstChild=function() return {FindFirstChild=function() return {} end} end}
 attrs.XP=Progression.XPForLevel(Config.MaxPlayerLevel)
 Shop.Near=function(_,name) return name==Config.UpgradeStall.Shop end
 p.leaderstats.Cash.Value=1e9
 assert(Shop.BuyUpgrade(p,"WarehouseCapacity")=="Unknown upgrade.","Only the stall's upgrades are sold")
 local before,rank=p.leaderstats.Cash.Value,attrs.BagCapacity or 0
 Shop.BuyUpgrade(p,"BagCapacity")
 assert(attrs.BagCapacity==rank+1 and p.leaderstats.Cash.Value<before,"Bag upgrade is sold at the upgrade stall")
 Shop.Near=function() return false end
 local cash=p.leaderstats.Cash.Value
 assert(Shop.BuyUpgrade(p,"Run")=="Visit "..Config.UpgradeStall.Text and p.leaderstats.Cash.Value==cash,"Upgrades need the stall")
 print("PASS single upgrade stall: stall-only purchase, unknown upgrades rejected, distance guard")
end
