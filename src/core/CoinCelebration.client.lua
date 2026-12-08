-- Cosmetic receipt celebration. All amounts and awards originate on the server.
local player=game.Players.LocalPlayer
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(mining.UI)
local exact=require(mining.NumberFormat).Exact
local Config=require(mining.Config)
local Farm=Config.Features.Crops and require(mining.FarmCatalog)
local Run=game:GetService("RunService")
local gui=Instance.new("ScreenGui");gui.Name="CoinPurchaseCelebration";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=110;gui.Parent=player:WaitForChild("PlayerGui")
local hud=player.PlayerGui:WaitForChild("MiningHUD")
local balance=hud:WaitForChild("AnimateCoinBalance")
local queue={};local active=false
local gold=Color3.fromRGB(255,211,93)
local function play(receipt)
 local layer=Instance.new("Frame");layer.Name="Treasure";layer.Size=UDim2.fromScale(1,1);layer.BackgroundColor3=Color3.fromRGB(8,18,28);layer.BackgroundTransparency=.65;layer.Parent=gui
 local card=Instance.new("Frame");card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.47);card.Size=UDim2.fromOffset(340,270);card.BackgroundColor3=Color3.fromRGB(26,44,53);card.Parent=layer
 Instance.new("UICorner",card).CornerRadius=UDim.new(0,22)
 local stroke=Instance.new("UIStroke",card);stroke.Color=gold;stroke.Transparency=.35
 local scale=Instance.new("UIScale",card)
 local function resize() scale.Scale=math.min(1,(gui.AbsoluteSize.X-24)/340,(gui.AbsoluteSize.Y-80)/270) end
 local resized=gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize);resize()
 local title=UI.Text(card,"TREASURE IS YOURS!",UDim2.new(1,0,0,30),UDim2.fromOffset(0,12),20);title.TextColor3=gold
 local shownAmount=Farm and Farm.FormatCoins(receipt.Amount) or exact(receipt.Amount)
 local amount=UI.Text(card,"+ "..shownAmount.." gold coins",UDim2.new(1,-20,0,38),UDim2.fromOffset(10,222),21);amount.TextColor3=gold;amount.TextScaled=true
 local limit=Instance.new("UITextSizeConstraint",amount);limit.MaxTextSize=21;limit.MinTextSize=12
 local view=Instance.new("ViewportFrame");view.Name="OpeningChest";view.BackgroundTransparency=1;view.Size=UDim2.fromOffset(300,180);view.Position=UDim2.fromOffset(20,42);view.Ambient=Color3.fromRGB(185,177,156);view.LightColor=Color3.new(1,1,.85);view.LightDirection=Vector3.new(-1,-2,-3);view.Parent=card
 local world=Instance.new("WorldModel",view)
 local camera=Instance.new("Camera",view);camera.CFrame=CFrame.lookAt(Vector3.new(5,4.3,7),Vector3.new(0,1.1,0));camera.FieldOfView=34;view.CurrentCamera=camera
 local lid=Instance.new("Model",world)
 local function part(parent,size,cf,color,material,shape)
  local p=Instance.new("Part");p.Anchored=true;p.CanCollide=false;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material or Enum.Material.Metal;p.Shape=shape or Enum.PartType.Block;p.Parent=parent;return p
 end
 local wood=Color3.fromRGB(124,73,39);local iron=Color3.fromRGB(62,69,76)
 part(world,Vector3.new(3.2,1.5,2.2),CFrame.new(0,.8,0),wood,Enum.Material.WoodPlanks)
 for _,x in {-1.15,1.15} do part(world,Vector3.new(.22,1.55,2.28),CFrame.new(x,.8,0),iron) end
 part(world,Vector3.new(.5,.55,.18),CFrame.new(0,1,1.18),gold)
 local hinge=CFrame.new(0,1.6,-1.1)
 part(lid,Vector3.new(3.3,.45,2.3),hinge*CFrame.new(0,.12,1.1),wood,Enum.Material.WoodPlanks)
 for _,x in {-1.15,1.15} do part(lid,Vector3.new(.24,.5,2.35),hinge*CFrame.new(x,.12,1.1),iron) end
 lid.WorldPivot=hinge
 for i=1,18 do part(world,Vector3.new(.12,.58,.58),CFrame.new((i%5-2)*.5,1.35+math.floor(i/5)*.1,(i%3-1)*.55)*CFrame.Angles(0,0,math.pi/2),gold,nil,Enum.PartType.Cylinder) end
 local open=UI.Button(card,"Open chest",UDim2.fromOffset(240,40),UDim2.fromOffset(50,218),function() end)
 open.BackgroundColor3=Color3.fromRGB(166,119,48)
 amount.Visible=false
 title.Text="YOUR TREASURE IS READY"
 balance:Fire(receipt.Before)
 local opened=false
 open.Activated:Connect(function() if not opened then opened=true;open:Destroy() end end)
 repeat Run.Heartbeat:Wait() until opened
 title.Text="TREASURE IS YOURS!";amount.Visible=true
 balance:Fire(receipt.Before,1.05,1.25)
 local started=os.clock();local coins={}
 for i=1,18 do
  local coin=UI.Text(layer,"◉",UDim2.fromOffset(30,30),nil,28);coin.Name="FlyingCoin";coin.TextColor3=gold;coin.AnchorPoint=Vector2.new(.5,.5);coin.Visible=false
  table.insert(coins,{Icon=coin,Delay=.62+i*.027,Spread=Vector2.new(math.sin(i*2.4)*100,-80-math.cos(i)*35)})
 end
 local connection
 connection=Run.RenderStepped:Connect(function()
  local elapsed=os.clock()-started
  -- A failing frame must still release the gift flag, which blocks every shop while set.
  local ok,err=pcall(function()
  local opening=math.clamp(elapsed/.65,0,1)
  lid:PivotTo(hinge*CFrame.Angles(-1.45*(1-(1-opening)^3),0,0))
  local origin=card.AbsolutePosition+card.AbsoluteSize*Vector2.new(.5,.56)
  local target=hud.Cash.AbsolutePosition+hud.Cash.AbsoluteSize/2
  for _,coin in coins do
   local t=math.clamp((elapsed-coin.Delay)/.78,0,1)
   coin.Icon.Visible=elapsed>=coin.Delay and t<1
   local control=origin+coin.Spread
   local pos=(1-t)^2*origin+2*(1-t)*t*control+t*t*target
   coin.Icon.Position=UDim2.fromOffset(pos.X,pos.Y);coin.Icon.Rotation=t*300
   coin.Icon.TextTransparency=math.clamp((t-.88)/.12,0,1)
  end
  end)
  if not ok then warn("Coin celebration failed: "..tostring(err)) end
  if not ok or elapsed>=2.8 then
   connection:Disconnect();resized:Disconnect()
   layer:Destroy();player:SetAttribute("LocalGiftActive",false);active=false
  end
 end)
