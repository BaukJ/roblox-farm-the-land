local player=game.Players.LocalPlayer
local Input=game:GetService("UserInputService")
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local Config=require(mining.Config)
local UI=require(mining.UI)
local Clock=require(mining:WaitForChild("EventClock"))
local gui=Instance.new("ScreenGui");gui.Name="StudioDebug";gui.ResetOnSpawn=false;gui.DisplayOrder=120;gui.Enabled=false;gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame");panel.Name="Controls";panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.new(.5,0,.5,-35);panel.BackgroundColor3=UI.Colors.Panel;panel.Parent=gui
UI.Text(panel,"ADMIN",UDim2.new(1,-48,0,34),UDim2.fromOffset(8,0),18)
UI.Button(panel,"X",UDim2.fromOffset(36,30),UDim2.new(1,-42,0,3),function() player:SetAttribute("LocalDebugEnabled",false) end)
local actions=Instance.new("ScrollingFrame");actions.Name="Actions";actions.Position=UDim2.fromOffset(12,40);actions.Size=UDim2.new(1,-24,1,-88);actions.BackgroundTransparency=1;actions.BorderSizePixel=0;actions.CanvasSize=UDim2.new();actions.AutomaticCanvasSize=Enum.AutomaticSize.Y;actions.ScrollingDirection=Enum.ScrollingDirection.Y;actions.ScrollBarThickness=5;actions.Parent=panel
local grid=Instance.new("UIGridLayout");grid.CellPadding=UDim2.fromOffset(8,8);grid.SortOrder=Enum.SortOrder.LayoutOrder;grid.Parent=actions
local actionCount=0
local debugMode
local update
local function addAction(label,action,callback)
 actionCount+=1
 local button=UI.Button(actions,label,UDim2.new(),nil,callback or function()
  if action=="God" or action=="MaxLevel" or action=="LevelUp" then
   local hud=player.PlayerGui:FindFirstChild("MiningHUD")
   local skip=hud and hud:FindFirstChild("SkipLevelUpPopups")
   if skip then skip:Fire(action~="LevelUp") end
  end
  mining.GameRequest:FireServer("Debug",action)
  if Config.FarmMode and action=="God" then player:SetAttribute("LocalDebugEnabled",false) end
 end)
 button.Name=action;button.LayoutOrder=actionCount
 return button
end
local god=addAction("God","God")
god.BackgroundColor3=Color3.fromRGB(238,187,66);god.TextColor3=Color3.fromRGB(42,29,12)
for _,entry in {{"Level up","LevelUp"},{"Level "..Config.MaxPlayerLevel,"MaxLevel"},{"+10,000 energy","Energy"},{Config.FarmMode and "+◉ "..require(game.ReplicatedStorage.Mining.FarmCatalog).FormatCoins(require(game.ReplicatedStorage.Mining.FarmCatalog).AdminCoins()) or "+◉ 100 million","Money"},{"+10,000 Gems","Gems"},{"Best pickaxe","Pickaxe"},{"Ores +1,000 each","Ores"},{"+1 orb","Orb"},{"+1 energy drink","EnergyDrink"},{"All temple upgrades","TempleUpgrades"},{"Max item upgrades","ItemUpgrades"},{"Max warehouse upgrades","WarehouseUpgrades"},{Config.FarmMode and "Skip tutorial" or "Complete tutorial","CompleteTutorial"},{"Summon pedlar","SummonPedlar"},{"Summon gold dwarf","SummonDwarf"}} do
 addAction(entry[1],entry[2])
end
if Config.FarmMode then
 addAction("Warp","Warp")
 addAction("Farm view","FarmView")
 -- Debug mode is local to this player's screen; it never asks the server for anything.
 debugMode=addAction("Debug mode: OFF","DebugMode",function()
  player:SetAttribute("LocalFarmDebug",not player:GetAttribute("LocalFarmDebug"))
 end)
 addAction("Buy ledge","BuyLedge")
 addAction("Rebirth +1","RebirthPlusOne")
 addAction("Rebirth tokens\n+1000","RebirthTokens")
 addAction("Next gate star","FarmGateStar")
 addAction("Item spawn","ItemSpawn")
 addAction("Complete all quests","CompleteQuests")
 addAction("Complete next quest","CompleteNextQuest")
 addAction("+1M Candy Canes","CandyCanes")
