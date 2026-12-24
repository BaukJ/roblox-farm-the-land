local player=game.Players.LocalPlayer
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(mining.UI)
local config=require(mining.Config)
local pile=config.Features.QuestGemPile==true
local Extra=config.FarmExtraQuests and require(mining.FarmExtraQuestView)
local prize=pile and "pile of Gems" or "chest"
local Rules=require(mining.QuestRules)
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local gold=Color3.fromRGB(238,201,126)
local green=Color3.fromRGB(49,69,66)
local gui=Instance.new("ScreenGui");gui.Name="DailyQuests";gui.DisplayOrder=104;gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local opened=false;local displayedDay
local extraPage=false
local extraJournal
local extraEncoded
local extraDecodedDay
local extraPanel,renderExtra
local pageButton,pageScale,pageGlow
local pagePosition=UDim2.new(1,-122,0,28)
local revealExtra=false
local viewport=Vector2.new(800,600)
local function sizeCard(card)
 if viewport.X<100 or viewport.Y<100 then return end
 local narrow=viewport.X<600
 local width=narrow and 380 or 760
 local height=narrow and 630 or 600
 -- Both journal pages share a frame, so switching tabs keeps the header in place.
 local fit=math.min(1,(viewport.X-24)/width,(viewport.Y-30)/(Extra and 410 or height))
 card.Size=UDim2.fromOffset(width,Extra and math.min(height,(viewport.Y-30)/fit) or height)
 local scale=card:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",card)
 scale.Scale=fit
end
local entry=UI.Button(gui,"",UDim2.fromOffset(60,46),nil,function()end);entry.Name="OpenQuests";entry.AnchorPoint=Vector2.new(1,0);entry.BackgroundColor3=green
local attentionScale=Instance.new("UIScale");attentionScale.Name="AttentionScale";attentionScale.Parent=entry
local attentionTween
local function attention(enabled)
 if enabled and not attentionTween then
  attentionTween=Tween:Create(attentionScale,TweenInfo.new(.6,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Scale=1.18});attentionTween:Play()
 elseif not enabled and attentionTween then
  attentionTween:Cancel();attentionTween=nil;attentionScale.Scale=1
 end
end
local paper=Instance.new("Frame");paper.Name="QuestScroll";paper.Size=UDim2.fromOffset(22,27);paper.AnchorPoint=Vector2.new(.5,0);paper.Position=UDim2.new(.5,0,0,4);paper.BackgroundColor3=Color3.fromRGB(237,216,174);paper.BorderSizePixel=0;paper.Parent=entry
Instance.new("UICorner",paper).CornerRadius=UDim.new(0,3)
local extraIcon=Extra and Extra.ShortcutIcon(entry)
local extraGreen=Color3.fromHex("386459")
for i=1,3 do
 local tick=UI.Text(paper,"✓",UDim2.fromOffset(9,8),UDim2.fromOffset(1,2+(i-1)*8),9);tick.TextColor3=green
 local line=Instance.new("Frame");line.Size=UDim2.fromOffset(9,2);line.Position=UDim2.fromOffset(11,6+(i-1)*8);line.BackgroundColor3=Color3.fromRGB(126,105,70);line.BorderSizePixel=0;line.Parent=paper
