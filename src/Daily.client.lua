local player=game.Players.LocalPlayer
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(mining.UI)
local Daily=require(mining.DailyRewards)
local RunService=game:GetService("RunService")
local gui=Instance.new("ScreenGui");gui.Name="DailyRewards";gui.DisplayOrder=105;gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local gold=Color3.fromRGB(238,201,126)
local entry=UI.Button(gui,"Daily rewards",UDim2.new(.24,0,0,25),UDim2.new(1,-12,0,54),function() end);entry.Name="OpenDaily";entry.AnchorPoint=Vector2.new(1,0);entry.TextSize=11;entry.BackgroundColor3=Color3.fromRGB(49,69,66)
local shade=Instance.new("TextButton");shade.Name="Backdrop";shade.Size=UDim2.fromScale(1,1);shade.Text="";shade.Modal=true;shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.35;shade.Visible=false;shade.Parent=gui
local card=Instance.new("Frame");card.Name="DailyCard";card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5);card.Size=UDim2.fromOffset(760,402);card.BackgroundColor3=Color3.fromRGB(26,43,48);card.BorderSizePixel=0;card.Parent=shade
Instance.new("UICorner",card).CornerRadius=UDim.new(0,18)
local outline=Instance.new("UIStroke",card);outline.Color=gold;outline.Transparency=.4
local title=UI.Text(card,"FIVE MINUTES, A LITTLE TREASURE",UDim2.new(1,-80,0,32),UDim2.fromOffset(24,12),20);title.Font=Enum.Font.GothamBold;title.TextColor3=gold
UI.Text(card,"Visit for five minutes each day. Miss a day, and a fresh journey begins!",UDim2.new(1,-48,0,26),UDim2.fromOffset(24,46),14)
local grid=Instance.new("Frame");grid.Name="Track";grid.Size=UDim2.fromOffset(712,220);grid.Position=UDim2.fromOffset(24,82);grid.BackgroundTransparency=1;grid.Parent=card
local layout=Instance.new("UIGridLayout",grid);layout.CellSize=UDim2.fromOffset(136,104);layout.CellPadding=UDim2.fromOffset(8,10);layout.SortOrder=Enum.SortOrder.LayoutOrder
local cells={}
local selected
local detail=UI.Text(card,"",UDim2.new(1,-48,0,28),UDim2.fromOffset(24,307),14);detail.Name="RewardDescription";detail.TextColor3=Color3.fromRGB(232,218,184)
local status=UI.Text(card,"",UDim2.new(.55,-20,0,40),UDim2.fromOffset(24,349),14);status.Name="Status"
local claim=UI.Button(card,"Collect gift",UDim2.new(.45,-28,0,38),UDim2.new(.55,4,0,347),function() mining.GameRequest:FireServer("ClaimDaily") end);claim.Name="Claim";claim.BackgroundColor3=Color3.fromRGB(197,154,72)
local opened=false
local function setOpen(value)
 opened=value;shade.Visible=value;player:SetAttribute("LocalDailyActive",value)
end
entry.Activated:Connect(function() selected=player:GetAttribute("DailyStage") or 1;setOpen(not opened) end)
UI.Button(card,"×",UDim2.fromOffset(32,32),UDim2.new(1,-43,0,12),function() setOpen(false) end).Name="Close"
local function describe(day)
 local kind=Daily.Track[day]
 if kind=="SmallChest" then return "Small chest: 1 teleport orb, 1 energy drink, 3 bread, XP and gold coins" end
 if kind=="Chest" then return "Grand chest: 3 teleport orbs, 3 energy drinks, 5 bread, XP and gold coins" end
 return kind=="XP" and "A boost of XP, matched to your level when collected" or "Gold coins, matched to your level when collected"
