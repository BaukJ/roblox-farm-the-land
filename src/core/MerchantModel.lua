local Models={}
function Models.Create(kind,frame,parent,farmPedlar)
 local dwarf=kind=="Dwarf"
 local model=Instance.new("Model");model.Name=dwarf and "Gold-bearing dwarf" or "Travelling pedlar"
 model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 local skin=Color3.fromRGB(224,178,135);local coat=dwarf and Color3.fromRGB(64,99,82) or Color3.fromRGB(115,65,125)
 local function part(name,size,offset,color,material)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=frame*CFrame.new(offset);p.Anchored=true
  p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Color=color;p.Material=material or Enum.Material.SmoothPlastic;p.Parent=model;return p
 end
 local scale=dwarf and .77 or farmPedlar and .82 or 1
 if farmPedlar then coat=Color3.fromHex("4B655D") end
 local function body(name,size,offset,color) return part(name,size*scale,offset*scale,color) end
 body("Body",Vector3.new(2.2,2.5,1.3),Vector3.new(0,3.4,0),coat)
 for _,side in ipairs({-1,1}) do
  body("Boot",Vector3.new(.9,1.9,1.1),Vector3.new(side*.58,1,0),Color3.fromRGB(61,46,35))
  body("Arm",Vector3.new(.75,2.3,1),Vector3.new(side*1.5,3.5,0),coat)
  body("Hand",Vector3.new(.8,.65,.8),Vector3.new(side*1.5,2.3,0),skin)
 end
 local head=body("Head",Vector3.new(1.8,1.7,1.6),Vector3.new(0,5.4,0),skin)
 local face=Instance.new("Decal");face.Face=Enum.NormalId.Front;face.Texture="rbxasset://textures/face.png";face.Parent=head
 body("Hat",Vector3.new(2.2,.8,2),Vector3.new(0,6.4,0),coat)
 body("Hat brim",Vector3.new(2.7,.16,2.5),Vector3.new(0,6,0),coat)
 if dwarf then
  body("White beard",Vector3.new(1.6,1.8,.65),Vector3.new(0,4.55,-.9),Color3.fromRGB(213,208,183))
  local wood=Color3.fromRGB(122,77,39);local gold=Color3.fromRGB(244,190,54)
  part("Gold chest",Vector3.new(3,2.6,2.2),Vector3.new(0,3.3,1.8),wood,Enum.Material.WoodPlanks)
  for _,x in ipairs({-1.1,1.1}) do part("Chest band",Vector3.new(.2,2.7,2.3),Vector3.new(x,3.3,1.8),gold,Enum.Material.Metal) end
  part("Open chest lid",Vector3.new(3.1,.25,2.4),Vector3.new(0,5,2.5),wood,Enum.Material.WoodPlanks)
  for i=1,8 do
   local coin=part("Gold coins",Vector3.new(.18,.65,.65),Vector3.new(-.9+(i%3)*.8,4.7+(i%2)*.12,1.2+math.floor((i-1)/3)*.55),gold,Enum.Material.Metal)
   coin.Shape=Enum.PartType.Cylinder;coin.CFrame*=CFrame.Angles(0,0,math.pi/2)
  end
 elseif farmPedlar then
  local leaf=Color3.fromHex("76927A")
  local leather=Color3.fromHex("735142")
  local brass=Color3.fromHex("E3BC69")
  local scarf=Color3.fromHex("C46248")
  body("Waxed canvas pack",Vector3.new(2.2,2.45,1.36),Vector3.new(0,3.6,1.18),leather)
  body("Pack flap",Vector3.new(2.34,.48,1.55),Vector3.new(0,4.72,1.18),leaf)
  local roll=body("Bedroll",Vector3.new(2.39,.64,.65),Vector3.new(0,5.22,1.18),Color3.fromHex("BD9973"))
  roll.Shape=Enum.PartType.Cylinder
  local neck=body("Scarf",Vector3.new(1.83,.35,1.55),Vector3.new(0,4.7,-.06),scarf)
  neck.Shape=Enum.PartType.Ball
  local tail=body("Scarf tail",Vector3.new(.53,.92,.16),Vector3.new(-.62,4.15,-.7),scarf)
  tail.CFrame*=CFrame.Angles(0,0,-.24)
  body("Belt",Vector3.new(2.32,.24,1.4),Vector3.new(0,2.5,0),leather)
  body("Belt clasp",Vector3.new(.43,.34,.12),Vector3.new(0,2.5,-.75),brass)
  body("Coin pouch",Vector3.new(.65,.71,.42),Vector3.new(.73,2.32,-.65),leather).Shape=Enum.PartType.Ball
  for _,side in {-1,1} do
   body("Shoulder strap",Vector3.new(.19,1.78,.12),Vector3.new(side*.69,3.7,-.68),leather)
   body("Boot cuff",Vector3.new(.96,.25,1.15),Vector3.new(side*.58,1.76,0),leather)
   body("Sleeve cuff",Vector3.new(.78,.27,1.02),Vector3.new(side*1.5,2.56,0),leaf)
  end
  body("Hat band",Vector3.new(2.24,.16,2.04),Vector3.new(0,6.18,0),leather)
  local feather=body("Hat feather",Vector3.new(.38,1.09,.12),Vector3.new(.98,6.61,.05),brass)
  feather.Shape=Enum.PartType.Ball;feather.CFrame*=CFrame.Angles(0,0,-.46)
  for _,height in {3.2,3.64,4.08} do
   body("Coat button",Vector3.one*.15,Vector3.new(.07,height,-.68),brass).Shape=Enum.PartType.Ball
  end
  local shared=game.ReplicatedStorage.Mining
  local display=Instance.new("Model")
  display.Name="Display can";display.WorldPivot=CFrame.new()
  require(shared.WateringCanModel).Build(display,.62,true,require(shared.Config).FarmWateringCans.CopperBloomWateringCanUses)
  display:PivotTo(frame*CFrame.new(2.05,1.44,-.25)*CFrame.Angles(0,-.65,-.15))
  display.Parent=model
 else
  body("Supply pack",Vector3.new(2.4,3,1.8),Vector3.new(0,3.8,1.25),Color3.fromRGB(112,80,45))
  for _,x in ipairs({-.7,.7}) do body("Energy flask",Vector3.new(.55,1.4,.55),Vector3.new(x,4.2,2.3),Color3.fromRGB(86,187,164)) end
 end
 local board=Instance.new("BillboardGui");board.Name="MerchantName";board.Size=UDim2.fromOffset(240,64);board.StudsOffset=Vector3.new(0,2.7,0);board.MaxDistance=55;board.Parent=head
 local label=Instance.new("TextLabel");label.BackgroundTransparency=1;label.Size=UDim2.new(1,0,0,32);label.Text=dwarf and "Borin • Gold trader" or "Pip • Travelling pedlar"
 label.TextColor3=Color3.fromRGB(255,224,144);label.TextStrokeTransparency=.35;label.Font=Enum.Font.GothamBold;label.TextSize=16;label.Parent=board
 local timer=label:Clone();timer.Name="MerchantCountdown";timer.Position=UDim2.fromOffset(0,32);timer.Text="";timer.TextSize=15;timer.TextColor3=Color3.fromRGB(245,241,224);timer.Parent=board
 -- The pivot is at the feet, so route heights match the ground.
 model.WorldPivot=frame;model.Parent=parent
 return model
end
function Models.Countdown(model,remaining)
 local timer=model.Head.MerchantName.MerchantCountdown
 timer.Text=remaining>0 and string.format("Leaving in %d:%02d",math.floor(remaining/60),remaining%60) or "Leaving after this visit"
end
return Models
