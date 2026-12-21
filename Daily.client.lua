local player=game.Players.LocalPlayer
local mining=game.ReplicatedStorage:WaitForChild("Mining")
if not require(mining:WaitForChild("HudOptions")).FiveMinuteGift then return end
local UI=require(mining.UI)
local Daily=require(mining.DailyRewards)
local compact=require(mining.NumberFormat).Compact
local Tween=game:GetService("TweenService")
local RunService=game:GetService("RunService")
local gui=Instance.new("ScreenGui");gui.Name="DailyRewards";gui.DisplayOrder=105;gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local gold=Color3.fromRGB(238,201,126)
local entry=UI.Button(gui,"",UDim2.fromOffset(60,46),UDim2.new(.73,48,0,3),function() end);entry.Name="OpenDaily";entry.AnchorPoint=Vector2.new(1,0);entry.BackgroundColor3=Color3.fromRGB(49,69,66)
local gift=Instance.new("Frame");gift.Name="PresentIcon";gift.Size=UDim2.fromOffset(24,21);gift.Position=UDim2.fromOffset(18,3);gift.BackgroundTransparency=1;gift.Parent=entry
local function giftPart(name,x,y,w,h,color,rotation)
 local p=Instance.new("Frame");p.Name=name;p.Size=UDim2.fromOffset(w,h);p.Position=UDim2.fromOffset(x,y);p.BackgroundColor3=color;p.BorderSizePixel=0;p.Rotation=rotation or 0;p.Parent=gift;Instance.new("UICorner",p).CornerRadius=UDim.new(0,2);return p
end
giftPart("Box",2,7,20,14,Color3.fromRGB(79,151,131))
giftPart("Lid",0,5,24,5,Color3.fromRGB(105,183,151))
giftPart("Ribbon",10,5,4,16,gold)
giftPart("BowLeft",4,1,9,5,gold,25);giftPart("BowRight",12,1,9,5,gold,-25)
local countdown=UI.Text(entry,"5:00",UDim2.new(1,0,0,19),UDim2.fromOffset(0,25),11);countdown.Name="Countdown";countdown.Font=Enum.Font.GothamBold;countdown.TextColor3=gold
local shade=Instance.new("TextButton");shade.Name="Backdrop";shade.Size=UDim2.fromScale(1,1);shade.Text="";shade.Modal=true;shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.35;shade.Visible=false;shade.Parent=gui
local card=Instance.new("Frame");card.Name="DailyCard";card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5);card.Size=UDim2.fromOffset(760,402);card.BackgroundColor3=Color3.fromRGB(26,43,48);card.BorderSizePixel=0;card.Parent=shade
Instance.new("UICorner",card).CornerRadius=UDim.new(0,18)
local outline=Instance.new("UIStroke",card);outline.Color=gold;outline.Transparency=.4
local title=UI.Text(card,"FIVE MINUTES, A LITTLE TREASURE",UDim2.new(1,-80,0,32),UDim2.fromOffset(24,12),20);title.Font=Enum.Font.GothamBold;title.TextColor3=gold
local subtitle=UI.Text(card,"Visit for five minutes each day. Miss a day, and a fresh journey begins!",UDim2.new(1,-48,0,26),UDim2.fromOffset(24,46),14)
local grid=Instance.new("Frame");grid.Name="Track";grid.Size=UDim2.fromOffset(712,220);grid.Position=UDim2.fromOffset(24,82);grid.BackgroundTransparency=1;grid.Parent=card
local layout=Instance.new("UIGridLayout",grid);layout.CellSize=UDim2.fromOffset(136,104);layout.CellPadding=UDim2.fromOffset(8,10);layout.SortOrder=Enum.SortOrder.LayoutOrder
local cells={}
local selected
local detail=UI.Text(card,"",UDim2.new(1,-48,0,28),UDim2.fromOffset(24,307),14);detail.Name="RewardDescription";detail.TextColor3=Color3.fromRGB(232,218,184)
local status=UI.Text(card,"",UDim2.new(.55,-20,0,40),UDim2.fromOffset(24,349),14);status.Name="Status"
local claim=UI.Button(card,"Collect gift",UDim2.new(.45,-28,0,38),UDim2.new(.55,4,0,347),function() if player:GetAttribute("DailyReady") then mining.GameRequest:FireServer("ClaimDaily") end end);claim.Name="Claim";claim.BackgroundColor3=Color3.fromRGB(197,154,72)
local autoDay
local opened=false
local function setOpen(value)
 if opened==value then return end
 opened=value;shade.Visible=value;player:SetAttribute("LocalDailyActive",value)
