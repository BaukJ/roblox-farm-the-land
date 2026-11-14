local player=game.Players.LocalPlayer
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(mining.UI)
local Rules=require(mining.QuestRules)
local compact=require(mining.NumberFormat).Compact
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local gold=Color3.fromRGB(238,201,126)
local green=Color3.fromRGB(49,69,66)
local gui=Instance.new("ScreenGui");gui.Name="DailyQuests";gui.DisplayOrder=104;gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local opened=false;local displayedDay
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
for i=1,3 do
 local tick=UI.Text(paper,"✓",UDim2.fromOffset(9,8),UDim2.fromOffset(1,2+(i-1)*8),9);tick.TextColor3=green
 local line=Instance.new("Frame");line.Size=UDim2.fromOffset(9,2);line.Position=UDim2.fromOffset(11,6+(i-1)*8);line.BackgroundColor3=Color3.fromRGB(126,105,70);line.BorderSizePixel=0;line.Parent=paper
end
local caption=UI.Text(entry,"QUESTS",UDim2.new(1,0,0,12),UDim2.new(0,0,1,-13),9);caption.Font=Enum.Font.GothamBold;caption.TextColor3=gold
local badge=UI.Text(entry,"",UDim2.fromOffset(23,23),UDim2.new(1,-20,0,-5),13);badge.Name="ReadyCount";badge.BackgroundTransparency=0;badge.BackgroundColor3=gold;badge.TextColor3=Color3.fromRGB(57,41,21);badge.Font=Enum.Font.GothamBold;badge.ZIndex=3
Instance.new("UICorner",badge).CornerRadius=UDim.new(1,0)
local stroke=Instance.new("UIStroke",entry);stroke.Color=gold;stroke.Thickness=2;stroke.Enabled=false
local shade=Instance.new("TextButton");shade.Name="Backdrop";shade.Size=UDim2.fromScale(1,1);shade.Text="";shade.Modal=true;shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.35;shade.Visible=false;shade.Parent=gui
local card=Instance.new("Frame");card.Name="QuestCard";card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5);card.Size=UDim2.fromOffset(680,600);card.BackgroundColor3=Color3.fromRGB(26,43,48);card.BorderSizePixel=0;card.Parent=shade
Instance.new("UICorner",card).CornerRadius=UDim.new(0,18)
local title=UI.Text(card,"DAILY QUESTS",UDim2.new(1,-80,0,30),UDim2.fromOffset(20,14),22);title.Font=Enum.Font.GothamBold;title.TextColor3=gold
local subtitle=UI.Text(card,"Ten little adventures. Claim them all to unlock your chest!",UDim2.new(1,-40,0,40),UDim2.fromOffset(20,47),14);subtitle.TextWrapped=true
local scroll=Instance.new("ScrollingFrame");scroll.Name="QuestList";scroll.Size=UDim2.new(1,-32,1,-208);scroll.Position=UDim2.fromOffset(16,94);scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0;scroll.ScrollBarThickness=5;scroll.ScrollingDirection=Enum.ScrollingDirection.Y;scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;scroll.CanvasSize=UDim2.new();scroll.Parent=card
local layout=Instance.new("UIListLayout",scroll);layout.Padding=UDim.new(0,8);layout.SortOrder=Enum.SortOrder.LayoutOrder
local cells={}
for i=1,10 do
 local row=Instance.new("Frame");row.Name="Quest"..i;row.Size=UDim2.new(1,-8,0,78);row.BackgroundColor3=Color3.fromRGB(39,56,60);row.BorderSizePixel=0;row.LayoutOrder=i;row.Parent=scroll;Instance.new("UICorner",row).CornerRadius=UDim.new(0,8)
 local text=UI.Text(row,"",UDim2.new(1,-158,0,36),UDim2.fromOffset(12,7),15);text.Name="Description";text.TextWrapped=true;text.TextXAlignment=Enum.TextXAlignment.Left
 local bar=Instance.new("Frame");bar.Name="ProgressBar";bar.Size=UDim2.new(1,-158,0,22);bar.Position=UDim2.fromOffset(12,44);bar.BackgroundColor3=Color3.fromRGB(18,30,34);bar.BorderSizePixel=0;bar.ClipsDescendants=true;bar.Parent=row
 Instance.new("UICorner",bar).CornerRadius=UDim.new(0,5)
 local fill=Instance.new("Frame");fill.Name="Fill";fill.Size=UDim2.fromScale(0,1);fill.BackgroundColor3=gold;fill.BorderSizePixel=0;fill.Parent=bar
 Instance.new("UICorner",fill).CornerRadius=UDim.new(0,5)
 local progress=UI.Text(bar,"",UDim2.fromScale(1,1),UDim2.new(),12);progress.Name="Progress";progress.Font=Enum.Font.GothamBold;progress.TextColor3=Color3.fromRGB(255,248,229);progress.TextStrokeColor3=Color3.fromRGB(39,29,14);progress.TextStrokeTransparency=.15;progress.ZIndex=2
 local hint=UI.Text(row,"",UDim2.new(1,-158,0,14),UDim2.fromOffset(12,68),10);hint.Name="ProgressHint";hint.TextXAlignment=Enum.TextXAlignment.Left;hint.TextColor3=Color3.fromRGB(191,210,207);hint.TextWrapped=true
 local reward=UI.Button(row,"",UDim2.fromOffset(126,52),UDim2.new(1,-138,.5,-26),function() mining.GameRequest:FireServer("ClaimQuest",i,displayedDay) end);reward.Name="Claim";reward.TextSize=14
 cells[i]={Row=row,Text=text,Progress=progress,Bar=bar,Fill=fill,Hint=hint,Button=reward}