end
local function celebrate(receipt)
 active=true;player:SetAttribute("LocalGiftActive",true)
 local ok,err=pcall(play,receipt)
 if not ok then
  warn("Coin celebration failed: "..tostring(err))
  gui:ClearAllChildren();player:SetAttribute("LocalGiftActive",false);active=false
 end
end
mining.Feedback.OnClientEvent:Connect(function(_,cue,receipt)
 if cue=="CoinPurchase" and typeof(receipt)=="table" and receipt.Kind=="CoinPurchase" and typeof(receipt.Amount)=="number" and typeof(receipt.Before)=="number" and typeof(receipt.After)=="number" then
  local interface=player.PlayerGui:FindFirstChild("GameInterface");local close=interface and interface:FindFirstChild("ClosePurchaseOffers");if close then close:Fire() end
  table.insert(queue,receipt)
 end
end)
local elapsed=0
Run.Heartbeat:Connect(function(dt)
 elapsed+=dt;if elapsed<.1 then return end;elapsed=0
 if active or #queue==0 or not player:GetAttribute("ProfileReady") then return end
 for _,flag in {"LocalGiftActive","LocalShopActive","LocalMerchantActive","LocalDailyActive","LocalLevelActive","LocalTutorialActive","LocalSettingsActive","LocalBagOpen"} do if player:GetAttribute(flag) then return end end
 celebrate(table.remove(queue,1))
end)