end
local fly=addAction("Fly: OFF","Fly")
local armedUntil=0;local reset
reset=addAction("Reset progress","ResetProgress",function()
 if os.clock()<armedUntil then
  armedUntil=0;reset.Text="Resetting…";reset.Active=false;reset.AutoButtonColor=false;mining.GameRequest:FireServer("Debug","ResetConfirm")
  task.delay(6,function()
   if reset.Parent and not reset.Active then reset.Text="Reset progress";reset.Active=true;reset.AutoButtonColor=true end
  end)
 else
  armedUntil=os.clock()+8;reset.Text="Confirm reset • erases progress";mining.GameRequest:FireServer("Debug","ResetProgress")
  local deadline=armedUntil;task.delay(8,function() if armedUntil==deadline then armedUntil=0;reset.Text="Reset progress" end end)
 end
end);reset.BackgroundColor3=Color3.fromRGB(130,60,56)
mining.Feedback.OnClientEvent:Connect(function(message)
 local response=tostring(message)
 if reset.Active==false and (response:match("^Progress reset") or response:match("^No farm") or response:match("^Reset expired")) then
  reset.Text="Reset progress";reset.Active=true;reset.AutoButtonColor=true
 end
end)
UI.Text(panel,"Fly: joystick / WASD • Up / Down\nReset keeps Gems and permanent unlocks",UDim2.new(1,-24,0,42),UDim2.new(0,12,1,-44),12)
local activeEditor
local editors={}
local function addEditor(title,action,order,fields)
 local editor=Instance.new("Frame")
 editor.Name=title.."Popup"
 editor.AnchorPoint=Vector2.new(.5,.5)
 editor.Position=UDim2.fromScale(.5,.5)
 local footer=53+#fields*67
 editor.Size=UDim2.fromOffset(350,footer+68)
 editor.BackgroundColor3=UI.Colors.Panel
 editor.Visible=false
 editor.Parent=gui
 editors[action]=editor
 Instance.new("UICorner",editor).CornerRadius=UDim.new(0,12)
 Instance.new("UIScale",editor)
 UI.Text(editor,title:upper(),UDim2.new(1,-96,0,44),UDim2.fromOffset(16,4),20)
 UI.Button(editor,"Back",UDim2.fromOffset(68,44),UDim2.new(1,-80,0,4),function()
  activeEditor=nil;update()
 end).Name="Back"

 local boxes={}
 for index,field in fields do
  local key,label=field[1],field[2]
  local y=53+(index-1)*67
  UI.Text(editor,label,UDim2.new(1,-32,0,20),UDim2.fromOffset(16,y),15)
  local box=Instance.new("TextBox")
  box.Name=key
  box.Position=UDim2.fromOffset(16,y+22)
  box.Size=UDim2.new(1,-32,0,44)
  box.BackgroundColor3=UI.Colors.Row
  box.TextColor3=UI.Colors.Text
  box.Font=Enum.Font.GothamBold
  box.TextSize=19
  box.ClearTextOnFocus=false
  box.Text=""
  box.Parent=editor
  Instance.new("UICorner",box).CornerRadius=UDim.new(0,7)
  boxes[key]=box
 end
 local result=UI.Text(editor,"",UDim2.new(1,-32,0,20),UDim2.fromOffset(16,footer),13)
 result.Name="Result"
 UI.Button(editor,"Apply",UDim2.new(1,-32,0,44),UDim2.fromOffset(16,footer+20),function()
  local values={}
  for key,box in boxes do
   local value=tonumber(box.Text)
   if not value or value<0 or value%1~=0 then
    result.Text="Enter a whole number in each box."
    return
   end
   values[key]=value
  end
  mining.GameRequest:FireServer("Debug",action,values)
 end).Name="Apply"
 mining.Feedback.OnClientEvent:Connect(function(message,kind)
  if kind==action and activeEditor==action then result.Text=message end
 end)
 addAction(title,action,function()
  for _,field in fields do
   local key,source=field[1],field[3]
   local value=(if source then player:GetAttribute(source) else player.leaderstats.Cash.Value) or 0
   boxes[key].Text=string.format(value>=1e17 and "%.17g" or "%.0f",value)
  end
  result.Text=""
  activeEditor=action;update()
 end).LayoutOrder=order
