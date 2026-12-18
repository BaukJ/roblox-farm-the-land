local player=game.Players.LocalPlayer
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(mining.UI)
local Cart=require(mining.MinecartRules)
local Progression=require(mining.Progression)
local Model=require(mining.MinecartModel)
local Run=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local Actions=game:GetService("ContextActionService")
local controls=require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls()
local gui=Instance.new("ScreenGui");gui.Name="Dorin";gui.DisplayOrder=103;gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local shade=Instance.new("TextButton");shade.Name="Backdrop";shade.Size=UDim2.fromScale(1,1);shade.Text="";shade.Modal=true;shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.4;shade.Visible=false;shade.Parent=gui
local card=Instance.new("Frame");card.Name="DorinCard";card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5);card.Size=UDim2.fromOffset(540,380);card.BorderSizePixel=0;card.BackgroundTransparency=UI.ShopPanelTransparency;card.BackgroundColor3=Color3.fromRGB(38,53,48);card.Parent=shade
Instance.new("UICorner",card).CornerRadius=UDim.new(0,14)
local title=UI.Text(card,"DORIN · BAUXITE MINER",UDim2.new(1,-32,0,38),UDim2.fromOffset(16,12),21);title.Font=Enum.Font.GothamBold;title.TextColor3=Color3.fromRGB(255,218,137)
local text=UI.Text(card,"",UDim2.new(1,-40,0,225),UDim2.fromOffset(20,57),18);text.Name="Dialogue"
local opened=false;local dismissed=false;local pending=false;local canAfford=false;local talk;local previousOwner=false
local function close()
 opened=false;shade.Visible=false;dismissed=true;pending=false
 if player:GetAttribute("LocalMerchantKind")=="Dorin" then player:SetAttribute("LocalMerchantActive",false);player:SetAttribute("LocalMerchantKind",nil) end
end
local function open()
 opened=true;shade.Visible=true;player:SetAttribute("LocalMerchantKind","Dorin");player:SetAttribute("LocalMerchantActive",true)
end
UI.DismissOutside(card,close)
local closeButton=UI.Button(card,"Close",UDim2.new(.3,-24,0,60),UDim2.new(0,16,1,-76),close);closeButton.Name="Close"
local buy=UI.Button(card,"",UDim2.new(.7,-24,0,60),UDim2.new(.3,8,1,-76),function()
 if pending or not canAfford then return end
 pending=true;mining.GameRequest:FireServer("BuyMinecart");task.delay(1,function()pending=false end)
end);buy.Name="BuyMinecart"
UI.Responsive(gui,function(_,viewport)
 local width=math.min(540,viewport.X-24);card.Size=UDim2.fromOffset(width,380)
 local scale=card:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",card);scale.Scale=math.min(1,(viewport.Y-24)/380)
 text.TextSize=width<420 and 16 or 18;title.TextSize=width<420 and 18 or 21;buy.TextSize=width<420 and 14 or 17
end)
local hintText=Input.TouchEnabled and "Pushing cart" or "Pushing cart · jump to let go"
local hint=UI.Text(gui,hintText,UDim2.fromOffset(300,30),UDim2.new(.5,-150,1,-145),15);hint.Name="PushHint";hint.TextStrokeTransparency=.25;hint.Visible=false
local ownerRecord
local driveBlocked=false
local driveState
local focused=true
local jumping=Enum.HumanoidStateType.Jumping
local handleDistance=5.25
local maxStepHeight=.9
local floorFilter=RaycastParams.new()
floorFilter.FilterType=Enum.RaycastFilterType.Include;floorFilter.RespectCanCollide=true
local wallFilter=RaycastParams.new()
wallFilter.FilterType=Enum.RaycastFilterType.Exclude;wallFilter.RespectCanCollide=true
local floorMap
Input.WindowFocusReleased:Connect(function() focused=false end)
Input.WindowFocused:Connect(function() focused=true end)

local function horizontal(v)
 return Vector3.new(v.X,0,v.Z)
end
local function stopDriving()
 local s=driveState
 if not s then return end
 driveState=nil
 Actions:UnbindAction("ReleaseMinecart")
 if s.Drive.Parent then s.Drive.PlaneVelocity=Vector2.zero end
 if s.Humanoid.Parent then
  s.Humanoid:SetStateEnabled(jumping,s.CanJump)
  s.Humanoid:Move(Vector3.zero)
 end