end
local caption=UI.Text(entry,"QUESTS",UDim2.new(1,0,0,12),UDim2.new(0,0,1,-13),9);caption.Font=Enum.Font.GothamBold;caption.TextColor3=gold
local badge=UI.Text(entry,"",UDim2.fromOffset(23,23),UDim2.new(1,-20,0,-5),13);badge.Name="ReadyCount";badge.BackgroundTransparency=0;badge.BackgroundColor3=gold;badge.TextColor3=Color3.fromRGB(57,41,21);badge.Font=Enum.Font.GothamBold;badge.ZIndex=3
Instance.new("UICorner",badge).CornerRadius=UDim.new(1,0)
local stroke=Instance.new("UIStroke",entry);stroke.Color=gold;stroke.Thickness=2;stroke.Enabled=false
local shade=Instance.new("TextButton");shade.Name="Backdrop";shade.Size=UDim2.fromScale(1,1);shade.Text="";shade.Modal=true;shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.35;shade.Visible=false;shade.Parent=gui
local card=Instance.new("Frame");card.Name="QuestCard";card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5);card.Size=UDim2.fromOffset(760,600);card.BackgroundColor3=Color3.fromRGB(26,43,48);card.BorderSizePixel=0;card.Parent=shade
Instance.new("UICorner",card).CornerRadius=UDim.new(0,18)
local title=UI.Text(card,"DAILY QUESTS",UDim2.new(1,-124,0,32),UDim2.fromOffset(62,12),22);title.Name="QuestTitle";title.Font=Enum.Font.GothamBold;title.TextColor3=gold
local scroll=Instance.new("ScrollingFrame");scroll.Name="QuestList";scroll.Size=UDim2.new(1,-32,1,-172);scroll.Position=UDim2.fromOffset(16,58);scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0;scroll.ScrollBarThickness=5;scroll.ScrollingDirection=Enum.ScrollingDirection.Y;scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;scroll.CanvasSize=UDim2.new();scroll.Parent=card
local layout=Instance.new("UIListLayout",scroll);layout.Padding=UDim.new(0,8);layout.SortOrder=Enum.SortOrder.LayoutOrder
local cells={}
for i=1,10 do
 local row=Instance.new("Frame");row.Name="Quest"..i;row.Size=UDim2.new(1,-8,0,92);row.BackgroundColor3=Color3.fromRGB(39,56,60);row.BorderSizePixel=0;row.LayoutOrder=i;row.Parent=scroll;Instance.new("UICorner",row).CornerRadius=UDim.new(0,8)
 local text=UI.Text(row,"",UDim2.new(1,-158,0,48),UDim2.fromOffset(12,7),20);text.Name="Description";text.TextWrapped=true;text.TextXAlignment=Enum.TextXAlignment.Left
 local bar=Instance.new("Frame");bar.Name="ProgressBar";bar.Size=UDim2.new(1,-158,0,24);bar.Position=UDim2.fromOffset(12,56);bar.BackgroundColor3=Color3.fromRGB(18,30,34);bar.BorderSizePixel=0;bar.ClipsDescendants=true;bar.Parent=row
 Instance.new("UICorner",bar).CornerRadius=UDim.new(0,5)
 local fill=Instance.new("Frame");fill.Name="Fill";fill.Size=UDim2.fromScale(0,1);fill.BackgroundColor3=gold;fill.BorderSizePixel=0;fill.Parent=bar
 Instance.new("UICorner",fill).CornerRadius=UDim.new(0,5)
 local progress=UI.Text(bar,"",UDim2.fromScale(1,1),UDim2.new(),15);progress.Name="Progress";progress.Font=Enum.Font.GothamBold;progress.TextColor3=Color3.fromRGB(255,248,229);progress.TextStrokeColor3=Color3.fromRGB(39,29,14);progress.TextStrokeTransparency=.15;progress.ZIndex=2
 local reward=UI.Button(row,"",UDim2.fromOffset(126,52),UDim2.new(1,-138,.5,-26),function() mining.GameRequest:FireServer("ClaimQuest",i,displayedDay) end);reward.Name="Claim";reward.TextSize=21
 cells[i]={Row=row,Text=text,Progress=progress,Bar=bar,Fill=fill,Button=reward}
end
local chestIcon=UI.Preview(card,pile and "GemPile" or "GoldChest");chestIcon.Name="QuestChest";chestIcon.Size=UDim2.fromOffset(65,60);chestIcon.Position=UDim2.new(0,14,1,-103)
local chestText=UI.Text(card,"",UDim2.new(1,-246,0,58),UDim2.new(0,86,1,-102),20);chestText.Name="ChestStatus";chestText.TextWrapped=true;chestText.TextXAlignment=Enum.TextXAlignment.Left;chestText.TextColor3=gold
local chest=UI.Button(card,"",UDim2.fromOffset(146,46),UDim2.new(1,-162,1,-100),function()
 mining.GameRequest:FireServer("ClaimQuest","Chest",displayedDay)
end);chest.Name="ClaimChest";chest.TextSize=14
local reset=UI.Text(card,"",UDim2.new(1,-32,0,28),UDim2.new(0,16,1,-38),20);reset.Name="NewQuestsIn";reset.TextColor3=Color3.fromRGB(191,210,207)
if Extra then
 extraPanel,renderExtra=Extra.Build(card,function(id)
  if extraJournal then mining.GameRequest:FireServer("ClaimExtraQuest",id,extraJournal.Day) end
 end)
 pageButton=UI.Button(card,"Extra quests",UDim2.fromOffset(112,38),pagePosition,function()
  if extraPage or extraJournal then extraPage=not extraPage
  else mining.GameRequest:FireServer("StartExtraQuests",displayedDay) end
 end)
 pageButton.Name="OpenExtraQuests";pageButton.AnchorPoint=Vector2.new(.5,.5);pageButton.TextSize=13
 pageButton.BackgroundColor3=extraGreen;pageButton.Visible=false
 pageScale=Instance.new("UIScale",pageButton)
 pageGlow=Instance.new("UIStroke",pageButton)
 pageGlow.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;pageGlow.Color=gold;pageGlow.Thickness=2;pageGlow.Transparency=1
