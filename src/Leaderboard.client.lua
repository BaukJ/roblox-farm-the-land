local player=game.Players.LocalPlayer
local Http=game:GetService("HttpService")
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local Rules=require(mining.WealthRules)
local Format=require(mining.NumberFormat)
local Progression=require(mining.Progression)
local Farm=require(mining.Config).FarmMode and require(mining.FarmCatalog)
local coins=Farm and Farm.FormatCoins or Format.Compact
local UI=require(mining.UI)
local Crown=require(mining.CrownIcon)
local popupLists={}
local function drawBoard(board,kind)
 local sheet=board:FindFirstChild(kind);local gui=sheet and sheet:FindFirstChild("Notice");if not gui then return end
 local ok,rows=pcall(Http.JSONDecode,Http,board:GetAttribute(kind.."Rows") or "[]");if not ok then return end
 local self
 for _,row in rows do if row.UserId==player.UserId then self=row;break end end
 if not self and (kind=="Server" or board:GetAttribute("AllTimeAvailable")) and player:GetAttribute("ProfileReady") then
  local stats=player:FindFirstChild("leaderstats");local cash=stats and stats:FindFirstChild("Cash")
  if Farm then
   self={UserId=player.UserId,Name=player.Name,Earned=kind=="Server" and (player:GetAttribute("RebirthEarned") or 0) or (player:GetAttribute("AllTimeEarned") or 0),Level=player:GetAttribute("Rebirths") or 0}
  elseif cash then self={UserId=player.UserId,Name=player.Name,Cash=cash.Value,Level=Progression.PlayerLevel(player)} end
 end
 local visible=Rules.Visible(rows,player.UserId,self)
 local divider=gui:FindFirstChild("PersonalDivider")
 if not divider then
  divider=Instance.new("Frame");divider.Name="PersonalDivider";divider.BorderSizePixel=0
  divider.BackgroundColor3=Color3.fromRGB(152,116,70)
  divider.Position=UDim2.fromOffset(18,479)
  divider.Size=UDim2.new(1,-36,0,4);divider.Parent=gui
 end
 divider.Visible=visible[6]~=nil
 for i=1,6 do
  local cell=gui:FindFirstChild("Row"..i);local row=visible[i]
  if cell then
   cell.Visible=row~=nil
   if cell:FindFirstChild("Rank") then
    cell.Rank.Text=(kind=="Server" and i<=3) and "" or (row and row.Rank and tostring(row.Rank) or "—")
   end
   cell.PlayerName.Text=row and row.Name or ""
   cell.Money.Text=row and (Farm and (row.Earned~=nil and coins(row.Earned) or "—") or coins(row.Cash)) or ""
   cell.Level.Text=row and (row.Level and tostring(row.Level) or "—") or ""
   cell.BackgroundTransparency=row and row.UserId==player.UserId and .7 or (i%2==0 and .92 or 1)
  end
 end
end
local gui=Instance.new("ScreenGui");gui.Name="Leaderboard";gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.DisplayOrder=105;gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.Parent=player:WaitForChild("PlayerGui")
local wood=Color3.fromRGB(104,67,39)
local trim=Color3.fromRGB(157,111,62)
local ink=Color3.fromRGB(66,45,29)
local parchment=Color3.fromRGB(240,224,187)
local gold=Color3.fromRGB(255,231,177)
local opened=false
local shade=Instance.new("TextButton");shade.Name="Backdrop";shade.Size=UDim2.fromScale(1,1);shade.Text="";shade.Modal=true;shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.35;shade.Visible=false;shade.Parent=gui
local card=Instance.new("Frame");card.Name="LeaderboardCard";card.Size=UDim2.fromOffset(620,480);card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5);card.BackgroundColor3=wood;card.BorderSizePixel=0;card.Parent=shade
card.ClipsDescendants=true
local border=Instance.new("UIStroke",card)
border.Color=trim;border.Thickness=5
for i=0,7 do
 local plank=Instance.new("Frame")
 plank.Name="Oak plank";plank.Size=UDim2.new(1,0,0,59);plank.Position=UDim2.fromOffset(0,i*60)
 plank.BackgroundColor3=wood:Lerp(trim,(i%3)*.14);plank.BorderSizePixel=0;plank.ZIndex=1;plank.Parent=card
 local grain=Instance.new("UIGradient",plank)
 grain.Rotation=90
 grain.Color=ColorSequence.new({
  ColorSequenceKeypoint.new(0,Color3.fromRGB(235,222,204)),
  ColorSequenceKeypoint.new(.14,Color3.new(1,1,1)),
  ColorSequenceKeypoint.new(.9,Color3.fromRGB(222,198,172)),
  ColorSequenceKeypoint.new(1,Color3.fromRGB(174,143,114)),
 })