end
if Config.FarmMode then
 addEditor("Rebirth","SetRebirth",2,{{"Level","Rebirth level","Rebirths"},{"Tokens","Rebirth Tokens (current)","RebirthTokens"}})
 addEditor("Earnings","SetEarnings",3,{
  {"AllTime","All-time earnings","AllTimeEarned"},
  {"Current","Current earnings","RebirthEarned"},
  {"Coins","Current coins"},
 })
end
local dateOpen=false
local datePanel=Instance.new("Frame");datePanel.Name="EventDatePopup";datePanel.AnchorPoint=Vector2.new(.5,.5);datePanel.Position=UDim2.fromScale(.5,.5);datePanel.Size=UDim2.fromOffset(460,364);datePanel.BackgroundColor3=UI.Colors.Panel;datePanel.BorderSizePixel=0;datePanel.Visible=false;datePanel.Parent=gui
Instance.new("UICorner",datePanel).CornerRadius=UDim.new(0,12)
UI.Text(datePanel,"DATE OVERRIDE",UDim2.new(1,-76,0,34),UDim2.fromOffset(16,8),20)
local function closeDate()dateOpen=false;update()end
UI.Button(datePanel,"X",UDim2.fromOffset(36,30),UDim2.new(1,-48,0,10),closeDate).Name="CloseDate"
UI.Text(datePanel,"Current date (UTC)",UDim2.new(1,-32,0,18),UDim2.fromOffset(16,94),13)
local currentDate=UI.Text(datePanel,"",UDim2.new(1,-32,0,27),UDim2.fromOffset(16,114),17);currentDate.Name="CurrentDate"
UI.Text(datePanel,"Date override (UTC)",UDim2.new(1,-32,0,18),UDim2.fromOffset(16,151),13)
local overrideDate=UI.Text(datePanel,"",UDim2.new(1,-32,0,27),UDim2.fromOffset(16,171),17);overrideDate.Name="OverrideDate"
UI.Text(datePanel,"Days ahead (+) / behind (−)",UDim2.new(1,-32,0,20),UDim2.fromOffset(16,208),14)
local days=Instance.new("TextBox");days.Name="DayOffset";days.Size=UDim2.new(1,-152,0,44);days.Position=UDim2.fromOffset(76,237);days.BackgroundColor3=UI.Colors.Row;days.TextColor3=UI.Colors.Text;days.Font=Enum.Font.GothamBold;days.TextSize=20;days.Text="0";days.ClearTextOnFocus=false;days.MultiLine=false;days.Parent=datePanel
Instance.new("UICorner",days).CornerRadius=UDim.new(0,7)
local status=UI.Text(datePanel,"",UDim2.new(1,-32,0,20),UDim2.fromOffset(16,285),12);status.Name="DateValidation"
local months={"Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"}
local function formatDate(now)
 local date=DateTime.fromUnixTimestamp(math.floor(now)):ToUniversalTime()
 return string.format("%02d %s %04d  %02d:%02d:%02d",date.Day,months[date.Month],date.Year,date.Hour,date.Minute,date.Second)
end
local saveDate
local function renderDate()
 local value=tonumber(days.Text);local valid=Clock.ValidDays(value)
 local now=workspace:GetServerTimeNow()
 currentDate.Text=formatDate(now)
 overrideDate.Text=valid and formatDate(now+value*86400) or "—"
 status.Text=valid and "" or "Enter a whole number between -36525 and 36525."
 if saveDate then saveDate.Active=valid;saveDate.AutoButtonColor=valid;saveDate.TextTransparency=valid and 0 or .5 end
end
local function stepDate(delta)
 local value=tonumber(days.Text);if not Clock.ValidDays(value) then value=Clock.Days() end
 days.Text=tostring(math.clamp(value+delta,-Clock.MaxDays,Clock.MaxDays))
