local function donor(level)
 local p=player();p:SetAttribute('XP',Progression.XPForLevel(level));p:SetAttribute('ProfileReady',true)
 return p
end
local p=donor(Config.MaxPlayerLevel);local low=donor(1)
assert(Service.RemoveOne(p,'Industrialdiamond')==nil and Service.RemoveOne(p,'PendingBread')==nil)
p:SetAttribute('Bread',2);local bread=Service.RemoveOne(p,'Bread');assert(p:GetAttribute('Bread')==1)
-- Only checkable where bread has a level requirement.
if Config.Bread.RequiredLevel>1 then assert(not Service.GiveOne(low,bread) and not low:GetAttribute('Bread'),'Bread level bypass') end
assert(Service.GiveOne(p,bread) and p:GetAttribute('Bread')==2)
Items.Pickaxe(p,'Industrialdiamond',17,'worn')
local pick=Service.RemoveOne(p,'Pickaxe:Industrialdiamond');assert(pick.Durability==17 and Rules.PickaxeStack(p,'Industrialdiamond').Count==0)
assert(not Service.GiveOne(low,pick),'Pickaxe level bypass')
assert(Service.GiveOne(p,pick) and Rules.PickaxeStack(p,'Industrialdiamond').Total==17)
Items.Miner(p,'H1|E1|B1|F2','paid',31,{Head=100,Engine=200,Basket=300,Frame=0})
local miner=Service.RemoveOne(p,'Miner:paid');assert(miner.HeadDurability==31 and miner.PaidParts.Basket==300)
assert(not Service.GiveOne(low,miner),'Miner level bypass')
assert(Service.GiveOne(p,miner));local restored=p.Miners:GetChildren()[1]
assert(restored:GetAttribute('HeadDurability')==31 and restored:GetAttribute('PaidBasket')==300)
p:SetAttribute('Torches',2);p:SetAttribute('TorchWear','71.25');p:SetAttribute('TorchBurnUntil',150)
local torch=Service.RemoveOne(p,'Torches');assert(torch.Seconds==50)
assert(Service.GiveOne(p,torch));local count,wear=Rules.TorchRead(p);assert(count==2 and wear[1]==50)
p:SetAttribute('TeleportCrystals',3);p:SetAttribute('TeleportOrbOneCharge',1);p:SetAttribute('TeleportOrbTwoCharges',1)
for expected=1,3 do local orb=Service.RemoveOne(p,'TeleportCrystals');assert(orb.Charges==expected);assert(Service.GiveOne(low,orb)) end
assert(low:GetAttribute('TeleportCrystals')==3 and low:GetAttribute('TeleportOrbOneCharge')==1 and low:GetAttribute('TeleportOrbTwoCharges')==1)
p:SetAttribute('SpannerUses',17);local wrench=Service.RemoveOne(p,'SpannerUses');assert(wrench.Uses==7 and p:GetAttribute('SpannerUses')==10)
assert(not Service.GiveOne(low,wrench),'Wrench level bypass')
p:SetAttribute('SpiderLegs',2);assert(Service.GiveOne(low,Service.RemoveOne(p,'SpiderLegs')) and low:GetAttribute('SpiderLegs')==1)
p:SetAttribute('Snowballs',2)
local snowball=Service.RemoveOne(p,'Snowballs');assert(snowball and p:GetAttribute('Snowballs')==1)
assert(Service.GiveOne(low,snowball) and low:GetAttribute('Snowballs')==1)
-- Use actual service records, with only physical proximity substituted.
local near=true;local currentBin='BinLeft';Service.Near=function()return near and currentBin end
local _,moved,deposited=Service.Transfer(p,'Deposit','Bread',1,100);assert(moved and deposited==1 and p:GetAttribute('Bread')==1)
if Config.Bread.RequiredLevel>1 then local before=low:GetAttribute('Bread');assert(not select(2,Service.Transfer(low,'Take','1',1,101)) and low:GetAttribute('Bread')==before) end
local _,taken,depositCount=Service.Transfer(p,'Take','1',1,101);assert(taken and depositCount==0)
assert(not select(2,Service.Transfer(p,'Take','1',1,101)),'Duplicate claim')
assert(select(2,Service.Transfer(p,'Deposit','Bread',1,200)))
assert(not select(2,Service.Transfer(p,'Take','2',1,2000)),'Exact expiry boundary')
local n=p:GetAttribute('Bread');near=false
assert(not select(2,Service.Transfer(p,'Deposit','Bread',1,2001)) and p:GetAttribute('Bread')==n,'Remote deposit')
near=true
for _,amount in {0,-1,.5,math.huge,0/0,1e9+1,'1'} do assert(not select(2,Service.Transfer(p,'Deposit','Bread',amount,2002))) end
assert(Service.RemoveOne(p,'OwnedPickaxes')==nil)
-- Spider legs fill the bag in every game; bread takes no space where Consumables is off.
local full=donor(100);full:SetAttribute('SpiderLegs',Progression.Capacity(full))
assert(not Service.GiveOne(full,{Kind='Torches',Seconds=17}),'Full bag overfilled')
assert(not Service.GiveOne(full,{Kind='Snowballs'}) and not full:GetAttribute('Snowballs'),'Full bag accepted a snowball')
full:SetAttribute('SpiderLegs',Progression.Capacity(full)-1);full:SetAttribute('SpannerUses',9)
local uses={Kind='SpannerUses',Uses=7,ExpiresAt=900}
local taken,_,partial=Service.GiveOne(full,uses)
assert(not taken and partial and uses.Uses==6 and uses.ExpiresAt==900 and full:GetAttribute('SpannerUses')==10,'Partial wrench lost uses or reset expiry')
local merge=donor(100);merge:SetAttribute('SpiderLegs',Progression.Capacity(merge)-1);Items.Pickaxe(merge,'Wooden',30)
assert(Service.GiveOne(merge,{Kind='Pickaxe',Type='Wooden',Durability=20}) and Rules.BagUsed(merge)==Progression.Capacity(merge) and Rules.PickaxeStack(merge,'Wooden').Total==50,'Full bag partial pickaxe merge')
local fresh=donor(3);fresh:SetAttribute('Bread',2)
assert(select(2,Service.Transfer(fresh,'Deposit','Bread',1,3000)))
assert(select(2,Service.Transfer(fresh,'Deposit','Bread',1,3500)))
assert(not select(2,Service.Transfer(fresh,'Take','3',1,4800)),'Older deposit expiry was refreshed')
assert(select(2,Service.Transfer(fresh,'Take','4',1,4800)),'Newer deposit expired early')
print('PASS shared bin: all carried item types, wear/charges/payments, ore/pending rejection, level gates, range guard, exact expiry and duplicate claims')

