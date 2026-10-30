local player=game.Players.LocalPlayer;local Run=game:GetService('RunService');local remotes=game.ReplicatedStorage:WaitForChild('Mining')
local village=workspace:WaitForChild('MiningValley');local map=village:GetAttribute('EventWorld') and village or village:WaitForChild('Halloween forest')
local compact=require(remotes.NumberFormat).Compact;local UI=require(remotes.UI);local Rules=require(remotes.Rules);local Progression=require(remotes.Progression);local Spider=require(remotes.SpiderModel)
local models={};local folder=Instance.new('Folder');folder.Name='Forest spider graphics';folder.Parent=workspace
local function added(p)
 if not p:IsA('BasePart') or not (p:GetAttribute('SpiderTarget') or p:GetAttribute('RedSpider')) then return end
 if models[p] then return end;local s=Spider.Build(folder,p:GetAttribute('RedSpider'));s.Frame=p.CFrame;models[p]=s
end
for _,p in map:GetChildren() do added(p) end;map.ChildAdded:Connect(added)
map.ChildRemoved:Connect(function(p)local s=models[p];if s then s.Model:Destroy();models[p]=nil end end)
Run.RenderStepped:Connect(function(dt)
 local now=workspace:GetServerTimeNow()
 for p,s in models do if p.Parent then s.Frame=s.Frame:Lerp(p.CFrame,1-math.exp(-18*dt));Spider.Update(s,s.Frame,p:GetAttribute('Legs') or 8,p:GetAttribute('Moving'),now+(p:GetAttribute('SpiderSeed') or 0),p:GetAttribute('Dead')) end end
end)
local gui=Instance.new('ScreenGui');gui.Name='ForestTrader';gui.DisplayOrder=103;gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild('PlayerGui')
local shade=Instance.new('TextButton');shade.Name='Backdrop';shade.Size=UDim2.fromScale(1,1);shade.Text='';shade.Modal=true;shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.4;shade.Visible=false;shade.Parent=gui
local card=Instance.new('Frame');card.Name='TraderCard';card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5);card.Size=UDim2.fromOffset(540,420);card.BackgroundColor3=Color3.fromRGB(30,33,35);card.BorderSizePixel=0;card.Parent=shade;Instance.new('UICorner',card).CornerRadius=UDim.new(0,14)
local title=UI.Text(card,'THE LEG COLLECTOR',UDim2.new(1,-32,0,38),UDim2.fromOffset(16,12),24);title.Font=Enum.Font.Creepster;title.TextColor3=Color3.fromRGB(232,197,120)
local balance=UI.Text(card,'',UDim2.new(1,-32,0,28),UDim2.fromOffset(16,54),15);balance.Name='Balance'
local words=UI.Text(card,'Black spiders have such useful legs. Bring them to me… and mind the red one. Its touch is deadly.',UDim2.new(1,-40,0,68),UDim2.fromOffset(20,87),17)
local help=UI.Text(card,'Hit black spiders with your pickaxe to collect their legs.',UDim2.new(1,-40,0,38),UDim2.fromOffset(20,154),15)
local dismissed=false;local pending=false
local function close()shade.Visible=false;dismissed=true;if player:GetAttribute('LocalMerchantKind')=='ForestTrader' then player:SetAttribute('LocalMerchantActive',false);player:SetAttribute('LocalMerchantKind',nil) end end
local buttons={}
for i,offer in {{'SellOne','Sell 1 leg · ◉ 5','SpiderLeg'},{'SellAll','Sell all legs','SpiderLeg'},{'Orb','Trade 30 legs for a teleport orb','TeleportCrystal'}} do
 local b=UI.Button(card,offer[2],UDim2.new(1,-40,0,48),UDim2.fromOffset(20,194+(i-1)*54),function()
  if pending then return end;pending=true;remotes.ShopRequest:FireServer('ForestTrade',offer[1]);task.delay(.4,function()pending=false end)
 end);b.Name=offer[1];b.TextXAlignment=Enum.TextXAlignment.Center;buttons[offer[1]]=b
 local icon=UI.Preview(b,offer[3]);icon.Size=UDim2.fromOffset(40,40);icon.Position=UDim2.fromOffset(3,4)