end
entry.Activated:Connect(function() selected=player:GetAttribute("DailyStage") or 1;setOpen(not opened) end)
local close=UI.Button(card,"×",UDim2.fromOffset(48,48),UDim2.new(1,-56,0,4),function()setOpen(false)end);close.Name="Close";close.TextSize=32
-- This celebration receives exact awarded amounts from the server, never a local estimate.
local rewardShade=Instance.new("TextButton");rewardShade.Name="GiftCelebration";rewardShade.Size=UDim2.fromScale(1,1);rewardShade.Text="";rewardShade.Modal=true;rewardShade.BackgroundColor3=Color3.new(0,0,0);rewardShade.BackgroundTransparency=.35;rewardShade.Visible=false;rewardShade.ZIndex=10;rewardShade.Parent=gui
local rewardCard=Instance.new("Frame");rewardCard.Name="GiftCard";rewardCard.Size=UDim2.fromOffset(420,354);rewardCard.AnchorPoint=Vector2.new(.5,.5);rewardCard.Position=UDim2.fromScale(.5,.5);rewardCard.BackgroundColor3=Color3.fromRGB(26,43,48);rewardCard.BorderSizePixel=0;rewardCard.ZIndex=11;rewardCard.Parent=rewardShade
Instance.new("UICorner",rewardCard).CornerRadius=UDim.new(0,18)
local rewardStroke=Instance.new("UIStroke",rewardCard);rewardStroke.Color=gold;rewardStroke.Transparency=.3
local rewardTitle=UI.Text(rewardCard,"YOUR GIFT IS HERE!",UDim2.new(1,-32,0,32),UDim2.fromOffset(16,14),22);rewardTitle.Font=Enum.Font.GothamBold;rewardTitle.TextColor3=gold;rewardTitle.ZIndex=12
local rewardIcon=UI.Preview(rewardCard,"GoldChest");rewardIcon.Name="RewardIcon";rewardIcon.Size=UDim2.fromOffset(100,86);rewardIcon.Position=UDim2.new(.5,-50,0,49);rewardIcon.ZIndex=12
local rewardXP=UI.Text(rewardCard,"XP",rewardIcon.Size,rewardIcon.Position,40);rewardXP.Name="XPRewardIcon";rewardXP.Font=Enum.Font.GothamBold;rewardXP.TextColor3=Color3.fromRGB(133,192,240);rewardXP.ZIndex=12;rewardXP.Visible=false
local rewardGems=UI.Text(rewardCard,"",rewardIcon.Size,rewardIcon.Position,32);rewardGems.Name="GemReward";rewardGems.Font=Enum.Font.GothamBold;rewardGems.ZIndex=12;rewardGems.Visible=false
local rewardText=UI.Text(rewardCard,"",UDim2.new(1,-48,0,120),UDim2.fromOffset(24,132),17);rewardText.Name="AwardedItems";rewardText.TextColor3=gold;rewardText.ZIndex=12
local pendingText=UI.Text(rewardCard,"",UDim2.new(1,-48,0,36),UDim2.fromOffset(24,252),12);pendingText.Name="PendingSupplies";pendingText.ZIndex=12
local function closeGift()
 rewardShade.Visible=false
 player:SetAttribute("LocalGiftActive",false)
 player:SetAttribute("LocalQuestGiftActive",false)