end
local chestIcon=UI.Preview(card,"GoldChest");chestIcon.Name="QuestChest";chestIcon.Size=UDim2.fromOffset(65,60);chestIcon.Position=UDim2.new(0,14,1,-103)
local chestText=UI.Text(card,"",UDim2.new(1,-246,0,48),UDim2.new(0,86,1,-102),14);chestText.Name="ChestStatus";chestText.TextWrapped=true;chestText.TextXAlignment=Enum.TextXAlignment.Left;chestText.TextColor3=gold
local chest=UI.Button(card,"",UDim2.fromOffset(146,46),UDim2.new(1,-162,1,-100),function() mining.GameRequest:FireServer("ClaimQuest","Chest",displayedDay) end);chest.Name="ClaimChest";chest.TextSize=14
local reset=UI.Text(card,"",UDim2.new(1,-32,0,24),UDim2.new(0,16,1,-35),12);reset.Name="NewQuestsIn";reset.TextColor3=Color3.fromRGB(191,210,207)
local toast=UI.Text(gui,"",UDim2.fromOffset(340,38),UDim2.new(.5,0,0,55),15);toast.Name="QuestComplete";toast.AnchorPoint=Vector2.new(.5,0);toast.BackgroundColor3=Color3.fromRGB(92,72,35);toast.BackgroundTransparency=.05;toast.TextColor3=gold;toast.Font=Enum.Font.GothamBold;toast.Visible=false;Instance.new("UICorner",toast).CornerRadius=UDim.new(0,8)
local function setOpen(value)
 if value==opened then return end
 opened=value;shade.Visible=value;if value then attention(false) end
 if value then player:SetAttribute("LocalQuestActive",true);player:SetAttribute("LocalDailyActive",true)
 else player:SetAttribute("LocalDailyActive",false);player:SetAttribute("LocalQuestActive",false) end
