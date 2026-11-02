local player=game.Players.LocalPlayer
local Http=game:GetService("HttpService")
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local Rules=require(mining.WealthRules)
local Format=require(mining.NumberFormat)
local Progression=require(mining.Progression)
local UI=require(mining.UI)
local Crown=require(mining.CrownIcon)
local popupLists={}
local function draw(board,kind,override)
 local sheet=board:FindFirstChild(kind);local gui=override or sheet and sheet:FindFirstChild("Notice");if not gui then return end
 local ok,rows=pcall(Http.JSONDecode,Http,board:GetAttribute(kind.."Rows") or "[]");if not ok then return end
 local self
 for _,row in rows do if row.UserId==player.UserId then self=row;break end end
 if not self and (kind=="Server" or board:GetAttribute("AllTimeAvailable")) and player:GetAttribute("ProfileReady") then
  local stats=player:FindFirstChild("leaderstats");local cash=stats and stats:FindFirstChild("Cash")
  if cash then self={UserId=player.UserId,Name=player.Name,Cash=cash.Value,Level=Progression.PlayerLevel(player)} end
 end
 local visible=Rules.Visible(rows,player.UserId,self)
 if override then gui.Status.Visible=#visible==0;gui.Status.Text=sheet and sheet.Notice.Status.Text or "Loading…" end
 local divider=gui:FindFirstChild("PersonalDivider")
 if not divider then
  divider=Instance.new("Frame");divider.Name="PersonalDivider";divider.BorderSizePixel=0
  divider.BackgroundColor3=override and Color3.fromRGB(244,212,149) or Color3.fromRGB(152,116,70)
  divider.Position=override and UDim2.fromOffset(0,235) or UDim2.fromOffset(18,479)
  divider.Size=UDim2.new(1,override and 0 or -36,0,4);divider.Parent=gui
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
   cell.Money.Text=row and Format.Compact(row.Cash) or ""
   cell.Level.Text=row and (row.Level and tostring(row.Level) or "—") or ""
   cell.BackgroundTransparency=row and row.UserId==player.UserId and .7 or (i%2==0 and .92 or 1)
  end
 end
end
local gui=Instance.new("ScreenGui");gui.Name="Leaderboard";gui.DisplayOrder=105;gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.Parent=player:WaitForChild("PlayerGui")
local opened=false
local shade=Instance.new("TextButton");shade.Name="Backdrop";shade.Size=UDim2.fromScale(1,1);shade.Text="";shade.Modal=true;shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.35;shade.Visible=false;shade.Parent=gui
local card=Instance.new("Frame");card.Name="LeaderboardCard";card.Size=UDim2.fromOffset(620,480);card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5);card.BackgroundColor3=Color3.fromRGB(35,49,47);card.BorderSizePixel=0;card.Parent=shade
Instance.new("UICorner",card).CornerRadius=UDim.new(0,12)
local title=UI.Text(card,"VILLAGE LEADERBOARD",UDim2.new(1,-76,0,44),UDim2.fromOffset(16,8),20);title.Font=Enum.Font.GothamBold;title.TextColor3=Color3.fromRGB(255,220,148)
local function setOpen(value)
 if value==opened then return end
 opened=value;shade.Visible=value;player:SetAttribute("LocalLeaderboardActive",value);player:SetAttribute("LocalDailyActive",value)
