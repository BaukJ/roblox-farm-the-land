-- Loose rubble is visual only. The separate smooth full-height seal owns collision.
local Rockfall={}
function Rockfall.Populate(parent,frame)
 local n=0
 local function stone(x,y,z,size,tier)
  n+=1
  local p=Instance.new("Part");p.Name="Fallen boulder";p.Shape=Enum.PartType.Ball
  p.Size=size;p.CFrame=frame*CFrame.new(x,y,z)*CFrame.Angles((n%3-1)*.12,n*.81,(n%5-2)*.08)
  p.Color=Color3.fromRGB(126+n%4*8,133+n%4*7,130+n%4*6);p.Material=Enum.Material.Rock
  p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p:SetAttribute("RubbleTier",tier);p.Parent=parent
  -- Dark seams sit on actual rock faces, rather than floating across an empty wall.
  for _,side in {-1,1} do
   local crack=Instance.new("Part");crack.Name="Boulder fracture";crack.Size=Vector3.new(.09,size.Y*.28,.035)
   crack.CFrame=p.CFrame*CFrame.new(0,0,side*(size.Z/2+.025))*CFrame.Angles(0,0,n%2==0 and .5 or -.5)
   crack.Color=Color3.fromRGB(46,44,37);crack.Material=Enum.Material.Slate
   crack.Anchored=true;crack.CanCollide=false;crack.CanTouch=false;crack.CanQuery=false;crack:SetAttribute("CrackStage",1+n%4);crack.Parent=parent
  end
 end
 for row=0,2 do
  local count=5-row
  for i=1,count do
   local x=(i-(count+1)/2)*6.4
   stone(x,3.2+row*5,((i+row)%2==0 and -1 or 1)*1.3,Vector3.new(7.7+(i%2),6.4+row*.6,7.2+(i%3)*.45),row)
  end
 end
 for _,side in {-1,1} do for i=1,6 do
  stone((i-3.5)*5.1,.85+(i%2)*.3,side*(4.8+(i%3)*.5),Vector3.new(2.5+(i%3)*.7,1.7+(i%2),2.7),0)
 end end
end
function Rockfall.Update(model,hits,clear)
 for _,p in model:GetChildren() do if p:IsA("BasePart") then
  local stage=p:GetAttribute("CrackStage")
  p.Transparency=clear and 1 or stage and (hits>=stage and 0 or 1) or 0
 end end
end
return Rockfall
