local player=game.Players.LocalPlayer
local mining=game.ReplicatedStorage:WaitForChild("Mining")
if require(game.ReplicatedStorage:WaitForChild("Mining"):WaitForChild("Config")).FarmMode then return end
local TutorialCard=require(mining.TutorialCard)
local dailyEnabled=require(mining:WaitForChild("HudOptions")).FiveMinuteGift
local dismiss
local view=TutorialCard.Create(player:WaitForChild("PlayerGui"),"Welcome",function()dismiss()end,"Try not to die — you'll lose everything in your bag.")
local gui,card,title,message,warning=view.Gui,view.Card,view.Title,view.Message,view.Warning
local introduction={"WELCOME TO MINING VALLEY","Follow the tutorial's glowing arrows to get your first pickaxe. The checklist in the top left shows your next step.\nComplete the tutorial for a special prize"}
local energyDismissed=false
local energyShowing=false
local sideShowing
local sideDismissed={}
local breadTipAfter=0
local menuTips={RubbishBin="SharedBin",Workshop="Miners",MinerBuilt="Miners",MinerPlaced="Spot",MinerCare="Spot",Spanner="Miners",Warehouse="Warehouse",Temple="Temple",Bag="Inventory"}
local sideTips={
 {"MinerBuilt","YOUR FIRST MINER!","Your new miner is in your bag! To place it, walk up to a miner slot on the floor, then press F or tap Miners and select your miner. Try it out at the side of the shop."},
 {"RubbishBin","RUBBISH BIN","Put items in the rubbish bin you no longer want, they will disappear eventually. Maybe someone else might want it too... One man's trash is another man's gold!"},
 {"BenchBrowse","BROWSE WHILE YOU REST","While sitting on a bench, click or tap the shops around the main square or the leaderboard to use them without getting up. You can buy pickaxes and items, sell ores, use the warehouse and check the leaderboard while your energy recovers."},
 {"Minecart","YOUR NEW MINECART","Press E or tap Push cart. Move forward to push, sideways to steer and back to reverse. Use Jump or tap Let go to release. Walk near your cart to load ores from your bag. Buy Ore drop-off from Warehouse Upgrades to unload your cart there."},
 {"Leaderboard","CLIMB THE LEADERBOARD","Mine ores, sell them and save your coins to climb the leaderboard! The three richest miners on this server earn crowns, faster walking and running, and more energy."},
 {"Crown","YOU EARNED A CROWN!","You are in this server’s top three! Gold gives +50% speed, max energy and energy recovery. Silver gives +30% and bronze +10%. Keep your place to keep your perks."},
 {"Pedlar","MEET THE TRAVELLING PEDLAR","Pip visits the village from time to time with cheaper supplies. Browse his offers while he is here. Bread helps you recover energy, drinks restore it, and torches light your way."},
 {"Spanner","REPAIRING YOUR MINERS","Your wrench has 10 uses. Equip it from your toolbelt, then click or press E near your miner (tap Repair on phones). Repair needs one wrench use and ores from your bag or warehouse. You can also repair from the pad menu."},
 {"Workshop","BUILD YOUR FIRST MINER","Miners unlock at level 10. Choose New miner, then click its parts to select a head, engine and basket. Better heads mine harder ores, engines mine faster, and baskets hold more ore. Check the full cost before building."},
 {"MinerPlaced","YOUR FIRST PLACED MINER!","Walk close to collect your miner's ore into free bag space. A full basket pauses mining. Miners work only while you are playing and earn ore, not XP; keep mining by hand to level up."},
 {"MinerCare","KEEP YOUR MINER WORKING","A worn-out drill stops your miner. Buy a wrench at the workshop, then equip it and use it near your miner to repair it. Each repair needs one wrench use and some ores."},
 {"Warehouse","USING YOUR WAREHOUSE","Store ores safely here. Select an ore in either grid, then use the slider to move it between your bag and warehouse. Deposit All moves what fits. At the ore shop, choose Sell from Warehouse to sell stored ores directly."},
 {"Temple","UPGRADES AT THE TEMPLE","Spend coins and ores here to improve your mining, running and energy. After buying Auto-run or Auto-mine, turn it on in Settings. Locked cards show the level you need."},
 {"Bag","MAKE THE TOOLBELT YOURS","Drag items from your bag to the toolbelt. Drag a shortcut to move it, or drag it out to remove it. Tap a slot or press 1-9 or 0 to equip. Press B to open or close your bag."},
 {"Daily","YOUR FIRST FIVE MINUTES!","Well done on your first five minutes of play! Come back every day for five minutes to earn prizes!"},
 {"Bread","YOUR FIRST BREAD!","Well done, you just bought your first bread! Eating it doubles your energy recovery. Why not eat and sit at the same time for super recovery!"},
 {"Deposit","ORES DEPOSITED!","Walking over the drop-off point automatically puts your ores in the warehouse. Head to the ore shop to sell from your bag or directly from the warehouse."},
 {"Break","PICKAXE WORN OUT","Your trusty pickaxe has mined its last ore! Head to the pickaxe shop to buy a new one and get back to your mining empire."},
}
local dismissed=-1
local displayed=0
local function update()
 if not player:GetAttribute("ProfileReady") then dismissed=-1;energyDismissed=false;sideDismissed={} end
 local step=player:GetAttribute("TutorialStep") or 0
 local entry=step==0 and introduction or nil
 local menu=player:GetAttribute("LocalMenuMode")
 local shop=player:GetAttribute("LocalShopActive")==true
 local merchant=player:GetAttribute("LocalMerchantActive")==true
 local pedlar=merchant and player:GetAttribute("LocalMerchantKind")=="Pedlar"
 local main=not merchant and not shop and entry~=nil and (player:GetAttribute("TutorialSeenStep") or -1)<step and dismissed~=step
 if dailyEnabled and player:GetAttribute("DailyTipTriggered")==true and player:GetAttribute("DailyTipSeen")~=true and not sideDismissed.Daily then main=false end
 energyShowing=not merchant and not shop and not main and (player:GetAttribute("EnergyChecklistStep") or 0)==0 and player:GetAttribute("EnergyTipTriggered")==true and player:GetAttribute("EnergyTipSeen")~=true and not energyDismissed
 if dailyEnabled and player:GetAttribute("DailyTipTriggered")==true and player:GetAttribute("DailyTipSeen")~=true and not sideDismissed.Daily then energyShowing=false end
 sideShowing=nil
 if not main and not energyShowing then
  for _,tip in sideTips do
   if (tip[1]~="Daily" or dailyEnabled) and player:GetAttribute(tip[1].."TipTriggered")==true and player:GetAttribute(tip[1].."TipSeen")~=true and not sideDismissed[tip[1]] and (not player:GetAttribute("LocalDailyActive") or tip[1]=="Daily") and (not merchant or tip[1]=="Pedlar") and (tip[1]~="Pedlar" or pedlar) and (not shop or menuTips[tip[1]]==menu or tip[1]=="Pedlar" and pedlar) and (tip[1]~="Bread" or os.clock()>=breadTipAfter) then sideShowing=tip;break end
  end
 end
 gui.Enabled=player:GetAttribute("ProfileReady")==true and (main or energyShowing or sideShowing~=nil) and (not shop or (sideShowing~=nil and (menuTips[sideShowing[1]]==menu or sideShowing[1]=="Pedlar" and pedlar))) and (not player:GetAttribute("LocalDailyActive") or (sideShowing~=nil and sideShowing[1]=="Daily")) and (not merchant or sideShowing~=nil and sideShowing[1]=="Pedlar" and pedlar) and not player:GetAttribute("LocalGiftActive") and not player:GetAttribute("LocalSettingsActive") and not player:GetAttribute("LocalLevelActive")
 player:SetAttribute("LocalTutorialActive",gui.Enabled)
 warning.Visible=main and step==0
 message.Size=UDim2.new(1,-48,0,warning.Visible and (card.Size.Y.Offset<250 and 80 or 90) or (card.Size.Y.Offset<250 and 118 or 138))
 message.TextSize=sideShowing and sideShowing[1]=="Minecart" and (card.Size.Y.Offset<250 and 14 or 16) or (card.Size.Y.Offset<250 and 16 or 18)
 if energyShowing then title.Text="RUNNING LOW ON ENERGY";message.Text="Mining and running use energy. It recovers over time — finding somewhere to sit in the village might help you recover quicker."
 elseif sideShowing then title.Text=sideShowing[2];message.Text=sideShowing[3]
 elseif entry then displayed=step;title.Text=entry[1];message.Text=entry[2] end