end
player.CharacterRemoving:Connect(stopDriving)
player:GetAttributeChangedSignal("PushingMinecart"):Connect(function()
 if not player:GetAttribute("PushingMinecart") then stopDriving() end
end)

local function groundPitch(body,forward)
 local map=workspace:FindFirstChild("MiningValley")
 if not map then return end
 if map~=floorMap then floorMap=map;floorFilter.FilterDescendantsInstances={map} end
 local origin=body.Position+Vector3.yAxis*2
 local axle=forward*2.25
 local down=Vector3.new(0,-6.8,0)
 local front=workspace:Raycast(origin+axle,down,floorFilter)
 local rear=workspace:Raycast(origin-axle,down,floorFilter)
 if front and rear and front.Normal.Y>.55 and rear.Normal.Y>.55 then
  return math.clamp(math.atan2(front.Position.Y-rear.Position.Y,4.5),-.56,.56)
 end
 local contact=(front and front.Normal.Y>.55 and front) or (rear and rear.Normal.Y>.55 and rear)
 if contact then return math.clamp(math.asin(-contact.Normal:Dot(forward)),-.56,.56) end
end

local function lowStepAhead(heading,direction)
 local axle=direction*2.25
 for _,side in {-2.15,2.15} do
  local wheel=heading.Position+axle+heading.RightVector*side
  local floor=workspace:Raycast(wheel,Vector3.new(0,-4,0),floorFilter)
  if not floor or floor.Normal.Y<.65 then continue end
  local edge=workspace:Raycast(floor.Position+Vector3.yAxis*.1,direction*1.65,floorFilter)
  if not edge or math.abs(edge.Normal.Y)>.5 then continue end
  local across=edge.Position+direction*.1
  local aboveTop=Vector3.new(across.X,floor.Position.Y+maxStepHeight+.04,across.Z)
  local top=workspace:Raycast(aboveTop,Vector3.new(0,.12-maxStepHeight-.04,0),floorFilter)
  if top and top.Normal.Y>.65 then
   local rise=top.Position.Y-floor.Position.Y
   if rise<=maxStepHeight then return rise end
  end
 end
end

local function turningWall(heading,turnDirection)
 local normal
 local closest=math.huge
 local axis=Vector3.yAxis*(-turnDirection)
 -- Probe in the direction each corner travels when the cart yaws.
 for _,x in {-2.8,2.8} do for _,z in {-3.05,3.05} do
  local corner=heading:VectorToWorldSpace(Vector3.new(x,0,z))
  local tangent=axis:Cross(corner).Unit
  local origin=heading.Position+corner-Vector3.yAxis*.55
  local hit=workspace:Spherecast(origin,.24,tangent*1.35,wallFilter)
  if hit and math.abs(hit.Normal.Y)<.45 and tangent:Dot(hit.Normal)<-.25 and hit.Distance<closest then
   normal=horizontal(hit.Normal).Unit
   closest=hit.Distance
  end
 end end
 return normal
end

