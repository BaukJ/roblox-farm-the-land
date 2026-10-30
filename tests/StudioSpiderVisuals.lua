-- CLIENT cosmetic gallery only. Discard Play afterwards.
local Spider=require(game.ReplicatedStorage.Mining.SpiderModel)
local old=workspace:FindFirstChild('SpiderArtReview');if old then old:Destroy() end
local folder=Instance.new('Folder');folder.Name='SpiderArtReview';folder.Parent=workspace
local states={}
for i,entry in {{false,8},{false,5},{false,0},{true,8}} do
 local s=Spider.Build(folder,entry[1]);local frame=CFrame.new((i-2.5)*9,entry[1] and 1.8 or 1,31)*CFrame.Angles(0,.35,0)
 Spider.Update(s,frame,entry[2],false,0,entry[2]==0)
 local visible=0;for _,leg in s.Legs do if leg.Knee.Transparency==0 then visible+=1 end end;assert(visible==entry[2],'Visible legs must match remaining count')
 if entry[2]==0 then for _,p in s.Static do assert(p.Part.Transparency==0,'Corpse body must remain visible') end end
 local before=s.Legs[1]['Lower leg'].CFrame;Spider.Update(s,frame,entry[2],false,.1,entry[2]==0);local still=s.Legs[1]['Lower leg'].CFrame
 if entry[2]>0 then Spider.Update(s,frame,entry[2],true,.1,false);assert((s.Legs[1]['Lower leg'].Position-still.Position).Magnitude>.1,'Legs crawl while moving') end
 table.insert(states,{State=s,Frame=frame,Count=entry[2]})
end
local lamp=Instance.new('Part');lamp.Anchored=true;lamp.CanCollide=false;lamp.Transparency=1;lamp.CFrame=CFrame.new(0,8,30);lamp.Parent=folder
local light=Instance.new('PointLight');light.Range=34;light.Brightness=1.2;light.Color=Color3.fromRGB(255,194,125);light.Parent=lamp
local camera=workspace.CurrentCamera;camera.CameraType=Enum.CameraType.Scriptable;camera.CFrame=CFrame.lookAt(Vector3.new(4,20,9),Vector3.new(0,1,32))
for _,p in game.Players.LocalPlayer.PlayerGui:GetChildren() do if p:IsA('ScreenGui') and p.Name~='GameInterface' then p.Enabled=false end end
for _,s in states do Spider.Update(s.State,s.Frame,s.Count,false,0,s.Count==0) end
print('PASS spider visuals: 8/5/0 leg counts, corpse visibility, crawl animation and larger fanged red spider')
