-- Isolated actor and receipt-free preview: never changes a real player's profile.
assert(game:GetService("RunService"):IsStudio())
local serviceModule=game.ServerScriptService.TeleportCrystals:Clone();serviceModule.Name="TeleportIsolatedTest"
serviceModule.Source=serviceModule.Source:gsub('local Profiles=require%(script.Parent.ProfileStore%)','local Profiles={Save=function()return true end}')
serviceModule.Source=serviceModule.Source:gsub('local Drinks=require%(script.Parent.DrinkTools%)','local Drinks={Equipped=function(p)return p.Character:FindFirstChildOfClass("Tool")end,Deliver=function()end}')
serviceModule.Parent=game.ServerScriptService
local Service=require(serviceModule)
local created={};local ok,message=pcall(function()
 for i=1,20 do
  local pile=assert(Service.Spawn(),"No grass spawn found");table.insert(created,pile)
  assert(game:GetService("CollectionService"):HasTag(pile,"DroppedItem"),"Needs normal five-minute expiry")
  local params=RaycastParams.new();params.RespectCanCollide=true
  local hit=workspace:Raycast(pile.Position+Vector3.new(0,3,0),Vector3.new(0,-8,0),params)
  assert(hit and hit.Instance.Name=="Meadow" and hit.Material==Enum.Material.Grass,"Pickup must be over grass")
  pile:Destroy()
 end
 local model=Instance.new("Model");model.Name="Isolated crystal traveller";model.Parent=workspace;table.insert(created,model)
 local root=Instance.new("Part");root.Name="HumanoidRootPart";root.CanCollide=false;root.Size=Vector3.new(2,2,1);root.CFrame=CFrame.new(100,4,170);root.Parent=model;model.PrimaryPart=root
 local humanoid=Instance.new("Humanoid");humanoid.RequiresNeck=false;humanoid.Parent=model
 local tool=Instance.new("Tool");tool.RequiresHandle=false;tool:SetAttribute("TeleportCrystalTool",true);tool.Parent=model
 local attrs=Instance.new("Folder");table.insert(created,attrs);attrs:SetAttribute("ProfileReady",true);attrs:SetAttribute("TeleportCrystals",2)
 local p={Parent=true,Character=model}
 function p:GetAttribute(k)return attrs:GetAttribute(k)end;function p:SetAttribute(k,v)attrs:SetAttribute(k,v)end
 local message=Service.Use(p);assert(root.Anchored and p:GetAttribute("TeleportCrystals")==2,message)
 task.wait(2.5)
 assert(not root.Anchored and p:GetAttribute("TeleportCrystals")==2 and p:GetAttribute("TeleportOrbTwoCharges")==1,"First trip spends one charge")
 Service.Use(p);task.wait(2.5)
 assert(p:GetAttribute("TeleportCrystals")==2 and p:GetAttribute("TeleportOrbOneCharge")==1,"Second trip leaves one charge")
 Service.Use(p);task.wait(2.5)
 assert(not root.Anchored and p:GetAttribute("TeleportCrystals")==1 and p:GetAttribute("TeleportOrbOneCharge")==0 and p:GetAttribute("TeleportOrbTwoCharges")==0,"Third trip expires just one orb")
 local spawn=workspace.MiningValley.CampSpawn
 local arrival=p:GetAttribute("TeleportFXPosition");assert(p:GetAttribute("TeleportPhase")=="Arrive")
 assert((Vector3.new(arrival.X,0,arrival.Z)-Vector3.new(spawn.Position.X,0,spawn.Position.Z)).Magnitude<.1,"Wrong destination")
 require(game.ServerScriptService.PlayerPosition).Cleanup(p)
 print("STUDIO_CRYSTAL_PASS:20 grass spawns, default expiry tag, native actor teleport to CampSpawn, three charges, third-use expiry and anchor released")
end)
for _,p in created do p:Destroy() end;serviceModule:Destroy();assert(ok,message)
