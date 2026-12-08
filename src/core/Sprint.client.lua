local player=game.Players.LocalPlayer
local Input=game:GetService("UserInputService")
local Actions=game:GetService("ContextActionService")
local RunService=game:GetService("RunService")
local Config=require(game.ReplicatedStorage.Mining.Config)
local UI=require(game.ReplicatedStorage.Mining.UI)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local remote=game.ReplicatedStorage.Mining:WaitForChild("SprintRequest")
local wanted=false
local focused=true
local function automatic() return Progression.Level(player,"AutoRun")>0 and player:GetAttribute("AutoRunEnabled")==true end
local function blocked()
 if not focused or Input:GetFocusedTextBox() or not player:GetAttribute("ProfileReady") or player:GetAttribute("Teleporting") then return true end
 for _,name in {"LocalShopActive","LocalMerchantActive","LocalDailyActive","LocalGiftActive","LocalLevelActive","LocalTutorialActive","LocalSettingsActive"} do if player:GetAttribute(name) then return true end end
 local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 return not h or h.Health<=0
end
local function predictSprint(value)
 if not Config.Features.ClientSprintPrediction then return end
 local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 if not h then return end
 local energy=player:GetAttribute("Energy")
 local running=value and not blocked() and Progression.Level(player,"Run")>0
  and (not Config.Features.Energy or ((energy==nil or energy>0) and player:GetAttribute("EnergyExhausted")~=true))
 local speed=running and Progression.RunSpeed(player) or Progression.WalkSpeed(player)
 if h.WalkSpeed~=speed then h.WalkSpeed=speed end
 if player:GetAttribute("Sprinting")~=running then player:SetAttribute("Sprinting",running) end
end
local function set(value)
 if value and Progression.Level(player,"Run")==0 then return end
 if wanted==value then return end
 wanted=value; predictSprint(value); remote:FireServer(value)
end
Actions:BindAction("Sprint",function(_,state,input)
 if automatic() then return Enum.ContextActionResult.Sink end
 if state==Enum.UserInputState.Begin and not Input:GetFocusedTextBox() and not player:GetAttribute("LocalShopActive") and not player:GetAttribute("LocalMerchantActive") and not player:GetAttribute("LocalDailyActive") and not player:GetAttribute("LocalGiftActive") and not player:GetAttribute("LocalSettingsActive") and not player:GetAttribute("LocalLevelActive") and not player:GetAttribute("LocalTutorialActive") then
  set(true)
 elseif state==Enum.UserInputState.End then
  set(false)
 elseif state==Enum.UserInputState.Cancel then set(false) end
 return Enum.ContextActionResult.Sink
end,true,Enum.KeyCode.LeftShift,Enum.KeyCode.RightShift,Enum.KeyCode.ButtonL3)
Actions:SetTitle("Sprint","Run")
if Config.Features.Crops then UI.TouchActionAroundJump(Actions,"Sprint",90,98,false)
else Actions:SetPosition("Sprint",UDim2.fromScale(.2,.65)) end
local function positionSprint(visible)
 if Config.Features.Crops then UI.TouchActionAroundJump(Actions,"Sprint",90,98,visible)
 else UI.TouchAction(Actions,"Sprint",144,Config.Features.Crops and 134 or 66,visible) end
end
Input.WindowFocusReleased:Connect(function() focused=false;set(false) end)
Input.WindowFocused:Connect(function() focused=true end)
player.CharacterRemoving:Connect(function() set(false) end)
-- The server resets its input state after a spawn; resend even if local intent was already true.
player:GetAttributeChangedSignal("SprintResetSequence"):Connect(function() wanted=nil;predictSprint(false) end)
player:GetAttributeChangedSignal("LocalShopActive"):Connect(function() if player:GetAttribute("LocalShopActive") then set(false) end end)
player:GetAttributeChangedSignal("LocalMerchantActive"):Connect(function() if player:GetAttribute("LocalMerchantActive") then set(false) end end)
for _,name in {"LocalDailyActive","LocalGiftActive","LocalLevelActive","LocalTutorialActive"} do player:GetAttributeChangedSignal(name):Connect(function() if player:GetAttribute(name) then set(false) end end) end
if not Config.Features.Energy then
 local wasAutomatic=false
 RunService.RenderStepped:Connect(function()
  local auto=automatic()
  local available=not blocked()
  if auto then set(available) elseif wasAutomatic then set(false) end
  wasAutomatic=auto
  positionSprint(not auto and Progression.Level(player,"Run")>0 and available)
 end)
 return