end
local rewardClose=UI.Button(rewardCard,"Wonderful!",UDim2.new(1,-48,0,42),UDim2.fromOffset(24,298),closeGift);rewardClose.Name="CloseGift";rewardClose.ZIndex=12;rewardClose.BackgroundColor3=Color3.fromRGB(197,154,72)
local function showGift(reward,quest)
 player:SetAttribute("LocalQuestGiftActive",quest)
 player:SetAttribute("LocalGiftActive",true);setOpen(false)
 if not quest then autoDay=player:GetAttribute("DailyCalendarDay") end
 rewardTitle.Text=quest and (reward.Kind=="Gems" and "YOUR PILE OF GEMS!" or "YOUR QUEST CHEST!") or "YOUR GIFT IS HERE!"
 rewardIcon.Visible=reward.Kind=="SmallChest" or reward.Kind=="Chest"
 rewardXP.Visible=reward.Kind=="XP"
 rewardGems.Visible=reward.Kind=="Gems"
 rewardGems.Text=rewardGems.Visible and UI.GemText(compact(reward.Gems),false,true) or ""
 local lines={}
 if reward.XP>0 then table.insert(lines,"+"..compact(reward.XP).." XP") end
 if reward.Coins>0 then table.insert(lines,"◉ +"..compact(reward.Coins).." gold coins") end
 if reward.Kind~="Gems" and (reward.Gems or 0)>0 then table.insert(lines,UI.GemText(compact(reward.Gems),false,true)) end
 if reward.Orbs>0 then table.insert(lines,reward.Orbs.." village teleport orb"..(reward.Orbs==1 and "" or "s")) end
 if reward.Drinks>0 then table.insert(lines,reward.Drinks.." energy drink"..(reward.Drinks==1 and "" or "s")) end
 if reward.Bread>0 then table.insert(lines,reward.Bread.." bread") end
 rewardText.Text=table.concat(lines,"\n")
 pendingText.Text=reward.Pending and "The rest of this reward's supplies are at the item shop for pickup." or (quest and reward.Kind=="Gems" and "" or "A little treasure for your mining empire.")
 rewardShade.Visible=true
 local layer=Instance.new("Frame");layer.Name="GiftConfetti";layer.Size=UDim2.fromScale(1,1);layer.BackgroundTransparency=1;layer.ZIndex=20;layer.Parent=rewardShade
 for i=1,36 do
  local bit=Instance.new("Frame");bit.Size=UDim2.fromOffset(7,11);bit.Position=UDim2.fromScale(math.random(),-.05);bit.Rotation=math.random(360);bit.BackgroundColor3=i%2==0 and gold or Color3.fromRGB(105,183,151);bit.BorderSizePixel=0;bit.ZIndex=20;bit.Parent=layer
  Tween:Create(bit,TweenInfo.new(2+math.random()*2,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.fromScale(math.random(),1.1),Rotation=math.random(-720,720),BackgroundTransparency=1}):Play()
 end
 game:GetService("Debris"):AddItem(layer,4.5)
 local sound=Instance.new("Sound");sound.SoundId="rbxasset://sounds/volume_slider.ogg";sound.Volume=.5;sound.Parent=rewardCard;sound:Play();game:GetService("Debris"):AddItem(sound,3)
end
mining.Feedback.OnClientEvent:Connect(function(_,cue,reward) if (cue=="DailyGift" or cue=="QuestGift") and typeof(reward)=="table" then showGift(reward,cue=="QuestGift") end end)
local function describe(day)
 local reward=Daily.Track[day]
 if reward.Kind=="SmallChest" then return "Small chest: 1 teleport orb, 1 energy drink, 3 bread, XP and gold coins" end
 if reward.Kind=="Chest" then return "Grand chest: 3 teleport orbs, 3 energy drinks, 5 bread, XP and gold coins" end
 return reward.Kind=="XP" and "XP" or UI.GemText(reward.Gems,false,true)
