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
local function set(value)
 if value and Progression.Level(player,"Run")==0 then return end
 if wanted==value then return end
 wanted=value; remote:FireServer(value)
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
Actions:SetTitle("Sprint","Run"); Actions:SetPosition("Sprint",UDim2.fromScale(.2,.65))
Input.WindowFocusReleased:Connect(function() focused=false;set(false) end)
Input.WindowFocused:Connect(function() focused=true end)
player.CharacterRemoving:Connect(function() set(false) end)
-- The server resets its input state after a spawn; resend even if local intent was already true.
player:GetAttributeChangedSignal("SprintResetSequence"):Connect(function() wanted=nil end)
player:GetAttributeChangedSignal("LocalShopActive"):Connect(function() if player:GetAttribute("LocalShopActive") then set(false) end end)
player:GetAttributeChangedSignal("LocalMerchantActive"):Connect(function() if player:GetAttribute("LocalMerchantActive") then set(false) end end)
for _,name in {"LocalDailyActive","LocalGiftActive","LocalLevelActive","LocalTutorialActive"} do player:GetAttributeChangedSignal(name):Connect(function() if player:GetAttribute(name) then set(false) end end) end
local gui=Instance.new("ScreenGui"); gui.Name="EnergyHUD"; gui.IgnoreGuiInset=true; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local bar=Instance.new("Frame"); bar.Name="EnergyBar"; bar.Size=UDim2.fromOffset(260,27); bar.Position=UDim2.new(0,12,1,-219); bar.BackgroundColor3=Color3.fromRGB(30,45,43); bar.BorderSizePixel=0; bar.Parent=gui
local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,6); corner.Parent=bar
local fill=Instance.new("Frame"); fill.Name="Fill"; fill.Size=UDim2.fromScale(1,1); fill.BorderSizePixel=0; fill.BackgroundColor3=Color3.fromRGB(97,174,123); fill.Parent=bar; corner:Clone().Parent=fill
local text=Instance.new("TextLabel"); text.Name="EnergyText"; text.Size=UDim2.fromScale(1,1); text.BackgroundTransparency=1; text.Font=Enum.Font.GothamBold; text.TextSize=12; text.TextColor3=Color3.fromRGB(245,241,224); text.ZIndex=3; text.Parent=bar
local crownHolder=Instance.new("Frame");crownHolder.Name="EnergyCrown";crownHolder.Size=UDim2.fromOffset(18,18);crownHolder.BackgroundTransparency=1;crownHolder.ZIndex=4;crownHolder.Parent=bar
local crownRank
local Crown=require(game.ReplicatedStorage.Mining.CrownIcon)
local breadIcon=Instance.new("Frame");breadIcon.Name="ActiveBread";breadIcon.Size=UDim2.new(0,62,1,0);breadIcon.Position=UDim2.fromOffset(3,0);breadIcon.BackgroundTransparency=1;breadIcon.ZIndex=4;breadIcon.Parent=bar
 UI.Preview(breadIcon,"Bread")
 local loaf=breadIcon:FindFirstChildOfClass("ViewportFrame");loaf.Size=UDim2.new(0,27,1,0);loaf.Position=UDim2.new();loaf.ZIndex=4;loaf.CurrentCamera.FieldOfView=35
local breadTime=UI.Text(breadIcon,"",UDim2.new(0,34,1,0),UDim2.fromOffset(27,0),11);breadTime.Name="TimeRemaining";breadTime.ZIndex=5;breadTime.Font=Enum.Font.GothamBold;breadTime.TextColor3=Color3.fromRGB(255,216,139);breadTime.TextStrokeTransparency=.4
local wasAutomatic=false
local shown=Config.Energy.Max
UI.Responsive(gui,function(small,viewport)
 if viewport.X<100 or viewport.Y<100 then return end
 local layout=UI.HUDLayout(viewport)
 bar.AnchorPoint=Vector2.zero;bar.Position=layout.EnergyPosition;bar.Size=layout.EnergySize
 text.TextSize=small and 11 or 12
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
 local remaining=math.max(0,(player:GetAttribute("BreadUntil") or 0)-os.time())
 breadIcon.Visible=remaining>0
 breadTime.Text=string.format("%d:%02d",math.floor(remaining/60),remaining%60)
 local rank=player:GetAttribute("WealthCrown") or 0
 if rank~=crownRank then
  crownHolder:ClearAllChildren();if rank>=1 and rank<=3 then Crown.Create(crownHolder,rank) end;crownRank=rank
 end
 crownHolder.Visible=rank>=1 and rank<=3
 local base=Progression.BaseEnergy(player)
 local value=rank>=1 and rank<=3 and (math.ceil(energy).." / "..base.." + "..math.ceil(maximum-base)) or (math.ceil(energy).." / "..maximum)
 text.Text="ENERGY "..value..(player:GetAttribute("Resting") and ("  •  RESTING ×"..tostring(player:GetAttribute("RestRecoveryMultiplier") or 10)) or player:GetAttribute("Sprinting") and "  •  RUNNING" or auto and "  •  AUTO-RUN" or UI.Compact(gui) and "" or Progression.Level(player,"Run")==0 and "" or "  •  Hold Shift: run")
 if breadIcon.Visible and bar.AbsoluteSize.X<400 then text.Text="ENERGY "..value end
 local inset=breadIcon.Visible and 68 or 0
 text.Size=UDim2.new(1,-inset,1,0)
 if crownHolder.Visible then
  text.Text="ENERGY "..value;crownHolder.Position=UDim2.new(0,inset+(bar.AbsoluteSize.X-inset)/2+text.TextBounds.X/2-7,.5,-9);text.Position=UDim2.fromOffset(inset-11,0)
 else text.Position=UDim2.fromOffset(inset,0) end
 if energy<=0 and wanted and not auto then set(false) end
 UI.TouchAction(Actions,"Sprint",144,66,not auto and Progression.Level(player,"Run")>0 and not player:GetAttribute("LocalShopActive") and not player:GetAttribute("LocalMerchantActive") and not player:GetAttribute("LocalDailyActive") and not player:GetAttribute("LocalGiftActive") and not player:GetAttribute("LocalSettingsActive") and not player:GetAttribute("LocalLevelActive") and not player:GetAttribute("LocalTutorialActive"))
 bar.Visible=not player:GetAttribute("LocalShopActive")
end)