end
local function questCue()
 local sound=Instance.new("Sound");sound.SoundId="rbxasset://sounds/volume_slider.ogg";sound.Volume=.4
 sound.Parent=gui;sound:Play();Debris:AddItem(sound,3)
end
local function celebrateExtra()
 pageScale.Scale=.78
 Tween:Create(pageScale,TweenInfo.new(.43,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
 pageGlow.Transparency=0
 Tween:Create(pageGlow,TweenInfo.new(1.25,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Transparency=1}):Play()
 for i=1,8 do
  local angle=i*math.pi/4
  local sparkle=Instance.new("Frame")
  sparkle.Name="ExtraQuestSparkle";sparkle.Size=UDim2.fromOffset(5,5);sparkle.AnchorPoint=Vector2.new(.5,.5)
  sparkle.Position=pagePosition;sparkle.Rotation=45;sparkle.BorderSizePixel=0
  sparkle.BackgroundColor3=i%2==0 and gold or Color3.fromRGB(255,231,174)
  sparkle.ZIndex=pageButton.ZIndex+1;sparkle.Parent=card
  Tween:Create(sparkle,TweenInfo.new(.66,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{
   Position=pagePosition+UDim2.fromOffset(math.cos(angle)*60,math.sin(angle)*24),
   BackgroundTransparency=1,Rotation=135,
  }):Play()
  Debris:AddItem(sparkle,.7)
 end
 questCue()
end
local toast=UI.Text(gui,"",UDim2.fromOffset(340,38),UDim2.new(.5,0,0,55),15);toast.Name="QuestComplete";toast.AnchorPoint=Vector2.new(.5,0);toast.BackgroundColor3=Color3.fromRGB(92,72,35);toast.BackgroundTransparency=.05;toast.TextColor3=gold;toast.Font=Enum.Font.GothamBold;toast.Visible=false;Instance.new("UICorner",toast).CornerRadius=UDim.new(0,8)
local expansion=Instance.new("NumberValue")
local journalScale=card:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",card)
local fullScale=journalScale.Scale
local function renderJournal()
 local amount=expansion.Value
 journalScale.Scale=.13+(fullScale-.13)*amount
 local origin=entry.AbsolutePosition+entry.AbsoluteSize/2-shade.AbsolutePosition
 local center=origin:Lerp(shade.AbsoluteSize/2,amount)
 card.Position=UDim2.fromOffset(center.X,center.Y)
 shade.BackgroundTransparency=1-.65*amount
end
expansion.Changed:Connect(renderJournal)
local function setOpen(value)
 if value==opened then return end
 opened=value
 shade.Visible=true
 if value then attention(false) end
 local tween=Tween:Create(expansion,TweenInfo.new(.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Value=value and 1 or 0})
 tween.Completed:Once(function(state)
  if state==Enum.PlaybackState.Completed and not opened then shade.Visible=false end
 end)
 tween:Play()
 if value then player:SetAttribute("LocalQuestActive",true);player:SetAttribute("LocalDailyActive",true)
 else player:SetAttribute("LocalDailyActive",false);player:SetAttribute("LocalQuestActive",false) end
end
entry.Activated:Connect(function()
 if not opened then extraPage=extraJournal~=nil end
 setOpen(not opened)
end)
player:GetAttributeChangedSignal("GameplayResetVersion"):Connect(function() setOpen(false) end)
local close=UI.Button(card,"×",UDim2.fromOffset(48,48),UDim2.new(1,-56,0,4),function()setOpen(false)end);close.Name="Close";close.TextSize=32
UI.DismissOutside(card,function() if not player:GetAttribute("LocalQuestGiftActive") then setOpen(false) end end)
local lastDay;local lastReady;local lastChestReady=false;local lastFinaleClaimed=false;local toastUntil=0
local function update()
 local state=Rules.Decode(player:GetAttribute("DailyQuests"))
 local giftActive=player:GetAttribute("LocalGiftActive")
 local blocked=player:GetAttribute("LocalShopActive") or player:GetAttribute("LocalMerchantActive") or giftActive and not (opened and player:GetAttribute("LocalQuestGiftActive")) or player:GetAttribute("LocalLevelActive") or player:GetAttribute("LocalTutorialActive") or player:GetAttribute("LocalSettingsActive") or player:GetAttribute("LocalDailyActive") and not opened
 entry.Visible=player:GetAttribute("ProfileReady")==true and state~=nil and not blocked
 if blocked or not state or not player:GetAttribute("ProfileReady") then setOpen(false) end
 if not state then badge.Visible=false;attention(false);return end
 displayedDay=state.Day
 if Extra then
  local encoded=player:GetAttribute("ExtraQuestJournal")
  if encoded~=extraEncoded or extraDecodedDay~=displayedDay then
   extraEncoded=encoded
   extraDecodedDay=displayedDay
   local started=extraJournal~=nil
   local ok,journal=pcall(function()return encoded and game:GetService("HttpService"):JSONDecode(encoded)end)
   extraJournal=ok and journal and journal.Day==displayedDay and journal or nil
   if not started and extraJournal and opened then extraPage=true end
  end
  if extraJournal and extraJournal.Day~=displayedDay then extraJournal=nil end
  if extraPage and not extraJournal then extraPage=false end
  extraPanel.Visible=extraPage
  scroll.Visible=not extraPage
  chestIcon.Visible=not extraPage
  chestText.Visible=not extraPage
  chest.Visible=not extraPage
  reset.Visible=not extraPage
  title.Text=extraPage and "EXTRA QUESTS" or "DAILY QUESTS"
  pageButton.Visible=extraPage or state.Chest==true
  pageButton.Name=extraPage and "BackToDailyQuests" or "OpenExtraQuests"
  pageButton.Text=extraPage and "Daily quests" or "Extra quests"
  local titleLeft=pageButton.Visible and (viewport.X<600 and 16 or 184) or 62
  local titleRight=pageButton.Visible and 184 or 62
  title.Position=UDim2.fromOffset(titleLeft,12)
  title.Size=UDim2.new(1,-titleLeft-titleRight,0,32)
  if lastDay~=state.Day then revealExtra=false
  elseif state.Chest and not lastFinaleClaimed then revealExtra=true end
  if revealExtra and opened and not extraPage and not giftActive and pageButton.Visible then
   revealExtra=false
   celebrateExtra()
  end
  extraIcon.Visible=extraJournal~=nil
  paper.Visible=extraJournal==nil
  if extraPage then renderExtra(extraJournal) end
 end
 local ready=0;local claimed=Rules.Claimed(state)
 local warehouse=player:FindFirstChild("Warehouse")
 for i,q in state.Rows do
  local c=cells[i];local progress=Rules.Progress(q,warehouse);local complete=not q.Claimed and progress>=q.Target
  if complete then ready+=1 end
  c.Row.LayoutOrder=(q.Claimed and 20 or complete and 0 or 10)+i
  c.Text.Text=Rules.Description(q)
  local shown=q.Claimed and q.Target or progress
  local fraction=math.clamp(shown/q.Target,0,1);c.Fill.Size=UDim2.fromScale(fraction,1);c.Fill.Visible=fraction>0
  c.Progress.Text=q.Kind=="Play" and (math.floor(shown/60).."/"..math.floor(q.Target/60).." min") or shown.."/"..q.Target
  c.Row.BackgroundColor3=q.Claimed and Color3.fromRGB(37,75,62) or complete and Color3.fromRGB(99,79,39) or Color3.fromRGB(39,56,60)
  local gems=Rules.RewardGems(q)
  c.Button.Text=q.Claimed and "Claimed ✓" or UI.GemText(gems,false,true)
  c.Button.Active=complete;c.Button.AutoButtonColor=complete;c.Button.BackgroundColor3=complete and Color3.fromRGB(180,136,58) or green;c.Button.BackgroundTransparency=complete and 0 or .4
 end
 local chestReady=claimed==10 and not state.Chest
 local shortcutReady=extraJournal and Extra.ReadyCount(extraJournal) or (chestReady and 1 or ready)
 attention(entry.Visible and not opened and shortcutReady>0)
 if lastDay==state.Day and lastReady and (ready>lastReady or chestReady and not lastChestReady) and not blocked then
  toast.Text=chestReady and "You've unlocked your prize!" or ready..(ready==1 and " quest ready to collect!" or " quests ready to collect!");toastUntil=os.clock()+4
  questCue()
 end
 lastDay=state.Day;lastReady=ready;lastChestReady=chestReady;lastFinaleClaimed=state.Chest==true
 toast.Visible=os.clock()<toastUntil and not blocked and not opened
 badge.Visible=shortcutReady>0;badge.Text=tostring(shortcutReady)
 badge.Position=UDim2.new(1,-20,0,extraJournal and 2 or -5)
 local pulse=.5+.5*math.sin(os.clock()*4)
 stroke.Enabled=shortcutReady>0;stroke.Transparency=.1+.5*pulse
 local shortcutColor=extraJournal and extraGreen or green
 entry.BackgroundColor3=shortcutReady>0 and shortcutColor:Lerp(Color3.fromRGB(156,115,42),.55+.25*pulse) or shortcutColor
 caption.Text=state.Chest and "DONE ✓" or "QUESTS"
 chestText.Text=state.Chest and "Prize collected. Well done!" or chestReady and "You've unlocked your prize!" or "Claim all 10 to unlock the "..prize
 chest.Text=state.Chest and "Collected ✓" or (chestReady and (pile and "Collect" or "Open chest") or (pile and "Locked" or "Chest locked")).."\n"..UI.GemText(Rules.ChestGems,false,true)
 chest.Interactable=chestReady;chest.Active=chestReady;chest.AutoButtonColor=chestReady;chest.BackgroundColor3=chestReady and Color3.fromRGB(180,136,58) or green
 if extraJournal then
  caption.Text="EXTRA QUESTS";caption.TextSize=8
 elseif Extra then caption.TextSize=9 end
 local remaining=math.max(0,(state.Day+1)*86400-os.time());reset.Text=string.format("New quests in %dh %02dm",math.floor(remaining/3600),math.floor(remaining%3600/60))
end
UI.Responsive(gui,function(_,currentViewport)
 viewport=currentViewport
 local hud=UI.HUDLayout(viewport);entry.Position=hud.QuestPosition;entry.Size=hud.QuestSize
 local narrow=viewport.X<600
 sizeCard(card)
 fullScale=journalScale.Scale
 renderJournal()
 for _,c in cells do
  c.Row.Size=UDim2.new(1,-8,0,narrow and 108 or 92)
  c.Text.Size=UDim2.new(1,-(narrow and 116 or 158),0,narrow and 64 or 48);c.Text.TextSize=narrow and 18 or 20
  c.Bar.Position=UDim2.fromOffset(12,narrow and 72 or 56);c.Bar.Size=UDim2.new(1,-(narrow and 116 or 158),0,24)
  c.Button.Size=UDim2.fromOffset(narrow and 94 or 126,52);c.Button.Position=UDim2.new(1,-(narrow and 104 or 138),.5,-26);c.Button.TextSize=narrow and 18 or 21
 end
 chestIcon.Size=UDim2.fromOffset(narrow and 44 or 65,55)
 chestText.Position=UDim2.new(0,narrow and 64 or 86,1,-102);chestText.Size=UDim2.new(1,-(narrow and 186 or 246),0,58);chestText.TextSize=narrow and 17 or 20
 reset.TextSize=narrow and 17 or 20
 chest.Size=UDim2.fromOffset(narrow and 102 or 146,46);chest.Position=UDim2.new(1,-(narrow and 118 or 162),1,-100);chest.TextSize=narrow and 12 or 14
 toast.Size=UDim2.fromOffset(math.min(340,viewport.X-24),38);toast.Position=UDim2.new(.5,0,0,hud.ToastY)
end)
local elapsed=0;Run.Heartbeat:Connect(function(dt)elapsed+=dt;if elapsed>=.1 then elapsed=0;update() end end)
update()