-- The native controller supplies both the movement input and the avatar's ground locomotion.
-- Only the avatar's facing is constrained. Its motion applies no reaction force to the cart.
Run:BindToRenderStep("MinecartDrive",Enum.RenderPriority.Input.Value+1,function(dt)
 local record=ownerRecord
 local body=record and record:FindFirstChild("Body")
 local rig=record and record:FindFirstChild("PushRig")
 local drive=rig and rig:FindFirstChild("Drive")
 local tilt=rig and rig:FindFirstChild("Tilt")
 local facing=rig and rig:FindFirstChild("Facing")
 local character=player.Character
 local h=character and character:FindFirstChildOfClass("Humanoid")
 local root=character and character:FindFirstChild("HumanoidRootPart")
 if not player:GetAttribute("PushingMinecart") or not body or not drive or not tilt or not facing
  or not h or not root or h.Health<=0 or player:GetAttribute("StudioFlying") then stopDriving();return end
 if not driveState or driveState.Drive~=drive or driveState.Humanoid~=h then
  stopDriving()
  driveState={Drive=drive,Humanoid=h,CanJump=h:GetStateEnabled(jumping),Pitch=math.asin(math.clamp(body.CFrame.LookVector.Y,-1,1))}
  wallFilter.FilterDescendantsInstances={character,record}
  wallFilter.CollisionGroup=body.CollisionGroup
  h.Jump=false;h:SetStateEnabled(jumping,false)
  Actions:BindActionAtPriority("ReleaseMinecart",function(_,state)
   if state==Enum.UserInputState.Begin and driveState and not driveState.Releasing and not Input:GetFocusedTextBox() then
    local active=driveState
    active.Releasing=true
    mining.GameRequest:FireServer("ReleaseMinecart")
    task.delay(.3,function()
     if driveState~=active then return end
     mining.GameRequest:FireServer("ReleaseMinecart")
     task.delay(.3,function() active.Releasing=false end)
    end)
   end
   return Enum.ContextActionResult.Sink
  end,true,Enum.ContextActionPriority.High.Value,Enum.KeyCode.Space,Enum.KeyCode.ButtonA)
  Actions:SetTitle("ReleaseMinecart","Let go")
 end
 local s=driveState
 local blocked=driveBlocked or s.Releasing or not focused or Input:GetFocusedTextBox()~=nil
 local move=not blocked and controls:GetMoveVector() or Vector3.zero
 local steer=math.clamp(-move.X,-1,1)
 local throttle=math.clamp(-move.Z,-1,1)
 if math.abs(steer)<.08 then steer=0 end
 if math.abs(throttle)<.08 then throttle=0 end
 local forward=horizontal(body.CFrame.LookVector).Unit
 local yaw=math.atan2(-forward.X,-forward.Z)
 local heading=CFrame.new(body.Position)*CFrame.Angles(0,yaw,0)
 local relative=heading:PointToObjectSpace(root.Position)
 local handle=body.Position-forward*handleDistance
 local offset=horizontal(handle-root.Position)
 local speed=player:GetAttribute("Sprinting") and Progression.RunSpeed(player) or Progression.WalkSpeed(player)
 local pitch=groundPitch(body,forward)
 local turnInput=steer
 local targetSpeed=pitch and throttle*speed*(1-.38*math.abs(steer)) or 0
 if targetSpeed<0 then targetSpeed*=.6 end
 if relative.Z<4.2 then targetSpeed*=.3 end
 local targetVelocity=forward*targetSpeed

 -- Let the cart turn or back toward the player if the avatar is pinned at the handle.
 -- Away from the handle (including initial mount from the side), cap separation.
 if offset.Magnitude>1.75 then
  local right=heading.RightVector
  if targetVelocity:Dot(offset)>0 then targetVelocity*=math.clamp((3-offset.Magnitude)/1.25,0,1) end
  if (-right*steer):Dot(offset)>0 then steer*=math.clamp((3-offset.Magnitude)/1.25,0,1) end
 end
 local turnDirection=math.sign(turnInput)
 if turnDirection~=s.TurnDirection or not pitch or offset.Magnitude>5 then
  s.TurnStall=0;s.WallNormal=nil;s.WallTime=0;s.TurnDirection=turnDirection
 end
 if turnDirection~=0 and pitch and offset.Magnitude<=5 then
  local turningSpeed=-body.AssemblyAngularVelocity.Y*turnDirection
  if s.WallTime>0 then
   s.WallTime=math.max(0,s.WallTime-dt)
  elseif turningSpeed<math.min(.75,math.abs(turnInput)*1.2) then
   s.TurnStall+=dt
   if s.TurnStall>=.15 then
    s.TurnStall=0
    s.WallNormal=turningWall(heading,turnDirection)
    if s.WallNormal then s.WallTime=.42 end
   end
  else
   s.TurnStall=0
  end
 end
 if s.WallTime>0 then
  local away=s.WallNormal
  targetVelocity+=away*(2.6-math.min(0,targetVelocity:Dot(away)))
  targetVelocity*=math.min(1,speed/targetVelocity.Magnitude)
 end
 if steer~=0 then
  s.Heading=yaw-steer*.32
  s.Turning=true
 elseif s.Turning or not s.Heading then
  s.Heading=yaw
  s.Turning=false
 end
 local braking=targetVelocity.Magnitude<.01
 local acceleration=braking and 250 or 58
 local forwardSpeed=targetVelocity:Dot(forward)
 if pitch and math.abs(forwardSpeed)>1 then
  local travelSign=math.sign(forwardSpeed)
  local direction=forward*travelSign
  if body.AssemblyLinearVelocity:Dot(direction)<math.min(math.abs(forwardSpeed)*.75,6) then
   local rise=lowStepAhead(heading,direction)
   if rise then
    -- Taller edges leave the round contact less leverage until it reaches the top.
    acceleration=200+math.max(0,rise-.7)*700
    pitch=math.clamp(pitch+math.atan2(rise,4.5)*travelSign,-.56,.56)
   end
  end
 end
 if pitch then s.Pitch+=(pitch-s.Pitch)*(1-math.exp(-dt*10)) end
 tilt.CFrame=CFrame.Angles(0,s.Heading,0)*CFrame.Angles(s.Pitch,0,0)
 drive.MaxForce=body.AssemblyMass*(acceleration+workspace.Gravity*math.abs(math.sin(s.Pitch)))
 drive.PlaneVelocity=Vector2.new(targetVelocity.X,targetVelocity.Z)
 facing.CFrame=heading.Rotation

 local goal=handle
 local handleVelocity=horizontal(body:GetVelocityAtPosition(handle))
 if relative.Z<4.2 then
  -- Go around the nearest side when the prompt was used from the front or side.
  local side=relative.X<0 and -1 or 1
  goal=heading:PointToWorldSpace(Vector3.new(side*4.3,0,relative.Z< -3.8 and relative.Z or 4.6))
  if math.abs(relative.X)<3.9 and relative.Z<0 then
   goal=heading:PointToWorldSpace(Vector3.new(side*4.3,0,relative.Z))
  end
  handleVelocity=Vector3.zero
 end
 local error=horizontal(goal-root.Position)
 local follow=handleVelocity+(error.Magnitude>.12 and error*7 or Vector3.zero)
 local walking=follow/math.max(h.WalkSpeed,1)
 h.Jump=false
 h:Move(not blocked and walking/math.max(walking.Magnitude,1) or Vector3.zero)
end)

