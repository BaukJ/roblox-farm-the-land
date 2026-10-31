local player=game.Players.LocalPlayer
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(mining.UI)
local gui=Instance.new("ScreenGui");gui.Name="Welcome";gui.DisplayOrder=110;gui.ResetOnSpawn=false;gui.Enabled=false;gui.Parent=player:WaitForChild("PlayerGui")
local shade=Instance.new("TextButton");shade.Name="Backdrop";shade.Text="";shade.AutoButtonColor=false;shade.Modal=true;shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.4;shade.Parent=gui
local card=Instance.new("Frame");card.Name="WelcomeCard";card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5);card.Size=UDim2.fromOffset(420,292);card.BackgroundColor3=Color3.new(1,1,1);card.BorderSizePixel=0;card.Parent=shade
Instance.new("UICorner",card).CornerRadius=UDim.new(0,18)
local gradient=Instance.new("UIGradient",card);gradient.Color=ColorSequence.new(Color3.fromRGB(43,66,69),Color3.fromRGB(18,28,38));gradient.Rotation=75
local stroke=Instance.new("UIStroke",card);stroke.Color=Color3.fromRGB(238,201,126);stroke.Transparency=.35
local title=UI.Text(card,"WELCOME TO MINING VALLEY",UDim2.new(1,-40,0,42),UDim2.fromOffset(20,18),20);title.Font=Enum.Font.GothamBold;title.TextColor3=Color3.fromRGB(255,216,139)
local message=UI.Text(card,"",UDim2.new(1,-48,0,80),UDim2.fromOffset(24,70),18)
local warning=UI.Text(card,"Try not to die — you'll lose everything in your bag.",UDim2.new(1,-48,0,48),UDim2.fromOffset(24,157),16);warning.TextColor3=Color3.fromRGB(255,185,147)
local messages={
 [0]={"WELCOME TO MINING VALLEY","Your mining empire starts here! Head to the pickaxe shop and buy your first pickaxe."},
 [1]={"READY TO MINE","Pickaxe ready! Head into the valley, equip it, and mine some Clay."},
 [2]={"YOUR FIRST ORE!","Well done! Fill your bag, then return to the ore shop to sell it and grow your mining empire. Mining ore earns XP, helping you level up and unlock better equipment."},
 [3]={"YOUR FIRST SALE!","Spend your hard-earned coins at the temple or item shop. And once you reach level 4, visit the pickaxe shop to improve your pickaxe."},
}
local energyDismissed=false
local energyShowing=false
local sideShowing
local sideDismissed={}
local breadTipAfter=0
local menuTips={RubbishBin="SharedBin",Workshop="Miners",MinerBuilt="Miners",MinerPlaced="Spot",MinerCare="Spot",Spanner="Miners",Warehouse="Warehouse",Temple="Temple",Bag="Inventory"}
local sideTips={
 {"RubbishBin","RUBBISH BIN","Put items in the rubbish bin you no longer want, they will disappear eventually. Maybe someone else might want it too... One man's trash is another man's gold!"},
 {"BenchBrowse","BROWSE WHILE YOU REST","While sitting on a bench, click or tap the shops around the main square or the leaderboard to use them without getting up. You can buy pickaxes and items, sell ores, use the warehouse and check the leaderboard while your energy recovers."},
 {"Minecart","YOUR NEW MINECART","Walk close and press E or tap Push cart to attach it. Jump to let go. Push your minecart to the ore drop-off to automatically deposit all the ores you have collected. To put ores in your minecart, simply walk next to it and any ores from your bag will be placed into the minecart."},
 {"Leaderboard","CLIMB THE LEADERBOARD","Mine ores, sell them and save your coins to climb the leaderboard! The three richest miners on this server earn crowns, faster walking and running, and more energy. Spending coins can change your place."},
 {"Crown","YOU EARNED A CROWN!","You are in this server’s top three! Gold gives +50% speed, max energy and energy recovery. Silver gives +30% and bronze +10%. Keep your place to keep your perks."},
 {"Pedlar","MEET THE TRAVELLING PEDLAR","Pip visits the village from time to time with cheaper supplies. Browse his offers while he is here. Bread helps you recover energy, drinks restore it, and torches light your way."},
 {"Spanner","REPAIRING YOUR MINERS","Your wrench has 10 uses. To repair a miner, open its pad menu and choose Repair. Each repair needs one wrench use and some ores from your bag or warehouse."},
 {"Workshop","BUILD YOUR FIRST MINER","Miners unlock at level 10. Choose New miner, then click its parts to select a head, engine and basket. Better heads mine harder ores, engines mine faster, and baskets hold more ore. Check the full cost before building."},
 {"MinerBuilt","YOUR MINER IS READY!","Your new miner is in your bag! Find a miner pad in the valley, then press F or tap Miners nearby. Select your miner to place it. Its head must be strong enough for that deposit."},
 {"MinerPlaced","YOUR FIRST PLACED MINER!","Walk close to collect your miner's ore into free bag space. A full basket pauses mining. Miners work only while you are playing and earn ore, not XP; keep mining by hand to level up."},
 {"MinerCare","KEEP YOUR MINER WORKING","A worn-out drill stops your miner. Buy a wrench at the workshop, then open the miner’s pad menu to repair it. Each repair needs one wrench use and some ores."},
 {"Warehouse","USING YOUR WAREHOUSE","Store ores safely here. Select an ore in either grid, then use the slider to move it between your bag and warehouse. Deposit All moves what fits. At the ore shop, choose Sell from Warehouse to sell stored ores directly."},
 {"Temple","UPGRADES AT THE TEMPLE","Spend coins and ores here to improve your mining, running and energy. After buying Auto-run or Auto-mine, turn it on in Settings. Locked cards show the level you need."},
 {"Bag","MAKE THE TOOLBELT YOURS","With your bag open, drag pickaxes or supplies into the ten toolbelt slots. Drag shortcuts to rearrange or remove them; removing a shortcut keeps the item. Tap a slot or use 1-9 and 0 to equip. Use B or the fixed Bag button to open your bag."},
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
 local entry=messages[step]
 local menu=player:GetAttribute("LocalMenuMode")
 local shop=player:GetAttribute("LocalShopActive")==true
 local merchant=player:GetAttribute("LocalMerchantActive")==true
 local pedlar=merchant and player:GetAttribute("LocalMerchantKind")=="Pedlar"
 local main=not merchant and not shop and entry~=nil and (player:GetAttribute("TutorialSeenStep") or -1)<step and dismissed~=step
 if player:GetAttribute("DailyTipTriggered")==true and player:GetAttribute("DailyTipSeen")~=true and not sideDismissed.Daily then main=false end
 energyShowing=not merchant and not shop and not main and player:GetAttribute("EnergyTipTriggered")==true and player:GetAttribute("EnergyTipSeen")~=true and not energyDismissed
 if player:GetAttribute("DailyTipTriggered")==true and player:GetAttribute("DailyTipSeen")~=true and not sideDismissed.Daily then energyShowing=false end
 sideShowing=nil
 if not main and not energyShowing then
  for _,tip in sideTips do
   if player:GetAttribute(tip[1].."TipTriggered")==true and player:GetAttribute(tip[1].."TipSeen")~=true and not sideDismissed[tip[1]] and (not player:GetAttribute("LocalDailyActive") or tip[1]=="Daily") and (not merchant or tip[1]=="Pedlar") and (tip[1]~="Pedlar" or pedlar) and (not shop or menuTips[tip[1]]==menu or tip[1]=="Pedlar" and pedlar) and (tip[1]~="Bread" or os.clock()>=breadTipAfter) then sideShowing=tip;break end
  end
 end
 gui.Enabled=player:GetAttribute("ProfileReady")==true and (main or energyShowing or sideShowing~=nil) and (not shop or (sideShowing~=nil and (menuTips[sideShowing[1]]==menu or sideShowing[1]=="Pedlar" and pedlar))) and (not player:GetAttribute("LocalDailyActive") or (sideShowing~=nil and sideShowing[1]=="Daily")) and (not merchant or sideShowing~=nil and sideShowing[1]=="Pedlar" and pedlar) and not player:GetAttribute("LocalGiftActive") and not player:GetAttribute("LocalSettingsActive") and not player:GetAttribute("LocalLevelActive")
 player:SetAttribute("LocalTutorialActive",gui.Enabled)
 warning.Visible=main and step==0
 message.Size=UDim2.new(1,-48,0,warning.Visible and (card.Size.Y.Offset<250 and 70 or 80) or (card.Size.Y.Offset<250 and 118 or 138))
 message.TextSize=sideShowing and sideShowing[1]=="Minecart" and (card.Size.Y.Offset<250 and 14 or 16) or (card.Size.Y.Offset<250 and 16 or 18)
 if energyShowing then title.Text="RUNNING LOW ON ENERGY";message.Text="Mining and running use energy. It recovers over time — finding somewhere to sit in the village might help you recover quicker."
 elseif sideShowing then title.Text=sideShowing[2];message.Text=sideShowing[3]
 elseif entry then displayed=step;title.Text=entry[1];message.Text=entry[2] end
end
local button=UI.Button(card,"Got it",UDim2.new(1,-48,0,44),UDim2.fromOffset(24,225),function()
 if energyShowing then energyDismissed=true;mining.GameRequest:FireServer("EnergyTipSeen")
 elseif sideShowing then sideDismissed[sideShowing[1]]=true;mining.GameRequest:FireServer("SideTipSeen",sideShowing[1])
 else dismissed=displayed;mining.GameRequest:FireServer("TutorialSeen",displayed) end
 gui.Enabled=false;task.defer(update)
end);button.Name="Continue";button.BackgroundColor3=Color3.fromRGB(202,163,83);button.TextColor3=Color3.fromRGB(24,31,37)
UI.Responsive(gui,function(_,viewport)
 if viewport.X<100 or viewport.Y<100 then return end
 local short=viewport.Y<450
 local height=short and 230 or 292
 card.Size=UDim2.fromOffset(420,height);card.Position=UDim2.new(.5,0,.5,short and -38 or 0)
 title.TextSize=short and 18 or 20
 message.Position=UDim2.fromOffset(24,short and 55 or 70);message.Size=UDim2.new(1,-48,0,short and 70 or 80);message.TextSize=short and 16 or 18
 warning.Position=UDim2.fromOffset(24,short and 130 or 157);warning.Size=UDim2.new(1,-48,0,short and 36 or 48);warning.TextSize=short and 14 or 16
 button.Position=UDim2.fromOffset(24,short and 178 or 225);button.Size=UDim2.new(1,-48,0,short and 38 or 44)
 local scale=card:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",card)
 scale.Scale=math.min(1,(viewport.X-24)/420,(viewport.Y-(short and 100 or 24))/height)
 update()
end)
for _,tip in sideTips do for _,suffix in {"TipTriggered","TipSeen"} do player:GetAttributeChangedSignal(tip[1]..suffix):Connect(function()
 if tip[1]=="Bread" and suffix=="TipTriggered" and player:GetAttribute("BreadTipTriggered") then breadTipAfter=os.clock()+1.5;task.delay(1.5,update) end
 update()
end) end end
for _,name in {"EnergyTipTriggered","EnergyTipSeen","LocalMerchantActive","LocalMerchantKind","LocalGiftActive","LocalLevelActive","LocalSettingsActive","LocalMenuMode","LocalDailyActive"} do player:GetAttributeChangedSignal(name):Connect(update) end
player:GetAttributeChangedSignal("TutorialStep"):Connect(update)
player:GetAttributeChangedSignal("TutorialSeenStep"):Connect(update)
player:GetAttributeChangedSignal("LocalShopActive"):Connect(update)
player:GetAttributeChangedSignal("ProfileReady"):Connect(update)
update()
