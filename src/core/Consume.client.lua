-- Cosmetic only: the server confirms consumption before any eating/drinking motion.
local player=game.Players.LocalPlayer
local RunService=game:GetService("RunService")
local Audio=require(game.ReplicatedStorage.Mining.Audio)
local cached={}
local current
local function capture(tool)
 if not tool:IsA("Tool") then return end
 local kind=tool:GetAttribute("HotChocolateTool") and "HotChocolate" or tool:GetAttribute("BreadTool") and "Bread" or tool:GetAttribute("CakeTool") and "Cake" or tool:GetAttribute("EnergyDrinkTool") and "EnergyDrink" or tool:GetAttribute("SuperBoostTool") and "SuperBoost"
 local handle=tool:FindFirstChild("Handle")
 if not kind or not handle then return end
 -- Use authored can offsets: ChildAdded may run before equipped physics settles.
 local parts={}
 for _,p in tool:GetDescendants() do if p:IsA("BasePart") then
  local copy=p:Clone();copy:ClearAllChildren();copy.Anchored=true;copy.CanCollide=false;copy.CanTouch=false;copy.CanQuery=false
  table.insert(parts,{Part=copy,Offset=p:GetAttribute("ConsumptionOffset") or handle.CFrame:ToObjectSpace(p.CFrame)})
 end end
 if cached[kind] then for _,entry in cached[kind] do entry.Part:Destroy() end end
 cached[kind]=parts
end
local function stop()
 if not current then return end
 for _,joint in current.Joints do if joint.Part.Parent then joint.Part.C0=joint.Original end end
 for _,p in current.Hidden do if p.Parent then p.LocalTransparencyModifier=0 end end
 current.Model:Destroy();current=nil
end
local function bind(character)
 stop()
 character.ChildAdded:Connect(capture)
 for _,tool in character:GetChildren() do capture(tool) end
end
if player.Character then bind(player.Character) end
player.CharacterAdded:Connect(bind)
player.CharacterRemoving:Connect(stop)
local function play(kind)
 stop()
 local character=player.Character
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 local head=character and character:FindFirstChild("Head")
 local hand=character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
 if not humanoid or humanoid.Health<=0 or not head or not hand or not cached[kind] then return end
 local model=Instance.new("Model");model.Name=kind=="Bread" and "Eating bread" or kind=="Cake" and "Eating cake" or kind=="SuperBoost" and "Eating super-boost" or kind=="HotChocolate" and "Drinking hot chocolate" or "Drinking energy drink";model.Parent=workspace
 local parts={}
 for _,entry in cached[kind] do local p=entry.Part:Clone();p.Parent=model;table.insert(parts,{Part=p,Offset=entry.Offset}) end
 local joints={}
 for _,p in character:GetDescendants() do if p:IsA("Motor6D") and (p.Name=="RightShoulder" or p.Name=="Right Shoulder" or p.Name=="RightElbow") then
  table.insert(joints,{Part=p,Original=p.C0})
 end end
 local hidden={}
 local tool=character:FindFirstChildOfClass("Tool")
 if tool and (tool:GetAttribute("BreadTool") or tool:GetAttribute("CakeTool") or tool:GetAttribute("EnergyDrinkTool") or tool:GetAttribute("HotChocolateTool") or tool:GetAttribute("SuperBoostTool")) then
  for _,p in tool:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier=1;table.insert(hidden,p) end end
 end
 current={Model=model,Parts=parts,Joints=joints,Hidden=hidden,Start=os.clock(),Head=head,Hand=hand,Humanoid=humanoid,Kind=kind}
