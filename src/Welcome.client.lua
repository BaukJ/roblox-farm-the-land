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
 [2]={"YOUR FIRST ORE!","Well done! Fill your bag, then return to the ore shop to sell it and grow your mining empire."},
 [3]={"YOUR FIRST SALE!","Spend your hard-earned coins at the temple or item shop. Once you level up enough, a new pickaxe might be in order!"},
}
local energyDismissed=false
local energyShowing=false
local dismissed=-1
local displayed=0
local function update()
 if not player:GetAttribute("ProfileReady") then dismissed=-1;energyDismissed=false end
 local step=player:GetAttribute("TutorialStep") or 0
 local entry=messages[step]
 local main=entry~=nil and (player:GetAttribute("TutorialSeenStep") or -1)<step and dismissed~=step
 energyShowing=not main and player:GetAttribute("EnergyTipTriggered")==true and player:GetAttribute("EnergyTipSeen")~=true and not energyDismissed
 gui.Enabled=player:GetAttribute("ProfileReady")==true and (main or energyShowing) and not player:GetAttribute("LocalShopActive") and not player:GetAttribute("LocalMerchantActive")
 warning.Visible=main and step==0
 if energyShowing then title.Text="RUNNING LOW ON ENERGY";message.Text="Mining and running use energy. It recovers over time — finding somewhere to sit in the village might help you recover quicker."
 elseif entry then displayed=step;title.Text=entry[1];message.Text=entry[2] end
end
local button=UI.Button(card,"Got it",UDim2.new(1,-48,0,44),UDim2.fromOffset(24,225),function()
 if energyShowing then energyDismissed=true;mining.GameRequest:FireServer("EnergyTipSeen")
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
end)
for _,name in {"EnergyTipTriggered","EnergyTipSeen","LocalMerchantActive"} do player:GetAttributeChangedSignal(name):Connect(update) end
player:GetAttributeChangedSignal("TutorialStep"):Connect(update)
player:GetAttributeChangedSignal("TutorialSeenStep"):Connect(update)
player:GetAttributeChangedSignal("LocalShopActive"):Connect(update)
player:GetAttributeChangedSignal("ProfileReady"):Connect(update)
update()