end
UI.DismissOutside(card,function()setOpen(false)end)
UI.Button(card,"×",UDim2.fromOffset(40,36),UDim2.new(1,-50,0,10),function()setOpen(false)end)
local selected="Server"
for n,kind in {"Server","AllTime"} do
 UI.Button(card,kind=="Server" and "This server" or "All time",UDim2.new(.5,-24,0,36),UDim2.new((n-1)*.5,16,0,58),function()selected=kind end)
 local list=Instance.new("Frame");list.Name=kind;list.Size=UDim2.new(1,-32,0,280);list.Position=UDim2.fromOffset(16,104);list.BackgroundTransparency=1;list.Parent=card;popupLists[kind]=list
 UI.Text(list,"NAME",UDim2.new(.5,0,0,22),UDim2.new(.1,0,0,0),12)
 UI.Text(list,"LEVEL",UDim2.new(.16,0,0,22),UDim2.new(.6,0,0,0),12)
 UI.Text(list,"COINS",UDim2.new(.24,0,0,22),UDim2.new(.76,0,0,0),12)
 for i=1,6 do
  local cell=Instance.new("Frame");cell.Name="Row"..i;cell.Size=UDim2.new(1,0,0,38);cell.Position=UDim2.fromOffset(0,28+(i-1)*42);cell.BackgroundColor3=Color3.fromRGB(190,148,74);cell.BorderSizePixel=0;cell.Parent=list
  local rank=UI.Text(cell,tostring(i),UDim2.new(.1,0,1,0),UDim2.new(),20)
  rank.Name="Rank"
  if kind=="Server" and i<=3 then
   rank.Text="";local holder=Instance.new("Frame");holder.Size=UDim2.fromOffset(30,30);holder.Position=UDim2.new(.05,-15,.5,-15);holder.BackgroundTransparency=1;holder.Parent=cell;Crown.Create(holder,i)
  end
  local name=UI.Text(cell,"",UDim2.new(.5,-8,1,0),UDim2.new(.1,4,0,0),20);name.Name="PlayerName";name.TextScaled=true;name.TextXAlignment=Enum.TextXAlignment.Left
  local size=Instance.new("UITextSizeConstraint");size.MaxTextSize=20;size.MinTextSize=12;size.Parent=name
  local level=UI.Text(cell,"",UDim2.new(.16,0,1,0),UDim2.new(.6,0,0,0),20);level.Name="Level"
  local money=UI.Text(cell,"",UDim2.new(.24,-6,1,0),UDim2.new(.76,0,0,0),20);money.Name="Money";money.Font=Enum.Font.GothamBold
 end
 local status=UI.Text(list,"Loading…",UDim2.new(1,0,0,80),UDim2.fromOffset(0,100),18);status.Name="Status"
end
local note=UI.Text(card,"Server crown perks\nGold +50% · Silver +30% · Bronze +10%\nSpeed, max energy and energy recovery\nKeep your coins to keep your place!",UDim2.new(1,-32,0,84),UDim2.fromOffset(16,388),14);note.TextColor3=Color3.fromRGB(244,212,149)
UI.Responsive(gui,function(_,viewport)
 local width=math.min(620,viewport.X-24)
 card.Size=UDim2.fromOffset(width,480)
 local scale=card:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",card);scale.Scale=math.min(1,(viewport.Y-24)/480)
 title.TextSize=width<450 and 17 or 20
 note.TextSize=width<450 and 12 or 14
end)
require(mining.VillageClick).Connect(player,function(key)if key=="Leaderboard" then setOpen(true) end end)
while true do
 local map=workspace:FindFirstChild("MiningValley");local board=map and map:FindFirstChild("Village leaderboard")
 if board then
  -- The parchment is display-only; let world clicks reach bench browsing.
  for _,v in board:GetDescendants() do if v:IsA("SurfaceGui") then v.Active=false end end
  draw(board,"Server");draw(board,"AllTime")
  for kind,list in popupLists do list.Visible=selected==kind;draw(board,kind,list) end
  local part=board:FindFirstChild("Leaderboard heading")
  local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
  local blocked=player:GetAttribute("LocalShopActive") or player:GetAttribute("LocalTutorialActive") or player:GetAttribute("LocalMerchantActive") or player:GetAttribute("LocalGiftActive") or player:GetAttribute("LocalLevelActive") or player:GetAttribute("LocalSettingsActive") or player:GetAttribute("LocalDailyActive") and not opened
  if opened and (blocked or not h or h.Health<=0 or not player:GetAttribute("ProfileReady")) then setOpen(false) end
 end
 task.wait(.25)
end
