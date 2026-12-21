local function signal()
 local s={Handlers={}}
 function s:Connect(fn)table.insert(self.Handlers,fn)end
 function s:Fire(...)for _,fn in self.Handlers do fn(...)end end
 return s
end
local Config={Products={DoubleFrame={Id=108},TeleportCrystal={Id=106,Crystals=1},TeleportCrystalPack={Id=107,Crystals=3},EnergyDrink={Id=101},PedlarEnergyDrink={Id=103},GoldChest={Id=102},SmallCoinChest={Id=104},LargeCoinChest={Id=105}},Passes={DoubleShelves={Id=201},DoubleXP={Id=202}},DrinkEnergy=100}
Config.Products.GemPile={Id=110,Gems=10}
for key,price in {EnergyDrink=50,PedlarEnergyDrink=25,DoubleFrame=100,SmallCoinChest=50,LargeCoinChest=200,GoldChest=100,TeleportCrystal=20,TeleportCrystalPack=40} do Config.Products[key].GemPrice=price end
Config.Passes.DoubleShelves.GemPrice=500
local p={UserId=42,Parent=true,Attributes={ProfileReady=true,EnergyDrinks=0,GoldCredit=0},leaderstats={Cash={Value=0}}}
function p:GetAttribute(k)return self.Attributes[k]end
function p:SetAttribute(k,v)self.Attributes[k]=v end
local celebrations={};local messages={};local prompts=0;local owned=false;local ownershipFail=false;local durable=true;local studio=false;local near=true
local Marketplace={PromptGamePassPurchaseFinished=signal(),PromptProductPurchaseFinished=signal(),
 UserOwnsGamePassAsync=function()if ownershipFail then error('network')end return owned end,
 PromptGamePassPurchase=function()prompts+=1 end,PromptProductPurchase=function()prompts+=1 end}
local Players={GetPlayerByUserId=function(_,id)return id==42 and p or nil end,GetPlayers=function()return {p}end,PlayerRemoving=signal()}
local RunService={Heartbeat=signal(),IsStudio=function()return studio end}
local game={ReplicatedStorage={Mining={Feedback={FireClient=function(_,_,text,cue,payload)table.insert(messages,text);if cue=="CoinPurchase" then table.insert(celebrations,payload) end end}}},GetService=function(_,name)return ({MarketplaceService=Marketplace,Players=Players,RunService=RunService})[name]end}
local Profiles={Saved=0,Receipts={},ReceiptQuestCounts={},IsDurable=function()return durable end}
local QuestRules={PedlarPurchase=function(player)player:SetAttribute('PedlarQuestPurchases',(player:GetAttribute('PedlarQuestPurchases') or 0)+1)end}
Profiles.CanPurchase=Profiles.IsDurable
-- Function assigned after declaration to close over the local Profiles table.
Profiles.Save=function()Profiles.Saved+=1;return true end
function Profiles.GrantPurchase(player,id,grant)
 if not durable or not player:GetAttribute('ProfileReady') then return false end
 if not Profiles.Receipts[id] then if not grant() then return false end;Profiles.Receipts[id]=true;Profiles.ReceiptQuestCounts[id]=player:GetAttribute('PedlarQuestPurchases') end
 return true