end
dismiss=function()
 if energyShowing then energyDismissed=true;mining.GameRequest:FireServer("EnergyTipSeen")
 elseif sideShowing then sideDismissed[sideShowing[1]]=true;mining.GameRequest:FireServer("SideTipSeen",sideShowing[1])
 else dismissed=displayed;mining.GameRequest:FireServer("TutorialSeen",displayed) end
 gui.Enabled=false;task.defer(update)
end
view.BindLayout(update)
for _,tip in sideTips do for _,suffix in {"TipTriggered","TipSeen"} do player:GetAttributeChangedSignal(tip[1]..suffix):Connect(function()
 if tip[1]=="Bread" and suffix=="TipTriggered" and player:GetAttribute("BreadTipTriggered") then breadTipAfter=os.clock()+1.5;task.delay(1.5,update) end
 update()
end) end end
for _,name in {"EnergyChecklistStep","EnergyTipTriggered","EnergyTipSeen","LocalMerchantActive","LocalMerchantKind","LocalGiftActive","LocalLevelActive","LocalSettingsActive","LocalMenuMode","LocalDailyActive"} do player:GetAttributeChangedSignal(name):Connect(update) end
player:GetAttributeChangedSignal("TutorialStep"):Connect(update)
player:GetAttributeChangedSignal("TutorialSeenStep"):Connect(update)
player:GetAttributeChangedSignal("LocalShopActive"):Connect(update)
player:GetAttributeChangedSignal("ProfileReady"):Connect(update)
player:GetAttributeChangedSignal("GameplayResetVersion"):Connect(function()
 dismissed=-1;energyDismissed=false;sideDismissed={};sideShowing=nil;breadTipAfter=0
 update()
end)
update()