end
local title=UI.Text(card,"VILLAGE LEADERBOARD",UDim2.new(1,-76,0,44),UDim2.fromOffset(16,8),20);title.Font=Enum.Font.GothamBold;title.TextColor3=gold
local function setOpen(value)
 if value==opened then return end
 opened=value;shade.Visible=value;player:SetAttribute("LocalLeaderboardActive",value);player:SetAttribute("LocalDailyActive",value)
 if value then mining.GameRequest:FireServer("OpenLeaderboard") end
end
UI.DismissOutside(card,function()setOpen(false)end)
player:GetAttributeChangedSignal("GameplayResetVersion"):Connect(function()setOpen(false)end)
local close=UI.Button(card,"×",UDim2.fromOffset(40,36),UDim2.new(1,-50,0,10),function()setOpen(false)end)
close.BackgroundColor3=trim;close.TextColor3=gold
local tabs={}
local selected="Server"
local tabNotes={}
local function selectTab(kind)
 selected=kind
 for key,tab in tabs do
  tab.BackgroundColor3=key==kind and parchment or trim
  tab.TextColor3=key==kind and ink or gold
  popupLists[key].Visible=key==kind
 end
end
local function columns(parent,height,y)
 local rank=UI.Text(parent,"#",UDim2.new(.13,0,0,height),UDim2.fromOffset(0,y),13)
 local name=UI.Text(parent,"PLAYER",UDim2.new(.48,-8,0,height),UDim2.new(.13,4,0,y),14)
 local level=UI.Text(parent,Farm and "REBIRTHS" or "LEVEL",UDim2.new(.15,0,0,height),UDim2.new(.61,0,0,y),13)
 local money=UI.Text(parent,Farm and "EARNED" or "COINS",UDim2.new(.24,-4,0,height),UDim2.new(.76,0,0,y),14)
 name.TextXAlignment=Enum.TextXAlignment.Left
 for _,label in {rank,name,level,money} do label.TextColor3=ink end
 return rank,name,level,money
end
for n,kind in {"Server","AllTime"} do
 tabs[kind]=UI.Button(card,Farm and (kind=="Server" and "Server earnings" or "All-time earnings") or (kind=="Server" and "This server" or "All time"),UDim2.new(.5,-20,0,42),UDim2.new((n-1)*.5,16,0,55),function() selectTab(kind) end)
 if Farm then
  local explanation=UI.Text(card,kind=="Server" and "Resets after rebirth" or "Doesn't reset after rebirth",UDim2.new(.5,-14,0,17),UDim2.new((n-1)*.5,8,0,98),11)
  explanation.TextColor3=gold
  tabNotes[kind]=explanation
 end
 local list=Instance.new("Frame")
 list.Name=kind;list.Size=UDim2.new(1,-32,0,Farm and 298 or 308);list.Position=UDim2.fromOffset(16,Farm and 118 or 108);list.BackgroundColor3=parchment;list.BorderSizePixel=0;list.Parent=card
 popupLists[kind]=list
 local header=Instance.new("Frame")
 header.Size=UDim2.new(1,-8,0,28);header.BackgroundColor3=Color3.fromRGB(218,191,142);header.BorderSizePixel=0;header.Parent=list
 Instance.new("UICorner",header).CornerRadius=UDim.new(0,6)
 columns(header,28,0)
 local scroll=UI.Scroll(list,UDim2.new(1,0,1,-34),UDim2.fromOffset(0,34))
 scroll.Name="Rows";scroll.ScrollingDirection=Enum.ScrollingDirection.Y
 scroll.ScrollBarImageColor3=trim;scroll.VerticalScrollBarInset=Enum.ScrollBarInset.Always
 scroll.UIListLayout.Padding=UDim.new(0,4)
 local status=UI.Text(list,"Loading…",UDim2.new(1,0,0,70),UDim2.fromOffset(0,90),16);status.Name="Status";status.TextColor3=ink