end
local Economy={SpendGems=function(player,amount)
 local balance=player:GetAttribute("Gems") or 0
 if balance<amount then return false,"Need gems" end
 player:SetAttribute("Gems",balance-amount);return true
end}
local GameConfig={Features={Consumables=true,Crops=false,PaidCoinTracking=false,CoinPacks=false},CashMax=1e12,MinersLevel=10,Bread={Price=20,RequiredLevel=3},Pickaxes={Emberfang={RequiredLevel=2,Name="Emberfang"}}}
Config.Products.Emberfang={Id=109,Pickaxe=true,GemPrice=10}
local pickaxes=0
local Items={Pickaxe=function(_,id)assert(id=="Emberfang");pickaxes+=1 end}
p.OwnedPickaxes={SetAttribute=function(_,id,owned)assert(id=="Emberfang" and owned) end}
local breadAccept=true
local Sprint={Drink=function()return false end,EatBread=function()return breadAccept end}
local Shop={Near=function()return near end,Give=function() end}
local Offers={ChestGold=function()return 5000 end,ShopChestGold=function(level,kind)return level*(kind=="SmallCoinChest" and 100 or 400)end}
local testLevel=1
local Progression={PlayerLevel=function()return testLevel end,MaxEnergy=function()return 1000 end}
local capacity=30;local equipped=true
Progression.Capacity=function()return capacity end
local Rules={BagUsed=function(player)return (player:GetAttribute('EnergyDrinks') or 0)+(player:GetAttribute('Bread') or 0)+(player:GetAttribute('TeleportCrystals') or 0) end}
local Drinks={Equipped=function()return equipped end,Sync=function() end,Deliver=function(player,limits)
 local pending=player:GetAttribute('PendingEnergyDrinks') or 0
 local moved=math.min(pending,limits and (limits.EnergyDrinks or 0) or pending,math.max(0,capacity-Rules.BagUsed(player)))
 player:SetAttribute('PendingEnergyDrinks',pending-moved);player:SetAttribute('EnergyDrinks',(player:GetAttribute('EnergyDrinks') or 0)+moved)
 local crystals=math.min(player:GetAttribute('PendingTeleportCrystals') or 0,limits and (limits.TeleportCrystals or 0) or math.huge,math.max(0,capacity-Rules.BagUsed(player)))
 player:SetAttribute('PendingTeleportCrystals',(player:GetAttribute('PendingTeleportCrystals') or 0)-crystals);player:SetAttribute('TeleportCrystals',(player:GetAttribute('TeleportCrystals') or 0)+crystals)
 return moved+crystals
end}
local Enum={ProductPurchaseDecision={NotProcessedYet='retry',PurchaseGranted='granted'}}
local loadWaits=0
local task={spawn=function(fn,...)fn(...)end,wait=function()loadWaits+=1;p:SetAttribute('ProfileReady',true)end}
local function run(Service)
 local removed=0;local cancelled=0
 Service.Start({Sold=function(_,id)if id then assert(id=='visit');removed+=1 end end,CancelPurchase=function()cancelled+=1 end})
 assert(Service.ProcessReceipt({ProductId=999,PlayerId=42,PurchaseId='unknown'})=='retry')
 assert(Service.ProcessReceipt({ProductId=101,PlayerId=99,PurchaseId='absent'})=='retry')
 durable=false;assert(Service.ProcessReceipt({ProductId=101,PlayerId=42,PurchaseId='drink'})=='retry' and p:GetAttribute('EnergyDrinks')==0)
 durable=true
 assert(Service.ProcessReceipt({ProductId=101,PlayerId=42,PurchaseId='drink'})=='granted' and p:GetAttribute('EnergyDrinks')==1)
 Service.ProcessReceipt({ProductId=101,PlayerId=42,PurchaseId='drink'});assert(p:GetAttribute('EnergyDrinks')==1)
 assert(Service.UseDrink(p):find('do not need') and p:GetAttribute('EnergyDrinks')==1,'Rejected drink is retained')
 assert(p:GetAttribute('ConsumedSequence')==nil,'Rejected drink has no animation')
 Sprint.Drink=function(_,amount)return amount==1000 end
 equipped=false;assert(Service.UseDrink(p):find('Equip') and p:GetAttribute('EnergyDrinks')==1,'Server rejects unequipped drink use');equipped=true
 Service.UseDrink(p);assert(p:GetAttribute('EnergyDrinks')==1 and Rules.DrinkCharges(p)==3)
 assert(p:GetAttribute('ConsumedSequence')==1 and p:GetAttribute('ConsumedKind')=='EnergyDrink','Accepted drink confirms its visual')
 for _,remaining in {2,1,0} do Service.UseDrink(p);assert(Rules.DrinkCharges(p)==remaining) end
 assert(p:GetAttribute('EnergyDrinks')==0,'Can expires after four full refills')
 p:SetAttribute('PendingGoldAmount',9000);p:SetAttribute('PendingGoldEncounter','visit');p:SetAttribute('PendingGoldProduct',102)
 p:SetAttribute('GoldOfferFloor',9000)
 assert(Service.ProcessReceipt({ProductId=102,PlayerId=42,PurchaseId='chest'})=='granted')
 assert(p.leaderstats.Cash.Value==9000 and removed==1 and not p:GetAttribute('PendingGoldAmount'))
 Service.ProcessReceipt({ProductId=102,PlayerId=42,PurchaseId='chest'});assert(removed==1 and p.leaderstats.Cash.Value==9000)
 p.leaderstats.Cash.Value=1e12
 Service.ProcessReceipt({ProductId=102,PlayerId=42,PurchaseId='overflow'})
 assert(p.leaderstats.Cash.Value==1e12 and p:GetAttribute('GoldCredit')==9000,'Paid cash overflow is saved credit, never lost')
 p.leaderstats.Cash.Value-=100;Service.RedeemGold(p);assert(p:GetAttribute('GoldCredit')==8900)
 p:SetAttribute("Gems",1000)
 near=false;Service.RequestShelves(p);assert(prompts==0 and p:GetAttribute("Gems")==1000)
 near=true;Service.RequestShelves(p);assert(prompts==0 and p:GetAttribute("GemShelvesOwned") and p:GetAttribute("Gems")==500)
 Service.Sync(p);assert(p:GetAttribute("DoubleShelvesOwned"),"Legacy sync retains gem entitlement")
 durable=false;assert(Service.RequestGemPack(p,"GemPile") and prompts==0)
 durable=true;Service.RequestGemPack(p,"GemPile");assert(prompts==1 and p:GetAttribute("Gems")==500)
 Marketplace.PromptProductPurchaseFinished:Fire(42,110,false)
 local gemReceipt={ProductId=110,PlayerId=42,PurchaseId="gem-pack"}
 assert(Service.ProcessReceipt(gemReceipt)=="granted" and Service.ProcessReceipt(gemReceipt)=="granted")
 assert(p:GetAttribute("Gems")==510,"Gem receipt credits the pack once")
 assert(Service.RequestGemPack(p,"EnergyDrink")==nil and prompts==1)
 p:SetAttribute("EnergyDrinks",1)
 Config.Products.EnergyDrink.Id=101;studio=false;p:SetAttribute('ProfileReady',false)
 assert(Service.ProcessReceipt({ProductId=101,PlayerId=42,PurchaseId='early-join'})=='granted' and loadWaits==1,'Join receipts wait for profile loading instead of becoming stranded')
 capacity=Rules.BagUsed(p)
 local ok=Service.BuyWithGems(p,'EnergyDrink');assert(not ok,'Full bags cannot open a drink purchase')
 local carried=Rules.BagUsed(p)
 assert(Service.ProcessReceipt({ProductId=101,PlayerId=42,PurchaseId='filled-after-prompt'})=='granted')
 assert(Rules.BagUsed(p)==carried and p:GetAttribute('PendingEnergyDrinks')==1,'Paid receipt keeps undelivered drink without overfilling bag')
 capacity+=1;Drinks.Deliver(p)
 assert(Rules.BagUsed(p)==carried+1 and p:GetAttribute('PendingEnergyDrinks')==0)
 testLevel=2;p.leaderstats.Cash.Value=100
 assert(Service.RequestBread(p,false):find("level") and p.leaderstats.Cash.Value==100)
 testLevel=3;near=false;Service.RequestBread(p,false);assert(p.leaderstats.Cash.Value==100)
 capacity=100;near=true;Service.RequestBread(p,false);assert(p.leaderstats.Cash.Value==80 and p:GetAttribute("Bread")==1 and not p:GetAttribute('PedlarQuestPurchases'),'Ordinary shop does not count')
 breadAccept=false;p:SetAttribute("CakeUntil",os.time()+60)
 local breadMessage=Service.UseBread(p)
 assert(breadMessage:find("Cake is already helping") and breadMessage:find("bread"),"Bread rejection identifies the active cake boost")
 p:SetAttribute("CakeUntil",0);Service.UseBread(p);assert(p:GetAttribute("Bread")==1,"Rejected stacking retains loaf")
 assert(p:GetAttribute('BreadTipTriggered')~=true and p:GetAttribute('ConsumedSequence')==4,'Rejected bread has no tip or visual')
 breadAccept=true;Service.UseBread(p);assert(p:GetAttribute("Bread")==0);Service.RequestBread(p,true);assert(p.leaderstats.Cash.Value==70 and p:GetAttribute("Bread")==1,"Pedlar bread is half price");capacity=Rules.BagUsed(p);Service.RequestBread(p,true);assert(p.leaderstats.Cash.Value==70,"Full bag cannot charge");capacity=100
 assert(p:GetAttribute('PedlarQuestPurchases')==1,'Successful pedlar bread only; failed full-bag purchase excluded')
 capacity=100;local count=p:GetAttribute('EnergyDrinks')
 Service.ProcessReceipt({ProductId=103,PlayerId=42,PurchaseId='pedlar-drink'})
 Service.ProcessReceipt({ProductId=103,PlayerId=42,PurchaseId='pedlar-drink'})
 assert(p:GetAttribute('EnergyDrinks')==count+1,"Discounted drink receipt grants exactly once")
 assert(p:GetAttribute('PedlarQuestPurchases')==2,'Pedlar receipt advances once, replay does not count')
 assert(Profiles.ReceiptQuestCounts['pedlar-drink']==2,'Quest progress must be inside the durable receipt snapshot')
 assert(p:GetAttribute('BreadTipTriggered')==true and p:GetAttribute('ConsumedSequence')==5 and p:GetAttribute('ConsumedKind')=='Bread','Accepted bread triggers first-use tip and visual')
 p:SetAttribute("GoldCredit",0)
 local before=p.leaderstats.Cash.Value;local dwarfRemoved=removed
 p:SetAttribute('PendingGoldAmount',12345);p:SetAttribute('PendingGoldProduct',102)
 local fxBefore=#celebrations;local soundBefore=p:GetAttribute('PurchaseSoundSequence') or 0
 assert(Service.ProcessReceipt({ProductId=104,PlayerId=42,PurchaseId='external-small'})=='granted')
 Service.ProcessReceipt({ProductId=104,PlayerId=42,PurchaseId='external-small'})
 assert(p.leaderstats.Cash.Value==before+300 and removed==dwarfRemoved and p:GetAttribute('PendingGoldAmount')==12345,'External shop receipt grants once and leaves dwarf alone')
 assert(#celebrations==fxBefore+1 and celebrations[#celebrations].Amount==300 and celebrations[#celebrations].Before==before and celebrations[#celebrations].After==before+300,"Coin receipt sends exact authoritative animation once")
 assert(p:GetAttribute('PurchaseSoundSequence')==soundBefore+1,"Duplicate receipts must not replay the purchase chime")
 before=p.leaderstats.Cash.Value
 assert(Service.ProcessReceipt({ProductId=105,PlayerId=42,PurchaseId='external-large'})=='granted' and p.leaderstats.Cash.Value==before+1200)
 p:SetAttribute('SmallCoinChestOfferFloor',900);before=p.leaderstats.Cash.Value
 Service.ProcessReceipt({ProductId=104,PlayerId=42,PurchaseId='delayed-small'})
 assert(p.leaderstats.Cash.Value==before+900,'Delayed chest honours its quoted floor')
 local promptBefore=prompts;near=false;Service.RequestCoinChest(p,'SmallCoinChest');assert(prompts==promptBefore,'HUD chest spends gems without prompting')
 Marketplace.PromptProductPurchaseFinished:Fire(42,104,false);promptBefore=prompts
 near=true;ownershipFail=false;owned=false;p:SetAttribute('DoubleXPOwned',false)

 owned=true;Service.Sync(p);assert(p:GetAttribute('DoubleXPOwned'),'Roblox ownership verifies XP pass')
 ownershipFail=true;Service.Sync(p);assert(p:GetAttribute('DoubleXPOwned'),'Failed ownership lookup preserves XP pass')
 local beforePickaxePrompt=prompts
 testLevel=1;assert(Service.RequestPickaxe(p,"Emberfang"):find("level 2"))
 testLevel=2;near=false;assert(Service.RequestPickaxe(p,"Emberfang"):find("Visit"))
 near=true;assert(prompts==beforePickaxePrompt)
 Marketplace.PromptProductPurchaseFinished:Fire(42,104,false)
 Service.RequestPickaxe(p,"Emberfang")
 assert(prompts==beforePickaxePrompt and pickaxes==1)
 capacity=Rules.BagUsed(p)
 local receipt={ProductId=109,PlayerId=42,PurchaseId="special-full"}
 assert(Service.ProcessReceipt(receipt)=="granted" and Service.ProcessReceipt(receipt)=="granted")
 assert(pickaxes==1 and p:GetAttribute("PendingPickaxe_Emberfang")==1)
 assert(Service.RequestPickaxe(p,"Emberfang"):find("bag space"))
 capacity=100;Service.RequestPickaxe(p,"Emberfang")
 assert(pickaxes==2 and p:GetAttribute("PendingPickaxe_Emberfang")==0 and prompts==beforePickaxePrompt)
 receipt.PurchaseId="special-direct"
 assert(Service.ProcessReceipt(receipt)=="granted" and pickaxes==3)
 print("PASS special pickaxe prompt gates, paid overflow, collection and receipt replay")
 capacity=100;p:SetAttribute('TeleportCrystals',0);p:SetAttribute('PendingTeleportCrystals',0)
 local gold=p.leaderstats.Cash.Value;local visits=removed
 assert(Service.ProcessReceipt({ProductId=106,PlayerId=42,PurchaseId='crystal-single'})=='granted')
 Service.ProcessReceipt({ProductId=106,PlayerId=42,PurchaseId='crystal-single'})
 assert(p:GetAttribute('TeleportCrystals')==1,'Single external crystal receipt grants once')
 capacity=Rules.BagUsed(p)
 assert(Service.ProcessReceipt({ProductId=107,PlayerId=42,PurchaseId='crystal-pack'})=='granted')
 Service.ProcessReceipt({ProductId=107,PlayerId=42,PurchaseId='crystal-pack'})
 assert(p:GetAttribute('TeleportCrystals')==1 and p:GetAttribute('PendingTeleportCrystals')==3,'Full bag saves paid crystal pack without overflow or duplication')
 capacity+=2;Drinks.Deliver(p);assert(p:GetAttribute('TeleportCrystals')==3 and p:GetAttribute('PendingTeleportCrystals')==1)
 assert(p.leaderstats.Cash.Value==gold and removed==visits,'Crystal purchases never award coins or consume dwarf offer')
 local oldPrompts=prompts;Service.RequestOrb(p,'TeleportCrystal');assert(prompts==oldPrompts,'Full bag cannot open shortcut orb purchase')
 capacity=100;local oldOrbs=p:GetAttribute('TeleportCrystals')
 local gemsBefore=p:GetAttribute("Gems")
 Service.RequestOrb(p,'TeleportCrystal')
 assert(prompts==oldPrompts and p:GetAttribute('TeleportCrystals')==oldOrbs+1 and p:GetAttribute("Gems")==gemsBefore-20)
 oldOrbs+=1
 capacity=Rules.BagUsed(p)+1;local pendingBefore=p:GetAttribute('PendingTeleportCrystals')
 assert(Service.ProcessReceipt({ProductId=107,PlayerId=42,PurchaseId='shortcut-pack'})=='granted')
 assert(p:GetAttribute('TeleportCrystals')==oldOrbs+1 and p:GetAttribute('PendingTeleportCrystals')==pendingBefore+2,'Pack immediately fills available space and saves the remainder')
 Service.ProcessReceipt({ProductId=107,PlayerId=42,PurchaseId='shortcut-pack'})
 assert(p:GetAttribute('TeleportCrystals')==oldOrbs+1 and p:GetAttribute('PendingTeleportCrystals')==pendingBefore+2,'Shortcut purchase retry cannot duplicate orbs')
 p:SetAttribute("PendingTeleportCrystals",3);local before=p:GetAttribute("TeleportCrystals");capacity=100
 near=false;Service.CollectSupply(p,"TeleportCrystals");assert(p:GetAttribute("TeleportCrystals")==before,"Remote pickup must require the shop")
 near=true;Service.CollectSupply(p,"Invalid");assert(p:GetAttribute("TeleportCrystals")==before)
 Service.CollectSupply(p,"TeleportCrystals");assert(p:GetAttribute("TeleportCrystals")==before+1 and p:GetAttribute("PendingTeleportCrystals")==2,"One click collects exactly one")
 capacity=Rules.BagUsed(p);Service.CollectSupply(p,"TeleportCrystals");assert(p:GetAttribute("PendingTeleportCrystals")==2,"Full bag cannot collect")
 p:SetAttribute("ProfileReady",false);capacity=100;Service.CollectSupply(p,"TeleportCrystals");assert(p:GetAttribute("PendingTeleportCrystals")==2)
 p:SetAttribute("ProfileReady",true)
 local framePrompts=prompts;testLevel=9;near=true
 Service.RequestDoubleFrame(p);assert(prompts==framePrompts,'Double frame level gate')
 testLevel=10;near=false;Service.RequestDoubleFrame(p);assert(prompts==framePrompts,'Double frame shop gate')
 near=true;Service.RequestDoubleFrame(p);assert(prompts==framePrompts and p:GetAttribute('DoubleFrames')==1,'Gem purchase awards one frame')
 local cashBefore=p.leaderstats.Cash.Value;capacity=Rules.BagUsed(p)
 assert(Service.ProcessReceipt({ProductId=108,PlayerId=42,PurchaseId='double-frame'})=='granted')
 assert(p:GetAttribute('DoubleFrames')==2 and p.leaderstats.Cash.Value==cashBefore,'Frame receipt must save a frame, even with full bag, without gold')
 Service.ProcessReceipt({ProductId=108,PlayerId=42,PurchaseId='double-frame'});assert(p:GetAttribute('DoubleFrames')==2,'Duplicate frame receipt')
 print('PASS paid frame shop/level gate, prompt/cancel silence, receipt-only credit, full-bag delivery and deduplication')
 print('PASS shop pickup range, identity, full-bag/profile guards and one-item collection')
 print('PASS public crystal receipts, count, retry, capacity-safe pending delivery and shop isolation')
 print('PASS external shop chest receipts, exact-once grants, dwarf isolation, saved offer floor and XP ownership guards')
 print('PASS bread level/range/cash/stack guards, confirmed consumption visuals and discounted drink receipts')
 print('PASS product receipt validation, single grants, retained consumables, quoted gold, overflow credit, passes and cancellation')

 GameConfig.Features.Energy=true
 GameConfig.EnergyFudge={GemPrice=20,Restore=50}
 p.leaderstats.Cash.Value=1100
 p:SetAttribute("Gems",45)
 assert(not Service.RequestEnergyFudge(p),"Feature-disabled worlds cannot sell fudge")
 GameConfig.Features.EnergyFudge=true
 near=false;Service.RequestEnergyFudge(p)
 near=true;capacity=Rules.BagUsed(p);Service.RequestEnergyFudge(p)
 assert(p:GetAttribute("Gems")==45 and not p:GetAttribute("EnergyFudge"),"Range and Bag checks precede charging")
 capacity=100
 Service.RequestEnergyFudge(p);Service.RequestEnergyFudge(p);Service.RequestEnergyFudge(p)
 assert(p:GetAttribute("EnergyFudge")==2 and p:GetAttribute("Gems")==5 and p.leaderstats.Cash.Value==1100,"One sweet per paid Gem purchase")
 Sprint.Drink=function(player,amount)
  local before=player:GetAttribute("Energy")
  assert(amount==50,"Server uses the configured energy refill")
  if before==100 then return false end
  player:SetAttribute("Energy",math.min(100,before+amount))
  return true
 end
 p:SetAttribute("Energy",30)
 equipped=false;Service.UseEnergyFudge(p);equipped=true
 assert(p:GetAttribute("Energy")==30 and p:GetAttribute("EnergyFudge")==2,"Unequipped sweets are retained")
 assert(Service.UseEnergyFudge(p)=="+50 energy")
 assert(p:GetAttribute("Energy")==80 and p:GetAttribute("EnergyFudge")==1)
 p:SetAttribute("Energy",100);Service.UseEnergyFudge(p)
 assert(p:GetAttribute("EnergyFudge")==1,"Full energy retains the sweet")
 p:SetAttribute("Energy",85);assert(Service.UseEnergyFudge(p)=="+15 energy")
 assert(p:GetAttribute("Energy")==100 and p:GetAttribute("EnergyFudge")==0 and p:GetAttribute("ConsumedKind")=="EnergyFudge")
 print("PASS Energy Fudge price, range, capacity, instant refill, cap, single use, and confirmation")
end