end
for day,kind in Daily.Track do
 local cell=UI.Button(grid,"",UDim2.new(),nil,function() selected=day;detail.Text=describe(day) end);cell.Name="Day"..day;cell.LayoutOrder=day;cell.AutoButtonColor=false
 local heading=UI.Text(cell,"DAY "..day,UDim2.new(1,0,0,20),UDim2.new(),12);heading.Font=Enum.Font.GothamBold
 local caption=UI.Text(cell,"",UDim2.new(1,0,0,21),UDim2.new(0,0,1,-23),11);caption.Name="State"
 local icon
 if kind=="XP" then icon=UI.Text(cell,"XP",UDim2.fromOffset(100,54),UDim2.fromOffset(18,23),30);icon.Font=Enum.Font.GothamBold;icon.TextColor3=Color3.fromRGB(133,192,240)
 else
  icon=UI.Preview(cell,kind=="Coins" and "Coin" or "GoldChest")
  local small=kind=="SmallChest";icon.Size=UDim2.fromOffset(small and 64 or 94,small and 50 or 65);icon.Position=UDim2.fromOffset(small and 36 or 21,small and 28 or 18)
 end
 local veil=Instance.new("Frame");veil.Name="FutureShade";veil.Size=UDim2.fromScale(1,1);veil.BackgroundColor3=Color3.fromRGB(31,37,44);veil.BackgroundTransparency=.35;veil.BorderSizePixel=0;veil.ZIndex=4;veil.Active=false;veil.Parent=cell;Instance.new("UICorner",veil).CornerRadius=UDim.new(0,8)
 local stroke=Instance.new("UIStroke",cell);stroke.Color=gold;stroke.Thickness=2
 cells[day]={Cell=cell,Caption=caption,Veil=veil,Stroke=stroke}
end
local autoDay
local introOpened=false
local function update()
 local stage=player:GetAttribute("DailyStage") or 1
 local claimed=player:GetAttribute("DailyClaimed")==true
 local ready=player:GetAttribute("DailyReady")==true
 local remaining=math.max(0,300-(player:GetAttribute("DailySeconds") or 0))
 local time=string.format("%d:%02d",math.floor(remaining/60),remaining%60)
 local blocked=player:GetAttribute("LocalShopActive") or player:GetAttribute("LocalMerchantActive")
 local gameInterface=player.PlayerGui:FindFirstChild("GameInterface")
 local toast=gameInterface and gameInterface:FindFirstChild("Toast")
 entry.Visible=player:GetAttribute("ProfileReady")==true and not blocked and not (toast and toast.Visible)
 if blocked and opened then setOpen(false) end
 local today=player:GetAttribute("DailyCalendarDay")
 if ready and not blocked and autoDay~=today then selected=stage;autoDay=today;setOpen(true) end
 if not blocked and player:GetAttribute("DailyTipTriggered")==true and player:GetAttribute("DailyTipSeen")~=true and not introOpened then introOpened=true;selected=stage;setOpen(true) end
 if not player:GetAttribute("ProfileReady") then introOpened=false;autoDay=nil;setOpen(false) end
 entry.Text=ready and "Daily gift ready!" or claimed and "Daily rewards ✓" or "Daily gift · "..time
 status.Text=claimed and "Today's gift collected. See you tomorrow!" or ready and "Your five-minute gift is ready!" or "Play for "..time.." more today"
 claim.Text=claimed and "Collected ✓" or ready and "Collect day "..stage or "Unlocks in "..time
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
 local scale=card:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",card)
 scale.Scale=math.min(1,(viewport.X-24)/760,(viewport.Y-30)/402)
end)
for _,name in {"ProfileReady","DailyStage","DailySeconds","DailyClaimed","DailyReady","DailyCalendarDay","DailyTipTriggered","DailyTipSeen","LocalShopActive","LocalMerchantActive"} do player:GetAttributeChangedSignal(name):Connect(update) end
local elapsed=0
RunService.Heartbeat:Connect(function(dt) elapsed+=dt;if elapsed>=.1 then elapsed=0;update() end end)
update()