end
selectTab(selected)
local rendered={}
local function drawPopup(board,kind,list)
 local payload=board:GetAttribute(kind.."Rows") or "[]"
 local sheet=board:FindFirstChild(kind)
 local status=sheet and sheet.Notice.Status.Text or "Loading…"
 list.Status.Text=status
 if rendered[kind]==payload then return end
 local ok,rows=pcall(Http.JSONDecode,Http,payload)
 if not ok then return end
 rendered[kind]=payload
 local scroll=list.Rows
 local position=scroll.CanvasPosition
 UI.Clear(scroll)
 list.Status.Visible=#rows==0
 for i,row in rows do
  local own=row.UserId==player.UserId
  local cell=UI.Row(scroll,38)
  cell.Name="Row"..i;cell.LayoutOrder=i;cell.Size=UDim2.new(1,0,0,38)
  cell.BackgroundColor3=own and Color3.fromRGB(221,189,126) or (i%2==0 and Color3.fromRGB(231,211,170) or parchment)
  local rank,name,level,money=columns(cell,38,0)
  rank.Text=row.RankKnown==false and "—" or tostring(i)
  if kind=="Server" and i<=3 then
   rank.Text=""
   local holder=Instance.new("Frame")
   holder.Size=UDim2.fromOffset(24,24);holder.Position=UDim2.new(.065,-12,.5,-12);holder.BackgroundTransparency=1;holder.Parent=cell
   Crown.Create(holder,i)
  end
  name.Text=row.Name;name.Font=own and Enum.Font.GothamBold or Enum.Font.Gotham
  name.TextTruncate=Enum.TextTruncate.AtEnd
  level.Text=row.Level and tostring(row.Level) or "—"
  money.Text=Farm and (row.Earned~=nil and coins(row.Earned) or "—") or coins(row.Cash);money.Font=Enum.Font.GothamBold
 end
 scroll.CanvasPosition=position
end
local note=UI.Text(card,"Server crown perks  ·  Gold +50%   Silver +30%   Bronze +10%\n"..(Farm and "Movement speed" or "Speed, max energy and energy recovery"),UDim2.new(1,-32,0,50),UDim2.fromOffset(16,421),14);note.TextColor3=gold
UI.Responsive(gui,function(_,viewport)
 local width=math.min(620,viewport.X-24)
 card.Size=UDim2.fromOffset(width,480)
 local scale=card:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",card);scale.Scale=math.min(1,(viewport.Y-24)/480)
 title.TextSize=width<450 and 17 or 20
 note.TextSize=width<450 and 12 or 14
 if Farm then
  for _,tab in tabs do tab.TextSize=width<450 and 13 or 15 end
  for _,explanation in tabNotes do explanation.TextSize=width<450 and 9 or 11 end
 end
end)
require(mining.VillageClick).Connect(player,function(key)if key=="Leaderboard" then setOpen(true) end end)
local promptAnchor,prompt
local function updatePrompt(board,enabled)
 local sheet=board and board:FindFirstChild("Server")
 local frame=board and board:GetAttribute("BoardFrame")
 if promptAnchor and promptAnchor.Parent~=sheet then
  promptAnchor:Destroy()
  promptAnchor,prompt=nil,nil
 end
 if not sheet or not frame then return end
 if not prompt then
  promptAnchor=Instance.new("Attachment")
  promptAnchor.Name="LeaderboardInteraction"
  promptAnchor.Position=sheet.CFrame:PointToObjectSpace(frame:PointToWorldSpace(Vector3.new(0,4,-1)))
  prompt=Instance.new("ProximityPrompt")
  prompt.Name="OpenLeaderboard"
  prompt.ActionText="Open"
  prompt.ObjectText="Leaderboard"
  prompt.KeyboardKeyCode=Enum.KeyCode.E
  prompt.MaxActivationDistance=6
  prompt.RequiresLineOfSight=false
  prompt.Triggered:Connect(function()
   if prompt.Enabled then setOpen(true);prompt.Enabled=false end
  end)
  prompt.Parent=promptAnchor
  promptAnchor.Parent=sheet
 end
 prompt.Enabled=enabled
end
while true do
 local map=workspace:FindFirstChild("MiningValley");local board=map and map:FindFirstChild("Village leaderboard")
 local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 local blocked=player:GetAttribute("LocalShopActive") or player:GetAttribute("LocalTutorialActive") or player:GetAttribute("LocalMerchantActive") or player:GetAttribute("LocalGiftActive") or player:GetAttribute("LocalLevelActive") or player:GetAttribute("LocalSettingsActive") or player:GetAttribute("LocalDailyActive") and not opened
 local available=not blocked and h and h.Health>0 and player:GetAttribute("ProfileReady")==true
 if Farm then updatePrompt(board,available and not opened or false) end
 if opened and not available then setOpen(false) end
 if board then
  -- The parchment is display-only; let world clicks reach bench browsing.
  for _,v in board:GetDescendants() do if v:IsA("SurfaceGui") then v.Active=false end end
  drawBoard(board,"Server");drawBoard(board,"AllTime")
  if opened then drawPopup(board,selected,popupLists[selected]) end
 end
 task.wait(.25)
end