local separate=donor(3);separate:SetAttribute('Bread',2)
currentBin='BinLeft';assert(select(2,Service.Transfer(separate,'Deposit','Bread',1,5000)))
currentBin='BinRight';assert(not select(2,Service.Transfer(separate,'Take','5',1,5001)),'Right bin stole left-bin item')
assert(select(2,Service.Transfer(separate,'Deposit','Bread',1,5001)))
currentBin='BinLeft';assert(not select(2,Service.Transfer(separate,'Take','6',1,5002)),'Left bin stole right-bin item')
assert(select(2,Service.Transfer(separate,'Take','5',1,5002)))
currentBin='BinRight';assert(select(2,Service.Transfer(separate,'Take','6',1,5002)))
assert(separate:GetAttribute('Bread')==2)
print('PASS independent bins: each deposit stays in its bin, opposite-bin claims rejected, both contents retained')

p:SetAttribute('EnergyDrinks',4);Rules.DrinkWrite(p,{1,1,1})
for expected=1,4 do local drink=Service.RemoveOne(p,'EnergyDrinks');assert(drink.Charges==expected);assert(Service.GiveOne(low,drink)) end
assert(low:GetAttribute('EnergyDrinks')==4 and low:GetAttribute('DrinkOneUse')==1 and low:GetAttribute('DrinkTwoUses')==1 and low:GetAttribute('DrinkThreeUses')==1,'Bin transfers preserve each can wear')
print('PASS bin transfers conserve every remaining drink use')

if Config.Features.Consumables then
local cocoaDonor=donor(3)
local cocoaReceiver=donor(3)
cocoaDonor:SetAttribute('HotChocolates',2)
cocoaDonor:SetAttribute('CocoaOneSip',1)
assert(Rules.BagUsed(cocoaDonor)==2)
for expected=1,2 do
 local cup=Service.RemoveOne(cocoaDonor,'HotChocolates')
 assert(cup.Charges==expected and Service.GiveOne(cocoaReceiver,cup))
end
assert(Rules.CocoaSips(cocoaDonor)==0 and Rules.BagUsed(cocoaDonor)==0)
assert(cocoaReceiver:GetAttribute('HotChocolates')==2 and Rules.CocoaSips(cocoaReceiver)==1)
print('PASS bin transfers preserve full and half-finished cups and Bag space')
else print("SKIP hot chocolate bag space through bins (Consumables is off)") end

local torchDonor=donor(100);local torchReceiver=donor(100)
torchDonor:SetAttribute('Torches',11);torchDonor:SetAttribute('TorchWear','71.25')
local _,torchMoved,torchDeposited=Service.Transfer(torchDonor,'Deposit','Torches',10,6000)
assert(torchMoved and torchDeposited==10)
assert(select(2,Service.Transfer(torchDonor,'Deposit','Torches',1,6000.5)))
local expiry=6000+Bin.Lifetime
local torchRows={{Key='7',Bin=currentBin,ExpiresAt=expiry,Kind='Torches',Seconds=71.25}}
for i=8,16 do table.insert(torchRows,{Key=tostring(i),Bin=currentBin,ExpiresAt=expiry,Kind='Torches',Seconds=Config.Torch.Seconds}) end
table.insert(torchRows,{Key='17',Bin=currentBin,ExpiresAt=expiry+.5,Kind='Torches',Seconds=Config.Torch.Seconds})
local stacks=Bin.Stacks(torchRows)
assert(#stacks==3 and stacks[1].Count==1 and stacks[2].Count==9 and stacks[3].Count==1)
assert(select(2,Service.Transfer(torchReceiver,'Take','8',3,6001)))
assert(not select(2,Service.Transfer(torchReceiver,'Take','8',3,6001)),'Duplicate pile claim')
assert(select(2,Service.Transfer(torchReceiver,'Take','11',10,6001)))
assert(torchReceiver:GetAttribute('Torches')==9,'Bulk withdrawal crossed wear or expiry')
assert(select(2,Service.Transfer(torchReceiver,'Take','7',1,6001)))
local torchCount,torchWear=Rules.TorchRead(torchReceiver)
assert(torchCount==10 and torchWear[1]==71.25,'Worn torch changed condition')
assert(select(2,Service.Transfer(torchReceiver,'Take','17',1,expiry)))
torchDonor:SetAttribute('Torches',2)
local _,partial,actual=Service.Transfer(torchDonor,'Deposit','Torches',10,expiry+1)
assert(partial and actual==2,'Counts only the items the bin accepted')
print('PASS bin piles: identical torches grouped, wear and separate expiry preserved, bulk and replay guarded')