end
for day,reward in Daily.Track do
 local kind=reward.Kind
 local cell=UI.Button(grid,"",UDim2.new(),nil,function() selected=day;detail.Text=describe(day) end);cell.Name="Day"..day;cell.LayoutOrder=day;cell.AutoButtonColor=false
 local heading=UI.Text(cell,"DAY "..day,UDim2.new(1,0,0,20),UDim2.new(),12);heading.Font=Enum.Font.GothamBold
 local caption=UI.Text(cell,"",UDim2.new(1,0,0,21),UDim2.new(0,0,1,-23),11);caption.Name="State"
 local icon
 if kind=="XP" then icon=UI.Text(cell,"XP",UDim2.fromOffset(100,54),UDim2.fromOffset(18,23),30);icon.Font=Enum.Font.GothamBold;icon.TextColor3=Color3.fromRGB(133,192,240)
 elseif kind=="Gems" then
  icon=UI.Text(cell,UI.GemText(reward.Gems,false,true),UDim2.fromOffset(100,54),UDim2.fromOffset(18,23),24);icon.Font=Enum.Font.GothamBold
 else
  icon=UI.Preview(cell,"GoldChest")
  local small=kind=="SmallChest";icon.Size=UDim2.fromOffset(small and 64 or 94,small and 50 or 65);icon.Position=UDim2.fromOffset(small and 36 or 21,small and 28 or 18)
 end
 local veil=Instance.new("Frame");veil.Name="FutureShade";veil.Size=UDim2.fromScale(1,1);veil.BackgroundColor3=Color3.fromRGB(31,37,44);veil.BackgroundTransparency=.35;veil.BorderSizePixel=0;veil.ZIndex=4;veil.Active=false;veil.Parent=cell;Instance.new("UICorner",veil).CornerRadius=UDim.new(0,8)
 local stroke=Instance.new("UIStroke",cell);stroke.Color=gold;stroke.Thickness=2
 cells[day]={Cell=cell,Caption=caption,Veil=veil,Stroke=stroke,Icon=icon,Kind=kind}
end
local introOpened=false
local function update()
 local stage=player:GetAttribute("DailyStage") or 1
 local claimed=player:GetAttribute("DailyClaimed")==true
 local ready=player:GetAttribute("DailyReady")==true
 local remaining=math.max(0,300-(player:GetAttribute("DailySeconds") or 0))
 local time=string.format("%d:%02d",math.floor(remaining/60),remaining%60)
 local blocked=player:GetAttribute("LocalQuestActive") or player:GetAttribute("LocalShopActive") or player:GetAttribute("LocalMerchantActive") or player:GetAttribute("LocalGiftActive") or player:GetAttribute("LocalLevelActive") or player:GetAttribute("LocalSettingsActive") or (player:GetAttribute("LocalTutorialActive") and not (player:GetAttribute("DailyTipTriggered") and not player:GetAttribute("DailyTipSeen")))
 entry.Visible=player:GetAttribute("ProfileReady")==true and not blocked
 if blocked and opened then setOpen(false) end
 local today=player:GetAttribute("DailyCalendarDay")
 if ready and not blocked and autoDay~=today then selected=stage;autoDay=today;setOpen(true) end
 if not blocked and player:GetAttribute("DailyTipTriggered")==true and player:GetAttribute("DailyTipSeen")~=true and not introOpened then introOpened=true;selected=stage;setOpen(true) end
 if not player:GetAttribute("ProfileReady") then introOpened=false;autoDay=nil;setOpen(false);closeGift() end
 countdown.Text=(ready or claimed) and "✓" or time
 entry.BackgroundColor3=ready and Color3.fromRGB(110,88,42) or Color3.fromRGB(49,69,66)
 status.Text=claimed and "Today's gift collected. See you tomorrow!" or ready and "Your five-minute gift is ready!" or "Play for "..time.." more today"
 claim.Text=claimed and "Collected ✓" or ready and "Collect gift" or "Unlocks in "..time
 claim.Active=ready;claim.AutoButtonColor=ready;claim.BackgroundTransparency=ready and 0 or .55
 detail.Text=describe(selected or stage)
 for day,c in cells do
  local done=day<stage or day==stage and claimed
  local current=day==stage and not claimed
  c.Cell.BackgroundColor3=done and Color3.fromRGB(59,105,80) or current and Color3.fromRGB(92,78,48) or Color3.fromRGB(45,51,60)
  c.Veil.Visible=not done and not current
  c.Caption.Text=done and "Claimed ✓" or current and (ready and "Collect!" or "Today's gift") or "Coming soon"
  c.Stroke.Enabled=current;c.Stroke.Transparency=ready and (.2+.3*(.5+.5*math.sin(os.clock()*3))) or .4
 end
