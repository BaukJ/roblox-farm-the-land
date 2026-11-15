local World={}

function World.Install(winter,template)
 if not winter then return end
 local scene=winter:FindFirstChild("Santa and sleigh")
 if not scene then
  if not template then return end
  scene=template:Clone()
  scene.Parent=winter
 end
 local team=scene:FindFirstChild("Sleigh team")
 if team then
  for _,part in team:GetDescendants() do
   if part:IsA("BasePart") and part.Transparency<1 then
    part:SetAttribute("SantaDecoration",nil)
    part.CanCollide=true
    part.CanQuery=true
   end
  end
 end
 return scene
end

return World