end
UI.Button(card,'Close',UDim2.new(1,-40,0,36),UDim2.new(0,20,1,-48),close).Name='Close'
UI.Responsive(gui,function(_,viewport)local width=math.min(540,viewport.X-24);card.Size=UDim2.fromOffset(width,420);local scale=card:FindFirstChildOfClass('UIScale') or Instance.new('UIScale',card);scale.Scale=math.min(1,(viewport.Y-24)/420);title.TextSize=width<420 and 22 or 24;words.TextSize=width<420 and 15 or 17;for _,b in buttons do b.TextSize=width<420 and 13 or 15 end end)
local function busy()for _,a in {'LocalShopActive','LocalDailyActive','LocalGiftActive','LocalSettingsActive','LocalLevelActive','LocalTutorialActive'} do if player:GetAttribute(a) then return true end end;return player:GetAttribute('LocalMerchantActive') and player:GetAttribute('LocalMerchantKind')~='ForestTrader' end
local elapsed=0
Run.Heartbeat:Connect(function(dt)
 elapsed+=dt;if elapsed<.15 then return end;elapsed=0
 local man=map:FindFirstChild('ForestTrader');local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');local h=player.Character and player.Character:FindFirstChildOfClass('Humanoid')
 local near=man and root and h and h.Health>0 and (root.Position-man.Position).Magnitude<8 and player:GetAttribute('ProfileReady') and not player:GetAttribute('Teleporting')
 if not near then if shade.Visible then close() end;dismissed=false;return end
 if shade.Visible and busy() then close();return end
 if not shade.Visible and not dismissed and not busy() then shade.Visible=true;player:SetAttribute('LocalMerchantKind','ForestTrader');player:SetAttribute('LocalMerchantActive',true);remotes.MiningRequest:FireServer('Stop') end
 if shade.Visible then
  local legs=player:GetAttribute('SpiderLegs') or 0;local cash=player:FindFirstChild('leaderstats') and player.leaderstats:FindFirstChild('Cash')
  balance.Text='◉ '..compact(cash and cash.Value or 0)..'  ·  Bag '..Rules.BagUsed(player)..'/'..Progression.Capacity(player)..'  ·  '..legs..' legs'
  buttons.SellAll.Text='Sell '..legs..' legs · ◉ '..legs*5;buttons.Orb.Text='Teleport orb · '..legs..'/30 legs'
  for id,b in buttons do local enabled=legs>=(id=='Orb' and 30 or 1);b.Active=enabled;b.AutoButtonColor=enabled;b.BackgroundColor3=enabled and UI.Colors.Row or Color3.fromRGB(42,42,43);b.TextTransparency=enabled and 0 or .5 end
 end
end)

-- A short local fade hides streaming while keeping the same character and toolbelt.
local fadeGui=Instance.new('ScreenGui');fadeGui.Name='SeasonalGateFade';fadeGui.IgnoreGuiInset=true;fadeGui.DisplayOrder=200;fadeGui.ResetOnSpawn=false;fadeGui.Parent=player.PlayerGui
local fade=Instance.new('Frame');fade.Size=UDim2.fromScale(1,1);fade.BackgroundColor3=Color3.new(0,0,0);fade.BackgroundTransparency=1;fade.BorderSizePixel=0;fade.Parent=fadeGui
local fadeTween
local function crossing()
 if fadeTween then fadeTween:Cancel() end
 fadeTween=game:GetService('TweenService'):Create(fade,TweenInfo.new(.18),{BackgroundTransparency=player:GetAttribute('GateCrossing') and 0 or 1});fadeTween:Play()
end
player:GetAttributeChangedSignal('GateCrossing'):Connect(crossing);crossing()
