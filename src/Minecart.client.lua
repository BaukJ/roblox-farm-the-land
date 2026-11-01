local player=game.Players.LocalPlayer
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(mining.UI)
local Cart=require(mining.MinecartRules)
local Model=require(mining.MinecartModel)
local Run=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local gui=Instance.new("ScreenGui");gui.Name="Dorin";gui.DisplayOrder=103;gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local shade=Instance.new("TextButton");shade.Name="Backdrop";shade.Size=UDim2.fromScale(1,1);shade.Text="";shade.Modal=true;shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.4;shade.Visible=false;shade.Parent=gui
local card=Instance.new("Frame");card.Name="DorinCard";card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5);card.Size=UDim2.fromOffset(540,380);card.BorderSizePixel=0;card.BackgroundTransparency=UI.ShopPanelTransparency;card.BackgroundColor3=Color3.fromRGB(38,53,48);card.Parent=shade
Instance.new("UICorner",card).CornerRadius=UDim.new(0,14)
local title=UI.Text(card,"DORIN · BAUXITE MINER",UDim2.new(1,-32,0,38),UDim2.fromOffset(16,12),21);title.Font=Enum.Font.GothamBold;title.TextColor3=Color3.fromRGB(255,218,137)
local text=UI.Text(card,"",UDim2.new(1,-40,0,225),UDim2.fromOffset(20,57),18);text.Name="Dialogue"
local opened=false;local dismissed=false;local pending=false;local canAfford=false;local talk;local previousOwner=false
local function close()
 opened=false;shade.Visible=false;dismissed=true;pending=false
 if player:GetAttribute("LocalMerchantKind")=="Dorin" then player:SetAttribute("LocalMerchantActive",false);player:SetAttribute("LocalMerchantKind",nil) end
end
local function open()
 opened=true;shade.Visible=true;player:SetAttribute("LocalMerchantKind","Dorin");player:SetAttribute("LocalMerchantActive",true)