end
local gui=Instance.new("ScreenGui"); gui.Name="EnergyHUD"; gui.IgnoreGuiInset=true; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local bar=Instance.new("Frame"); bar.Name="EnergyBar"; bar.Size=UDim2.fromOffset(260,27); bar.Position=UDim2.new(0,12,1,-219); bar.BackgroundColor3=Color3.fromRGB(30,45,43); bar.BorderSizePixel=0; bar.Parent=gui
local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,6); corner.Parent=bar
local fill=Instance.new("Frame"); fill.Name="Fill"; fill.Size=UDim2.fromScale(1,1); fill.BorderSizePixel=0; fill.BackgroundColor3=Color3.fromRGB(97,174,123); fill.Parent=bar; corner:Clone().Parent=fill
local text=Instance.new("TextLabel"); text.Name="EnergyText"; text.Size=UDim2.fromScale(1,1); text.BackgroundTransparency=1; text.Font=Enum.Font.GothamBold; text.TextSize=12; text.TextColor3=Color3.fromRGB(245,241,224); text.ZIndex=3; text.Parent=bar
local crownHolder=Instance.new("Frame");crownHolder.Name="EnergyCrown";crownHolder.Size=UDim2.fromOffset(18,18);crownHolder.BackgroundTransparency=1;crownHolder.ZIndex=4;crownHolder.Parent=bar
local crownRank
local textLimit=Instance.new("UITextSizeConstraint");textLimit.MinTextSize=7;textLimit.MaxTextSize=12;textLimit.Parent=text;text.TextScaled=true
local multiplier=UI.Text(bar,"×1",UDim2.new(0,38,1,0),UDim2.new(1,-42,0,0),12);multiplier.Name="RecoveryMultiplier";multiplier.TextXAlignment=Enum.TextXAlignment.Right;multiplier.Font=Enum.Font.GothamBold;multiplier.TextColor3=Color3.fromRGB(255,223,147);multiplier.ZIndex=5
local benchIcon=Instance.new("Frame");benchIcon.Name="ActiveBench";benchIcon.Size=UDim2.fromOffset(23,23);benchIcon.BackgroundTransparency=1;benchIcon.ZIndex=4;benchIcon.Parent=bar
local benchKind
local function drawBench(stone)
 benchIcon:ClearAllChildren();benchIcon:SetAttribute("BenchType",stone and "Stone" or "Wooden")
 local function piece(name,x,y,w,h,color,angle)
  local p=Instance.new("Frame");p.Name=name;p.Position=UDim2.fromScale(x,y);p.Size=UDim2.fromScale(w,h);p.BackgroundColor3=color;p.BorderSizePixel=0;p.Rotation=angle or 0;p.ZIndex=5;p.Parent=benchIcon;return p
 end
 if stone then
  piece("Left stone foot",.17,.58,.17,.29,Color3.fromRGB(141,142,125));piece("Right stone foot",.68,.58,.17,.29,Color3.fromRGB(141,142,125))
  piece("Stone slab shadow",.05,.43,.91,.2,Color3.fromRGB(129,130,113));piece("Pale stone slab",.04,.35,.92,.2,Color3.fromRGB(205,200,174))
  piece("Stone worn edge",.08,.36,.83,.045,Color3.fromRGB(237,230,203));piece("Stone crack",.64,.39,.035,.14,Color3.fromRGB(157,157,135),22)
 else
  local wood=Color3.fromRGB(183,126,66);local edge=Color3.fromRGB(240,182,103);local iron=Color3.fromRGB(64,70,65)
  for _,x in {.17,.72} do piece("Iron upright",x,.15,.09,.76,iron) end
  for _,y in {.17,.32} do piece("Wooden back slat",.07,y,.86,.12,wood);piece("Slat highlight",.08,y,.83,.025,edge) end
  piece("Wooden seat",.03,.56,.94,.13,wood);piece("Seat highlight",.04,.55,.92,.035,edge)
  for _,x in {.12,.74} do piece("Bench splayed leg",x,.68,.1,.23,iron,x<.5 and 12 or -12) end
 end