end
player:GetAttributeChangedSignal("ConsumedSequence"):Connect(function()
 task.defer(function()
  local kind=player:GetAttribute("ConsumedKind")
  if kind~="Bread" and kind~="Cake" and kind~="HotChocolate" and kind~="EnergyDrink" and kind~="SuperBoost" then return end
  local character=player.Character
  local head=character and character:FindFirstChild("Head")
  local humanoid=character and character:FindFirstChildOfClass("Humanoid")
  play(kind)
  if not head or not humanoid then return end
  local function cue(name,delay)
   task.delay(delay,function()
    if player.Character==character and head.Parent and humanoid.Health>0 then Audio.Play(name,head) end
   end)
  end
  if kind=="Bread" or kind=="SuperBoost" then
   cue("BreadChew",.3)
  else
   cue("Gulp",.42)
  end
 end)
end)
RunService.RenderStepped:Connect(function()
 local c=current;if not c then return end
 local elapsed=os.clock()-c.Start
 local length=c.Kind=="EnergyDrink" and 1.8 or 1.4
 if elapsed>=length or not c.Head.Parent or c.Humanoid.Health<=0 then stop();return end
 local lift=math.clamp(elapsed/.35,0,1)*math.clamp((length-elapsed)/.3,0,1)
 lift=lift*lift*(3-2*lift)
 for _,joint in c.Joints do
  local angle=math.rad(joint.Part.Name=="RightElbow" and -55 or 100)*lift
  joint.Part.C0=joint.Original*(joint.Part.Name=="Right Shoulder" and CFrame.Angles(0,0,angle) or CFrame.Angles(angle,0,0))
 end
 local rest=c.Hand.CFrame*CFrame.new(0,-.35,0)
 local mouth=c.Head.CFrame*CFrame.new(.32,-.35,-.65)
 if c.Kind=="HotChocolate" then
  local rim=c.Head.CFrame*CFrame.new(.05,-.32,-.59)*CFrame.Angles(.82,0,0)
  local cup=rest:Lerp(rim*CFrame.new(0,-.39,0),lift)*CFrame.Angles(0,0,math.pi/2)
  for _,entry in c.Parts do entry.Part.CFrame=cup*entry.Offset end
  return
 end
 if c.Kind=="EnergyDrink" then
  -- The can comes up upright, its lid meets the lips, then it tips back so the base rises while you drink.
  local tilt=math.clamp((elapsed-.3)/.35,0,1)*math.clamp((length-.35-elapsed)/.3,0,1)
  tilt=tilt*tilt*(3-2*tilt)
  local gulp=math.sin(math.max(0,elapsed-.65)*9)*.05*tilt
  local angle=math.rad(108)*tilt+gulp
  local head=c.Head.CFrame
  local lid=head.UpVector*math.cos(angle)-head.LookVector*math.sin(angle)
  local lips=head*CFrame.new(0,-.33,-.62)
  local centre=lips.Position-lid*.68
  local start=rest.Position
  local position=start:Lerp(centre,lift)
  local direction=(Vector3.yAxis:Lerp(lid,lift)).Unit
  local side=head.RightVector
  local frame=CFrame.fromMatrix(position,direction,side:Cross(direction),side)
  for _,entry in c.Parts do entry.Part.CFrame=frame*entry.Offset end
  return
 end
 local pose=rest:Lerp(mouth,lift)
 local bob=math.sin(elapsed*18)*.04*lift
 pose=pose*CFrame.new(0,bob,0)*CFrame.Angles(.12*math.sin(elapsed*18)*lift,0,0)
 if c.Kind=="Cake" then pose=pose*CFrame.Angles(0,0,math.pi/2) end
 for _,entry in c.Parts do entry.Part.CFrame=pose*entry.Offset end
 -- Tiny golden crumbs or sugar sparkles make the mouthful visible even on a small screen.
 if elapsed>.4 and elapsed<1.05 and math.floor(elapsed*16)~=(c.Puff or -1) then
  c.Puff=math.floor(elapsed*16)
  local p=Instance.new("Part");p.Name=c.Kind=="Bread" and "Bread crumb" or "Sugar sparkle";p.Shape=Enum.PartType.Ball;p.Size=Vector3.one*.09;p.Color=c.Kind=="Bread" and Color3.fromRGB(232,178,99) or Color3.fromRGB(255,214,220);p.Material=Enum.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CFrame=mouth*CFrame.new(math.random()*.25,-math.random()*.25,-.1);p.Parent=c.Model
  game:GetService("TweenService"):Create(p,TweenInfo.new(.3),{Transparency=1,Position=p.Position+Vector3.new(.1,-.3,0)}):Play()
  game:GetService("Debris"):AddItem(p,.35)
 end
end)