end
UI.Responsive(gui,function(_,viewport)
 if viewport.X<100 or viewport.Y<100 then return end
 local hud=UI.HUDLayout(viewport);entry.Position=hud.ActionPosition;entry.Size=hud.ActionSize
 local scale=card:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",card)
 local narrow=viewport.X<600
 local width,height=narrow and 364 or 760,narrow and 412 or 402
 card.Size=UDim2.fromOffset(width,height)
 scale.Scale=math.min(1,(viewport.X-24)/width,(viewport.Y-30)/height)
 title.Text=narrow and "DAILY TREASURES" or "FIVE MINUTES, A LITTLE TREASURE"
 title.TextSize=narrow and 18 or 20
 subtitle.Size=UDim2.new(1,-48,0,narrow and 44 or 26)
 grid.Position=UDim2.fromOffset(24,narrow and 100 or 82)
 grid.Size=UDim2.fromOffset(narrow and 316 or 712,narrow and 190 or 220)
 layout.CellSize=UDim2.fromOffset(narrow and 60 or 136,narrow and 90 or 104)
 layout.CellPadding=UDim2.fromOffset(narrow and 4 or 8,10)
 detail.Position=UDim2.fromOffset(24,narrow and 297 or 307);detail.Size=UDim2.new(1,-48,0,narrow and 44 or 28)
 status.Position=UDim2.fromOffset(24,narrow and 356 or 349)
 claim.Position=UDim2.new(.55,4,0,narrow and 354 or 347)
 for _,cell in cells do
  local small=cell.Kind=="SmallChest"
  local w=narrow and (small and 42 or cell.Kind=="Chest" and 58 or 54) or (cell.Kind=="XP" and 100 or small and 64 or 94)
  local h=narrow and (small and 40 or cell.Kind=="Chest" and 52 or 48) or (cell.Kind=="XP" and 54 or small and 50 or 65)
  cell.Icon.AnchorPoint=Vector2.new(.5,0);cell.Icon.Size=UDim2.fromOffset(w,h)
  cell.Icon.Position=UDim2.new(.5,0,0,narrow and (small and 25 or 20) or (small and 28 or cell.Kind=="XP" and 23 or 18))
  cell.Caption.TextSize=narrow and 9 or 11
  if cell.Kind=="Gems" then cell.Icon.TextSize=narrow and 18 or 24 end
 end
 local rewardScale=rewardCard:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",rewardCard)
 rewardScale.Scale=math.min(1,(viewport.X-24)/420,(viewport.Y-30)/354)
end)
for _,name in {"ProfileReady","DailyStage","DailySeconds","DailyClaimed","DailyReady","DailyCalendarDay","DailyTipTriggered","DailyTipSeen","LocalQuestActive","LocalShopActive","LocalMerchantActive","LocalGiftActive","LocalLevelActive","LocalTutorialActive","LocalSettingsActive"} do player:GetAttributeChangedSignal(name):Connect(update) end
local elapsed=0
player:GetAttributeChangedSignal("GameplayResetVersion"):Connect(function() introOpened=false;autoDay=nil;selected=nil;setOpen(false);closeGift() end)
RunService.Heartbeat:Connect(function(dt) elapsed+=dt;if elapsed>=.1 then elapsed=0;update() end end)
update()