end
UI.Button(datePanel,"−",UDim2.fromOffset(44,44),UDim2.fromOffset(16,237),function()stepDate(-1)end).Name="DecreaseDay"
UI.Button(datePanel,"+",UDim2.fromOffset(44,44),UDim2.new(1,-60,0,237),function()stepDate(1)end).Name="IncreaseDay"
UI.Button(datePanel,"Reset date",UDim2.fromOffset(132,34),UDim2.fromOffset(16,50),function()days.Text="0";renderDate()end).Name="ResetDate"
saveDate=UI.Button(datePanel,"Save",UDim2.new(1,-32,0,38),UDim2.fromOffset(16,310),function()
 local value=tonumber(days.Text);if not Clock.ValidDays(value) then return end
 mining.GameRequest:FireServer("Debug","EventDate",value);closeDate()
end);saveDate.Name="SaveDate"
days:GetPropertyChangedSignal("Text"):Connect(renderDate)
-- Crown trial: pick a crown to wear and get its boosts.
local crownOpen=false
local crownPanel=Instance.new("Frame");crownPanel.Name="CrownPopup";crownPanel.AnchorPoint=Vector2.new(.5,.5);crownPanel.Position=UDim2.fromScale(.5,.5)
crownPanel.Size=UDim2.fromOffset(300,292);crownPanel.BackgroundColor3=UI.Colors.Panel;crownPanel.Visible=false;crownPanel.Parent=gui
Instance.new("UICorner",crownPanel).CornerRadius=UDim.new(0,12)
UI.Text(crownPanel,"CROWN",UDim2.new(1,-60,0,34),UDim2.fromOffset(16,8),20)
UI.Button(crownPanel,"X",UDim2.fromOffset(36,30),UDim2.new(1,-48,0,10),function() crownOpen=false;update() end).Name="CloseCrown"
for index,entry in {{"Gold",1,Color3.fromRGB(238,187,66)},{"Silver",2,Color3.fromRGB(196,204,214)},{"Bronze",3,Color3.fromRGB(196,128,72)},{"None",0,Color3.fromRGB(80,84,92)}} do
 local choice=UI.Button(crownPanel,entry[1],UDim2.new(1,-32,0,46),UDim2.fromOffset(16,52+(index-1)*56),function()
  mining.GameRequest:FireServer("Debug","Crown",entry[2]);crownOpen=false;update()
 end)
 choice.Name="Crown"..entry[1];choice.BackgroundColor3=entry[3];choice.TextColor3=entry[2]==0 and UI.Colors.Text or Color3.fromRGB(36,28,14)
end
addAction("Crown","Crown",function()
 if player:GetAttribute("AdminEnabled")~=true then return end
 crownOpen=true;update()
end)
addAction("Date override","DateOverride",function()
 if player:GetAttribute("AdminEnabled")~=true then return end
 days.Text=tostring(Clock.Days());dateOpen=true;renderDate();update()
end)
local dateElapsed=0;game:GetService("RunService").Heartbeat:Connect(function(dt)
 dateElapsed+=dt;if dateElapsed<.2 then return end;dateElapsed=0
 if datePanel.Visible then renderDate() end
end)
update=function()
 gui.Enabled=player:GetAttribute("AdminEnabled")==true
 local visible=gui.Enabled and player:GetAttribute("LocalDebugEnabled")==true
 if not visible then dateOpen=false;crownOpen=false;activeEditor=nil end
 panel.Visible=visible and not dateOpen and not crownOpen and not activeEditor;datePanel.Visible=visible and dateOpen;crownPanel.Visible=visible and crownOpen and not dateOpen
 for action,editor in editors do editor.Visible=visible and activeEditor==action end
 fly.Text=player:GetAttribute("StudioFlying") and "Fly: ON • stop" or "Fly: OFF"
 if not panel.Visible then armedUntil=0;reset.Text="Reset progress" end
end
for _,attribute in {"AdminEnabled","LocalDebugEnabled","StudioFlying"} do player:GetAttributeChangedSignal(attribute):Connect(update) end
Input.InputBegan:Connect(function(input,processed)
 if not processed and input.KeyCode==Enum.KeyCode.L and not Input:GetFocusedTextBox() and player:GetAttribute("AdminEnabled") then player:SetAttribute("LocalDebugEnabled",not player:GetAttribute("LocalDebugEnabled")) end
end)
if Config.FarmMode then
 local allowed={Crown=true,CompleteQuests=true,CompleteNextQuest=true,FarmGateStar=true,ItemSpawn=true,God=true,SetRebirth=true,SetEarnings=true,RebirthPlusOne=true,RebirthTokens=true,BuyLedge=true,Warp=true,FarmView=true,DebugMode=true,ResetProgress=true,CompleteTutorial=true,Fly=true,Money=true,Gems=true,CandyCanes=true,Orb=true,SummonPedlar=true}
 actionCount=0
 for _,entry in actions:GetChildren() do
  if entry:IsA("GuiButton") then
   entry.Visible=allowed[entry.Name]==true
   if entry.Visible then actionCount+=1 end
  end
 end
