-- Shared procedural spider art; eight independently removable articulated legs.
local Model={}
local function part(parent,name,size,color,shape)
 local p=Instance.new('Part');p.Name=name;p.Size=size;p.Color=color;p.Material=Enum.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
 if shape then p.Shape=shape end;p.Parent=parent;return p
end
function Model.Build(parent,red)
 local model=Instance.new('Model');model.Name=red and 'Crimson stalker' or 'Black forest spider';model.Parent=parent
 local color=red and Color3.fromRGB(126,13,25) or Color3.fromRGB(15,17,23);local scale=red and 1.65 or 1
 local state={Model=model,Scale=scale,Static={},Legs={}}
 local function fixed(name,size,at,c,shape,rotation)
  local p=part(model,name,size*scale,c or color,shape);table.insert(state.Static,{Part=p,Frame=CFrame.new(at*scale)*(rotation or CFrame.new())});return p
 end
 fixed('Velvet abdomen',Vector3.new(2.4,1.75,2.8),Vector3.new(0,.5,.85),nil,Enum.PartType.Ball)
 fixed('Armoured thorax',Vector3.new(1.65,1.1,1.75),Vector3.new(0,.35,-1),nil,Enum.PartType.Ball)
 for _,side in {-1,1} do
  fixed('Pincer',Vector3.new(.4,.45,.8),Vector3.new(side*.48,.05,-1.95),nil,Enum.PartType.Ball)
  for i=1,3 do fixed('Eye',Vector3.new(.18,.18,.12),Vector3.new(side*(.22+(i-1)*.23),.7-(i-1)*.12,-1.8),red and Color3.fromRGB(255,170,43) or Color3.fromRGB(168,28,28),Enum.PartType.Ball) end
  if red then
   fixed('Ivory fang',Vector3.new(.25,.8,.25),Vector3.new(side*.48,-.3,-2.35),Color3.fromRGB(217,202,163),nil,CFrame.Angles(-.45,0,side*.3))
   fixed('Fang tip',Vector3.new(.15,.35,.15),Vector3.new(side*.36,-.7,-2.2),Color3.fromRGB(238,226,191),nil,CFrame.Angles(.6,0,side*.3))
  end
 end
 for i=1,8 do local leg={};for _,entry in {{'Upper leg',.24},{'Lower leg',.16},{'Knee',.32}} do
  leg[entry[1]]=part(model,entry[1]..i,Vector3.new(entry[2],entry[2],entry[2])*scale,color,entry[1]=='Knee' and Enum.PartType.Ball or nil)
 end;state.Legs[i]=leg end
 return state
end
local function segment(p,a,b,width)
 p.Size=Vector3.new(width,width,(b-a).Magnitude);p.CFrame=CFrame.lookAt((a+b)/2,b)
end
function Model.Update(state,frame,count,moving,time,dead)
 local scale=state.Scale;local base=frame*(dead and CFrame.new(0,-.45*scale,0) or CFrame.new(0,math.sin(time*3)*.025,0))
 for _,p in state.Static do p.Part.CFrame=base*p.Frame end
 for i,leg in state.Legs do
  local visible=i<=count
  for _,p in leg do p.Transparency=visible and 0 or 1 end
  if visible then
   local side=i%2==0 and 1 or -1;local row=math.floor((i-1)/2);local z=-1.45+row*.85
   local phase=time*15+row*math.pi+ (side==1 and math.pi or 0);local swing=moving and math.sin(phase)*.48 or 0;local lift=moving and math.max(0,math.cos(phase))*.45 or 0
   local hip=base:PointToWorldSpace(Vector3.new(side*.65,.25,z)*scale)
   local knee=base:PointToWorldSpace(Vector3.new(side*2,1+lift,z+(row-1.5)*.45+swing)*scale)
   local foot=base:PointToWorldSpace(Vector3.new(side*3,-.95+lift,z+(row-1.5)*.9+swing)*scale)
   segment(leg['Upper leg'],hip,knee,.24*scale);segment(leg['Lower leg'],knee,foot,.16*scale);leg.Knee.CFrame=CFrame.new(knee)
  end
 end
end
return Model
