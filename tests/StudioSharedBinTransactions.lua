-- EDIT or server Play. Synthetic wallet/rig, isolated bin records; no real player/profile changes.
assert(game:GetService('RunService'):IsStudio())
local host=Instance.new('Folder');host.Name='BinAcceptance';host.Parent=workspace
local clone=game.ServerScriptService.SharedBinService:Clone();clone.Parent=game.ServerScriptService
local ok,err=xpcall(function()
 local Service=require(clone);local Config=require(game.ReplicatedStorage.Mining.Config)
 local Progression=require(game.ReplicatedStorage.Mining.Progression)
 local rig=Instance.new('Model');rig.Parent=host
 local root=Instance.new('Part');root.Name='HumanoidRootPart';root.Anchored=true;root.CanCollide=false;root.Transparency=1;root.Position=Vector3.new(-31,3.18,143);root.Parent=rig
 local human=Instance.new('Humanoid');human.Parent=rig
 local p={Character=rig,attributes={ProfileReady=true,XP=Progression.XPForLevel(100),Bread=3}}
 function p:GetAttribute(k)return self.attributes[k]end
 function p:SetAttribute(k,v)self.attributes[k]=v end
 function p:FindFirstChild(k)return self[k]end
 for _,name in {'Inventory','Pickaxes','Miners'} do local folder=Instance.new('Folder');folder.Name=name;folder.Parent=host;p[name]=folder end
 for _,ore in Config.InventoryOreOrder do local v=Instance.new('IntValue');v.Name=ore;v.Parent=p.Inventory end
 assert(Service.Near(p)=='BinLeft','Physical bin range/sight failed')
 assert(select(2,Service.Transfer(p,'Deposit','Bread',2,100)) and p:GetAttribute('Bread')==1)
 p:SetAttribute('XP',0);assert(not select(2,Service.Transfer(p,'Take','1',1,101)),'Low-level bread take')
 p:SetAttribute('XP',Progression.XPForLevel(100));assert(select(2,Service.Transfer(p,'Take','1',1,101)))
 assert(not select(2,Service.Transfer(p,'Take','1',1,101)),'Duplicate take')
 root.Position=Vector3.new(31,3.18,143);assert(Service.Near(p)=='BinRight','Second bin detection')
 assert(not select(2,Service.Transfer(p,'Take','2',1,101)),'Right bin took left-bin contents')
 assert(select(2,Service.Transfer(p,'Deposit','Bread',1,101)))
 root.Position=Vector3.new(-31,3.18,143);assert(select(2,Service.Transfer(p,'Take','2',1,102)))
 assert(not select(2,Service.Transfer(p,'Take','3',1,102)),'Left bin took right-bin contents')
 root.Position=Vector3.new(31,3.18,143);assert(select(2,Service.Transfer(p,'Take','3',1,102)) and p:GetAttribute('Bread')==3)
 local wall=Instance.new('Part');wall.Size=Vector3.new(12,12,1);wall.Anchored=true;wall.Position=Vector3.new(31,4,146);wall.Parent=host
 assert(not Service.Near(p),'Blocked line of sight accepted');wall:Destroy()
 p:SetAttribute('ProfileReady',false);assert(not Service.Near(p));p:SetAttribute('ProfileReady',true)
 human.Health=0;assert(not Service.Near(p))
 print('PASS native shared bin transactions: two-bin access, real range/sight, low-level rejection, exact-once claims, profile/death guards; synthetic wallet only')
end,debug.traceback)
host:Destroy();clone:Destroy();assert(ok,err)