end
entry.Activated:Connect(function() setOpen(not opened) end)
player:GetAttributeChangedSignal("GameplayResetVersion"):Connect(function() setOpen(false) end)
local close=UI.Button(card,"×",UDim2.fromOffset(48,48),UDim2.new(1,-56,0,4),function()setOpen(false)end);close.Name="Close";close.TextSize=32
UI.DismissOutside(card,function()setOpen(false)end)
local lastDay;local lastReady;local lastChestReady=false;local toastUntil=0
local function update()
 local state=Rules.Decode(player:GetAttribute("DailyQuests"))
 local blocked=player:GetAttribute("LocalShopActive") or player:GetAttribute("LocalMerchantActive") or player:GetAttribute("LocalGiftActive") or player:GetAttribute("LocalLevelActive") or player:GetAttribute("LocalTutorialActive") or player:GetAttribute("LocalSettingsActive") or player:GetAttribute("LocalDailyActive") and not opened
 entry.Visible=player:GetAttribute("ProfileReady")==true and state~=nil and not blocked
 if blocked or not state or not player:GetAttribute("ProfileReady") then setOpen(false) end
 if not state then badge.Visible=false;attention(false);return end
 displayedDay=state.Day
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
  c.Hint.Text=q.Claimed and "Claimed ✓" or q.Kind=="Send" and "Ores are sent when claimed" or q.Kind=="Rest" and (complete and "Energy restored ✓" or "Rest on a bench to restore your energy") or ""
  c.Row.BackgroundColor3=q.Claimed and Color3.fromRGB(37,75,62) or complete and Color3.fromRGB(99,79,39) or Color3.fromRGB(39,56,60)
  c.Button.Text=q.Claimed and "Claimed ✓" or (complete and "Collect\n" or "Reward\n").."◉ "..compact(q.Reward)
  c.Button.Active=complete;c.Button.AutoButtonColor=complete;c.Button.BackgroundColor3=complete and Color3.fromRGB(180,136,58) or green;c.Button.BackgroundTransparency=complete and 0 or .4
 end
 local chestReady=claimed==10 and not state.Chest
 attention(entry.Visible and not opened and (ready>0 or chestReady))
 if lastDay==state.Day and lastReady and (ready>lastReady or chestReady and not lastChestReady) and not blocked then
  toast.Text=chestReady and "Your quest chest is unlocked!" or ready..(ready==1 and " quest ready to collect!" or " quests ready to collect!");toastUntil=os.clock()+4
  local sound=Instance.new("Sound");sound.SoundId="rbxasset://sounds/volume_slider.ogg";sound.Volume=.4;sound.Parent=gui;sound:Play();game:GetService("Debris"):AddItem(sound,3)
 end
 lastDay=state.Day;lastReady=ready;lastChestReady=chestReady
 toast.Visible=os.clock()<toastUntil and not blocked and not opened
 badge.Visible=ready>0 or chestReady;badge.Text=chestReady and "1" or tostring(ready)
 local pulse=.5+.5*math.sin(os.clock()*4)
 stroke.Enabled=ready>0 or chestReady;stroke.Transparency=.1+.5*pulse
 entry.BackgroundColor3=(ready>0 or chestReady) and green:Lerp(Color3.fromRGB(156,115,42),.55+.25*pulse) or green
 caption.Text=state.Chest and "DONE ✓" or "QUESTS"
 chestText.Text=state.Chest and "Chest collected. Well done!" or chestReady and "Your small chest is unlocked!" or (claimed.."/10 rewards claimed\nClaim all ten to unlock the chest")
 chest.Text=state.Chest and "Collected ✓" or (chestReady and "Open chest" or "Chest locked").."\n+"..Rules.ChestGems.." gems"
 chest.Active=chestReady;chest.AutoButtonColor=chestReady;chest.BackgroundColor3=chestReady and Color3.fromRGB(180,136,58) or green
 local remaining=math.max(0,(state.Day+1)*86400-os.time());reset.Text=string.format("New quests in %dh %02dm",math.floor(remaining/3600),math.floor(remaining%3600/60))
end
mining.Feedback.OnClientEvent:Connect(function(_,cue)if cue=="QuestGift" then setOpen(false) end end)
UI.Responsive(gui,function(_,viewport)
 local hud=UI.HUDLayout(viewport);entry.Position=hud.QuestPosition;entry.Size=hud.QuestSize
 local narrow=viewport.X<600;local width=narrow and 364 or 680;local height=narrow and 630 or 600
 card.Size=UDim2.fromOffset(width,height)
 local scale=card:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",card);scale.Scale=math.min(1,(viewport.X-24)/width,(viewport.Y-30)/height)
 for _,c in cells do
  c.Row.Size=UDim2.new(1,-8,0,narrow and 122 or 86)
  c.Text.Size=UDim2.new(1,-(narrow and 116 or 158),0,narrow and 58 or 36);c.Text.TextSize=narrow and 13 or 15
  c.Bar.Position=UDim2.fromOffset(12,narrow and 68 or 44);c.Bar.Size=UDim2.new(1,-(narrow and 116 or 158),0,22);c.Progress.TextSize=narrow and 11 or 12
  c.Hint.Position=UDim2.fromOffset(12,narrow and 93 or 68);c.Hint.Size=UDim2.new(1,-(narrow and 116 or 158),0,narrow and 25 or 16)
  c.Button.Size=UDim2.fromOffset(narrow and 94 or 126,52);c.Button.Position=UDim2.new(1,-(narrow and 104 or 138),.5,-26)
 end
 chestIcon.Size=UDim2.fromOffset(narrow and 44 or 65,55)
 chestText.Position=UDim2.new(0,narrow and 64 or 86,1,-102);chestText.Size=UDim2.new(1,-(narrow and 186 or 246),0,58);chestText.TextSize=narrow and 12 or 14
 chest.Size=UDim2.fromOffset(narrow and 102 or 146,46);chest.Position=UDim2.new(1,-(narrow and 118 or 162),1,-100);chest.TextSize=narrow and 12 or 14
 toast.Size=UDim2.fromOffset(math.min(340,viewport.X-24),38);toast.Position=UDim2.new(.5,0,0,hud.ToastY)
end)
local elapsed=0;Run.Heartbeat:Connect(function(dt)elapsed+=dt;if elapsed>=.1 then elapsed=0;update() end end)
update()