local models={};local elapsed=0;local releasedForMenu=false;local nextMenuRequest=0;local spare
Run.RenderStepped:Connect(function(dt)
 local records=workspace:FindFirstChild("Minecarts");local present={}
 ownerRecord=nil
 if records then for _,record in records:GetChildren() do
  local body=record:FindFirstChild("Body")
  if body then
   local frame=body:GetPivot()
   present[record]=true;local visual=models[record]
   if not visual then visual=Model.Create(workspace);visual.Name="Minecart_"..record.Name;visual:PivotTo(frame);models[record]=visual end
   local owner=game.Players:GetPlayerByUserId(record:GetAttribute("OwnerId") or 0)
   if owner==player then ownerRecord=record end
   if owner==player and not visual.Bed:FindFirstChild("PushCart") then
    local prompt=Instance.new("ProximityPrompt");prompt.Name="PushCart";prompt.ActionText="Push cart";prompt.ObjectText="Minecart";prompt.KeyboardKeyCode=Enum.KeyCode.E;prompt.MaxActivationDistance=8;prompt.RequiresLineOfSight=false;prompt.Parent=visual.Bed
    prompt.Triggered:Connect(function()mining.GameRequest:FireServer("MountMinecart")end)
   end
   local prompt=visual.Bed:FindFirstChild("PushCart")
   if prompt then prompt.Enabled=record:GetAttribute("Mounted")~=true and player:GetAttribute("MinecartPaused")~=true end
   Model.Update(visual,frame,record:GetAttribute("Count") or 0,record:GetAttribute("Ore"),record:GetAttribute("OwnerName"))
  end
 end end
 for record,visual in models do if not present[record] then visual:Destroy();models[record]=nil end end
 local blocked=player:GetAttribute("LocalShopActive") or player:GetAttribute("LocalTutorialActive") or player:GetAttribute("LocalDailyActive") or player:GetAttribute("LocalSantaActive") or player:GetAttribute("LocalGiftActive") or player:GetAttribute("LocalLevelActive") or player:GetAttribute("LocalSettingsActive") or player:GetAttribute("LocalMerchantActive") and (not opened or player:GetAttribute("LocalMerchantKind")~="Dorin")
 local pushing=player:GetAttribute("PushingMinecart")==true
 hint.Visible=pushing and not blocked and not opened
 local paused=(blocked or opened)==true
 driveBlocked=paused
 -- The release action exists only while the cart is being driven.
 if driveState then UI.TouchAction(Actions,"ReleaseMinecart",76,70,pushing and not paused,true) end
 local now=os.clock()
 if paused~=releasedForMenu or (paused~=(player:GetAttribute("MinecartPaused")==true) and now>=nextMenuRequest) then
  mining.GameRequest:FireServer("ReleaseMinecart",paused and "Menu" or "Resume")
  releasedForMenu=paused;nextMenuRequest=now+.3
 end
 elapsed+=dt;if elapsed<.1 then return end;elapsed=0
 local map=workspace:FindFirstChild("MiningValley");local room=map and map:FindFirstChild("ExplorationRooms");room=room and room:FindFirstChild("Copper Cart Hollow")
 local g=room and room:FindFirstChild("Hollow expansion");local dorin=g and g:FindFirstChild("Dorin");local head=dorin and dorin:FindFirstChild("Head")
 local spawn=g and g:GetAttribute("MinecartSpawnFrame")
 if spawn and player:GetAttribute("MinecartOwned")~=true then
  if not spare then spare=Model.Create(workspace);spare.Name="Dorin spare minecart" end
  Model.Update(spare,spawn,0,"Bauxite","Dorin's spare minecart")
 elseif spare then spare:Destroy();spare=nil end
 local c=player.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local root=c and c:FindFirstChild("HumanoidRootPart")
 local distance=root and head and (root.Position-head.Position).Magnitude or math.huge
 local ready=player:GetAttribute("ProfileReady")==true and h and h.Health>0
 if distance>14 then dismissed=false end
 if opened and (not ready or distance>14 or blocked) then close() end
 if not opened and ready and distance<=10 and not dismissed and not blocked then open() end
 if talk and talk.Adornee~=head then talk:Destroy();talk=nil end
 if head and not talk then
  talk=Instance.new("BillboardGui");talk.Name="TalkDorin";talk.Adornee=head;talk.Size=UDim2.fromOffset(105,38);talk.StudsOffsetWorldSpace=Vector3.new(0,3,0);talk.AlwaysOnTop=true;talk.Active=true;talk.MaxDistance=20;talk.Parent=gui
  UI.Button(talk,"Talk",UDim2.fromScale(1,1),UDim2.new(),open)
 end
 if talk then talk.Enabled=ready and distance<=11 and not opened and not blocked or false end
 local owned=player:GetAttribute("MinecartOwned")==true
 if owned and not previousOwner and opened then close() end;previousOwner=owned
 text.Text=owned and "I hope you're making good use of that minecart." or "Hi there, I'm Dorin. I work this bauxite tunnel but I'm taking a break while I get some new torches to light the tunnel.\n\nI've got a spare minecart I'd be willing to give you. If you can bring me 20 Bauxite and 5,000 coins, you can have it."
 buy.Visible=not owned
 local bag=player:FindFirstChild("Inventory");local ore=bag and bag:FindFirstChild("Bauxite")
 local stats=player:FindFirstChild("leaderstats");local cash=stats and stats:FindFirstChild("Cash")
 local n=ore and ore.Value or 0;local coins=cash and cash.Value or 0
 local afford=n>=Cart.Bauxite and coins>=Cart.Price and ready and not pending;canAfford=afford==true
 buy.Text="Buy minecart\n"..math.min(n,20).."/20 Bauxite (bag) · "..math.min(coins,5000).."/5000 coins"
 buy.Active=afford==true;buy.AutoButtonColor=afford==true;buy.BackgroundColor3=afford and Color3.fromRGB(177,133,57) or Color3.fromRGB(79,83,79)
 closeButton.Size=owned and UDim2.new(1,-32,0,60) or UDim2.new(.3,-24,0,60)
end)