end
UI.DismissOutside(card,close)
local closeButton=UI.Button(card,"Close",UDim2.new(.3,-24,0,60),UDim2.new(0,16,1,-76),close);closeButton.Name="Close"
local buy=UI.Button(card,"",UDim2.new(.7,-24,0,60),UDim2.new(.3,8,1,-76),function()
 if pending or not canAfford then return end
 pending=true;mining.GameRequest:FireServer("BuyMinecart");task.delay(1,function()pending=false end)
end);buy.Name="BuyMinecart"
UI.Responsive(gui,function(_,viewport)
 local width=math.min(540,viewport.X-24);card.Size=UDim2.fromOffset(width,380)
 local scale=card:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",card);scale.Scale=math.min(1,(viewport.Y-24)/380)
 text.TextSize=width<420 and 16 or 18;title.TextSize=width<420 and 18 or 21;buy.TextSize=width<420 and 14 or 17
end)
local hint=UI.Text(gui,"Pushing cart · jump to let go",UDim2.fromOffset(300,30),UDim2.new(.5,-150,1,-145),15);hint.Name="PushHint";hint.TextStrokeTransparency=.25;hint.Visible=false
Input.JumpRequest:Connect(function()if player:GetAttribute("PushingMinecart") then mining.GameRequest:FireServer("ReleaseMinecart") end end)
local models={};local elapsed=0;local releasedForMenu=false;local spare
Run.RenderStepped:Connect(function(dt)
 local records=workspace:FindFirstChild("Minecarts");local present={}
 if records then for _,record in records:GetChildren() do
  local frame=record:GetAttribute("Frame")
  if frame then
   present[record]=true;local visual=models[record]
   if not visual then visual=Model.Create(workspace);visual.Name="Minecart_"..record.Name;visual:PivotTo(frame);models[record]=visual end
   local owner=game.Players:GetPlayerByUserId(record:GetAttribute("OwnerId") or 0)
   local character=owner and owner.Character
   local root=character and character:FindFirstChild("HumanoidRootPart")
   local attached=record:GetAttribute("Mounted") and root
   Model.Mount(visual,attached or nil,record:GetAttribute("MountOffset"))
   if owner==player and not visual.Bed:FindFirstChild("PushCart") then
    local prompt=Instance.new("ProximityPrompt");prompt.Name="PushCart";prompt.ActionText="Push cart";prompt.ObjectText="Minecart";prompt.KeyboardKeyCode=Enum.KeyCode.E;prompt.MaxActivationDistance=8;prompt.RequiresLineOfSight=false;prompt.Parent=visual.Bed
    prompt.Triggered:Connect(function()mining.GameRequest:FireServer("MountMinecart")end)
   end
   local prompt=visual.Bed:FindFirstChild("PushCart")
   if prompt then prompt.Enabled=not attached and player:GetAttribute("MinecartPaused")~=true end
   Model.Update(visual,frame,record:GetAttribute("Count") or 0,record:GetAttribute("Ore"),record:GetAttribute("OwnerName"))
  end
 end end
 for record,visual in models do if not present[record] then visual:Destroy();models[record]=nil end end
 local blocked=player:GetAttribute("LocalShopActive") or player:GetAttribute("LocalTutorialActive") or player:GetAttribute("LocalDailyActive") or player:GetAttribute("LocalGiftActive") or player:GetAttribute("LocalLevelActive") or player:GetAttribute("LocalSettingsActive") or player:GetAttribute("LocalMerchantActive") and (not opened or player:GetAttribute("LocalMerchantKind")~="Dorin")
 local pushing=player:GetAttribute("PushingMinecart")==true
 hint.Visible=pushing and not blocked and not opened
 local paused=(blocked or opened)==true
 if paused~=releasedForMenu then mining.GameRequest:FireServer("ReleaseMinecart",paused and "Menu" or "Resume");releasedForMenu=paused end
 elapsed+=dt;if elapsed<.1 then return end;elapsed=0
 local map=workspace:FindFirstChild("MiningValley");local room=map and map:FindFirstChild("ExplorationRooms");room=room and room:FindFirstChild("Copper Cart Hollow")
 local g=room and room:FindFirstChild("Hollow expansion");local dorin=g and g:FindFirstChild("Dorin");local head=dorin and dorin:FindFirstChild("Head")
 local spawn=g and g:GetAttribute("MinecartSpawnFrame")
 if spawn and player:GetAttribute("MinecartOwned")~=true then
  if not spare then spare=Model.Create(workspace);spare.Name="Dorin spare minecart" end
  Model.Update(spare,spawn,0,"Bauxite","Dorin's spare minecart")
 elseif spare then spare:Destroy();spare=nil end
 local c=player.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local root=c and c:FindFirstChild("HumanoidRootPart")
 local distance=root and head and (root.Position-head.Position).Magnitude or math.huge
 local ready=player:GetAttribute("ProfileReady")==true and h and h.Health>0
 if distance>14 then dismissed=false end
 if opened and (not ready or distance>14 or blocked) then close() end
 if not opened and ready and distance<=10 and not dismissed and not blocked then open() end
 if talk and talk.Adornee~=head then talk:Destroy();talk=nil end
 if head and not talk then
  talk=Instance.new("BillboardGui");talk.Name="TalkDorin";talk.Adornee=head;talk.Size=UDim2.fromOffset(105,38);talk.StudsOffsetWorldSpace=Vector3.new(0,3,0);talk.AlwaysOnTop=true;talk.Active=true;talk.MaxDistance=20;talk.Parent=gui
  UI.Button(talk,"Talk",UDim2.fromScale(1,1),UDim2.new(),open)
 end
 if talk then talk.Enabled=ready and distance<=11 and not opened and not blocked or false end
 local owned=player:GetAttribute("MinecartOwned")==true
 if owned and not previousOwner and opened then close() end;previousOwner=owned
 text.Text=owned and "I hope you're making good use of that minecart." or "Hi there, I'm Dorin. I work this bauxite tunnel but I'm taking a break while I get some new torches to light the tunnel.\n\nI've got a spare minecart I'd be willing to give you. If you can bring me 20 Bauxite and 5,000 coins, you can have it."
 buy.Visible=not owned
 local bag=player:FindFirstChild("Inventory");local ore=bag and bag:FindFirstChild("Bauxite")
 local stats=player:FindFirstChild("leaderstats");local cash=stats and stats:FindFirstChild("Cash")
 local n=ore and ore.Value or 0;local coins=cash and cash.Value or 0
 local afford=n>=Cart.Bauxite and coins>=Cart.Price and ready and not pending;canAfford=afford==true
 buy.Text="Buy minecart\n"..math.min(n,20).."/20 Bauxite (bag) · "..math.min(coins,5000).."/5000 coins"
 buy.Active=afford==true;buy.AutoButtonColor=afford==true;buy.BackgroundColor3=afford and Color3.fromRGB(177,133,57) or Color3.fromRGB(79,83,79)
 closeButton.Size=owned and UDim2.new(1,-32,0,60) or UDim2.new(.3,-24,0,60)
end)