end
local Crown=require(game.ReplicatedStorage.Mining.CrownIcon)
local breadIcon=Instance.new("Frame");breadIcon.Name="ActiveBread";breadIcon.Size=UDim2.new(0,62,1,0);breadIcon.Position=UDim2.fromOffset(3,0);breadIcon.BackgroundTransparency=1;breadIcon.ZIndex=4;breadIcon.Parent=bar
 UI.Preview(breadIcon,"Bread")
 local loaf=breadIcon:FindFirstChildOfClass("ViewportFrame");loaf.Size=UDim2.new(0,27,1,0);loaf.Position=UDim2.new();loaf.ZIndex=4;loaf.CurrentCamera.FieldOfView=35
local breadTime=UI.Text(breadIcon,"",UDim2.new(0,34,1,0),UDim2.fromOffset(27,0),11);breadTime.Name="TimeRemaining";breadTime.ZIndex=5;breadTime.Font=Enum.Font.GothamBold;breadTime.TextColor3=Color3.fromRGB(255,216,139);breadTime.TextStrokeTransparency=.4
local cakeIcon=Instance.new("Frame");cakeIcon.Name="ActiveCake";cakeIcon.Size=UDim2.new(0,62,1,0);cakeIcon.Position=UDim2.fromOffset(3,0);cakeIcon.BackgroundTransparency=1;cakeIcon.ZIndex=4;cakeIcon.Parent=bar
UI.Preview(cakeIcon,"Cake")
local cakeViewport=cakeIcon:FindFirstChildOfClass("ViewportFrame");cakeViewport.Size=UDim2.new(0,27,1,0);cakeViewport.Position=UDim2.new();cakeViewport.ZIndex=4;cakeViewport.CurrentCamera.FieldOfView=44
local cakeTime=UI.Text(cakeIcon,"",UDim2.new(0,34,1,0),UDim2.fromOffset(27,0),11);cakeTime.Name="TimeRemaining";cakeTime.ZIndex=5;cakeTime.Font=Enum.Font.GothamBold;cakeTime.TextColor3=Color3.fromRGB(255,216,139);cakeTime.TextStrokeTransparency=.4
local wasAutomatic=false
local shown=Config.Energy.Max
UI.Responsive(gui,function(small,viewport)
 if viewport.X<100 or viewport.Y<100 then return end
 local layout=UI.HUDLayout(viewport)
 bar.AnchorPoint=Vector2.zero;bar.Position=layout.EnergyPosition;bar.Size=layout.EnergySize
 textLimit.MaxTextSize=small and 11 or 12
end)
RunService.RenderStepped:Connect(function(dt)
 local auto=automatic()
 if auto then set(not blocked()) elseif wasAutomatic then set(false) end
 wasAutomatic=auto
 local energy=player:GetAttribute("Energy") or Config.Energy.Max
 local maximum=Progression.MaxEnergy(player)
 shown+=(energy-shown)*math.min(1,dt*14)
 fill.Size=UDim2.fromScale(math.clamp(shown/maximum,0,1),1)
 fill.BackgroundColor3=Color3.fromRGB(97,174,123):Lerp(Color3.fromRGB(210,65,60),math.clamp(1-2*shown/maximum,0,1))
 local cakeRemaining=math.max(0,(player:GetAttribute("CakeUntil") or 0)-os.time())
 local breadRemaining=math.max(0,(player:GetAttribute("BreadUntil") or 0)-os.time())
 local cakeActive=Config.Features.Cake and cakeRemaining>0
 local remaining=cakeActive and cakeRemaining or breadRemaining
 breadIcon.Visible=not cakeActive and breadRemaining>0
 cakeIcon.Visible=cakeActive
 local timeText=string.format("%d:%02d",math.floor(remaining/60),remaining%60)
 breadTime.Text=timeText;cakeTime.Text=timeText
 local rank=player:GetAttribute("WealthCrown") or 0
 if rank~=crownRank then
  crownHolder:ClearAllChildren();if rank>=1 and rank<=3 then Crown.Create(crownHolder,rank) end;crownRank=rank
 end
 crownHolder.Visible=rank>=1 and rank<=3
 local resting=player:GetAttribute("Resting")==true
 local benchBoost=resting and (player:GetAttribute("RestRecoveryMultiplier") or Config.Energy.BenchRegenMultiplier) or 1
 benchIcon.Visible=resting
 local stone=benchBoost==2
 if stone~=benchKind then drawBench(stone);benchKind=stone end
	 local foodMultiplier=cakeActive and Config.FarmCake.RecoveryMultiplier or breadRemaining>0 and Config.Bread.RecoveryMultiplier or 1
	 local boost=benchBoost*foodMultiplier*Progression.CrownSpeed(player)
 multiplier.Text="×"..string.format("%.2f",boost):gsub("0+$",""):gsub("%.$","")
 local tight=bar.AbsoluteSize.X<230
 local left=4
	if breadIcon.Visible or cakeIcon.Visible then
  local width=tight and 26 or 60
	  local activeIcon= cakeIcon.Visible and cakeIcon or breadIcon
	  activeIcon.Position=UDim2.fromOffset(left,0);activeIcon.Size=UDim2.new(0,width,1,0)
  loaf.Size=tight and UDim2.fromOffset(23,18) or UDim2.new(0,27,1,0);loaf.Position=UDim2.fromOffset(0,0)
	  cakeViewport.Size=loaf.Size;cakeViewport.Position=loaf.Position
	  local activeTime=cakeIcon.Visible and cakeTime or breadTime
	  activeTime.Position=UDim2.fromOffset(tight and 0 or 26,tight and 15 or 0);activeTime.Size=tight and UDim2.fromOffset(25,10) or UDim2.new(0,34,1,0);activeTime.TextSize=tight and 8 or 11
  left+=width+2
 end
 if resting then local size=tight and 19 or 23;benchIcon.Position=UDim2.new(0,left,.5,-size/2);benchIcon.Size=UDim2.fromOffset(size,size);left+=size+3 end
 if crownHolder.Visible then local size=tight and 17 or 20;crownHolder.Position=UDim2.new(0,left,.5,-size/2);crownHolder.Size=UDim2.fromOffset(size,size);left+=size+4 end
 local base=Progression.BaseEnergy(player)
 local value=crownHolder.Visible and (math.ceil(energy).." / "..base.." + "..math.ceil(maximum-base)) or (math.ceil(energy).." / "..maximum)
 local right=tight and 31 or 39
 multiplier.Size=UDim2.new(0,right,1,0);multiplier.Position=UDim2.new(1,-right-4,0,0);multiplier.TextSize=tight and 10 or 12
 local available=math.max(1,bar.AbsoluteSize.X-left-right-10)
 text.Text=(available>=170 and "ENERGY " or "")..value
 text.Position=UDim2.fromOffset(left,0);text.Size=UDim2.new(1,-(left+right+10),1,0)
 if energy<=0 and wanted and not auto then set(false) end
 predictSprint(wanted)
 positionSprint(not auto and Progression.Level(player,"Run")>0 and not player:GetAttribute("LocalShopActive") and not player:GetAttribute("LocalMerchantActive") and not player:GetAttribute("LocalDailyActive") and not player:GetAttribute("LocalGiftActive") and not player:GetAttribute("LocalSettingsActive") and not player:GetAttribute("LocalLevelActive") and not player:GetAttribute("LocalTutorialActive"))
 bar.Visible=not player:GetAttribute("LocalShopActive")
end)