end
UI.Responsive(gui,function(_,viewport)
 if viewport.X<100 or viewport.Y<200 then return end
 local width=math.min(700,viewport.X-20)
 local columns=math.clamp(math.floor(width/130),2,5)
 local contentHeight=math.ceil(actionCount/columns)*60-8
 panel.Size=UDim2.fromOffset(width,math.min(contentHeight+88,viewport.Y-100))
 grid.FillDirectionMaxCells=columns
 grid.CellSize=UDim2.fromOffset(math.floor((width-24-5-(columns-1)*8)/columns),52)
 local dateScale=datePanel:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",datePanel)
 dateScale.Scale=math.clamp(math.min(1,(viewport.Y-32)/364,(viewport.X-24)/460),.1,1)
 for _,editor in editors do
  editor.UIScale.Scale=math.min(1,(viewport.Y-32)/editor.Size.Y.Offset,(viewport.X-24)/editor.Size.X.Offset)
 end
end)
update()

-- Debug mode: every ledge of the player's farm is labelled with its number and how far it rises.
if Config.FarmMode then
 local Plots=require(mining.FarmPlots)
 local labels=Instance.new("Folder");labels.Name="LedgeLabels";labels.Parent=gui
 local function refresh()
  labels:ClearAllChildren()
  local on=player:GetAttribute("LocalFarmDebug")==true
  debugMode.Text="Debug mode: "..(on and "ON" or "OFF")
  if not on then return end
  local map=workspace:FindFirstChild(Config.WorldName);local farms=map and map:FindFirstChild("Farms")
  local slot=player:GetAttribute("FarmSlot");local farm=farms and slot and farms:FindFirstChild(slot)
  if not farm then return end
  for ledge,ids in Plots.Terraces do
   -- The stem of the T belongs to ledge 4 but runs through the rows of ledges 5-8; label ledge 4 on its own rows.
   local first=math.huge
   for _,id in ids do
    local tile=Plots.Tiles[id]
    if tile.Row<=12 or ledge~=4 then first=math.min(first,tile.Row) end
   end
   local centre=Plots.Tiles[Plots.Index[first..":0"] or 0]
   local spots={}
   if centre and centre.Terrace==ledge then spots={centre} else
    for _,x in {-2,2} do
     local id=Plots.Index[first..":"..x]
     if id and Plots.Tiles[id].Terrace==ledge then table.insert(spots,Plots.Tiles[id]) end
    end
   end
   for _,tile in spots do
    local cell=farm:FindFirstChild("Plot "..Plots.Index[tile.Row..":"..tile.X])
    local top=cell and cell:FindFirstChild("PlotSurface")
    if top then
     local board=Instance.new("BillboardGui");board.Name="Ledge "..ledge;board.Adornee=top;board.AlwaysOnTop=true
     board.Size=UDim2.fromOffset(130,46);board.StudsOffset=Vector3.new(0,3,0);board.Parent=labels
     local rise=ledge==1 and "ground" or "+"..Plots.Rise(ledge)
     local text=UI.Text(board,string.format("LEDGE %d\n%s (height %g)",ledge,rise,math.floor(tile.Height*100+.5)/100),UDim2.fromScale(1,1),UDim2.new(),15)
     text.Font=Enum.Font.GothamBold;text.TextColor3=Color3.fromRGB(255,240,160);text.TextStrokeTransparency=0
     text.BackgroundColor3=Color3.new(0,0,0);text.BackgroundTransparency=.4
    end
   end
  end
 end
 for _,attribute in {"LocalFarmDebug","FarmSlot"} do player:GetAttributeChangedSignal(attribute):Connect(refresh) end
 task.defer(refresh)
end
