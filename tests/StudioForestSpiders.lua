-- SERVER disposable Play. Cloned rig + isolated inventory only; no real grants.
assert(game:GetService('RunService'):IsStudio() and game:GetService('RunService'):IsRunning())
local village=workspace.MiningValley;local map=village:FindFirstChild('Halloween forest') or village;local offset=map:GetAttribute('ForestFrame') or CFrame.identity;local function at(...)return offset*CFrame.new(...)end;local Service=require(game.ServerScriptService.ForestService);local Config=require(game.ReplicatedStorage.Mining.Config);local Rules=require(game.ReplicatedStorage.Mining.Rules);local P=require(game.ReplicatedStorage.Mining.Progression);local Items=require(game.ServerScriptService.BagItems)
local original=game.Players:GetPlayers()[1].Character;local previous=original.Archivable;original.Archivable=true;local rig=original:Clone();original.Archivable=previous
for _,v in rig:GetDescendants() do if v:IsA('LuaSourceContainer') or v:IsA('Tool') then v:Destroy() end end
local fixture=Instance.new('Folder');fixture.Name='SpiderAcceptance';fixture.Parent=workspace;rig.Parent=fixture;rig.HumanoidRootPart.Anchored=true
local attrs=Instance.new('Folder');attrs.Parent=fixture;attrs:SetAttribute('ProfileReady',true);attrs:SetAttribute('Energy',10000)
local picks=Instance.new('Folder');picks.Parent=fixture;local miners=Instance.new('Folder');miners.Parent=fixture;local inventory=Instance.new('Folder');inventory.Parent=fixture
local p={Name='Isolated spider test',UserId=987654321,Parent=true,Character=rig,Pickaxes=picks,Miners=miners,Inventory=inventory,leaderstats={Cash={Value=0}}}
function p:FindFirstChildOfClass(k)return nil end
function p:GetAttribute(k)return attrs:GetAttribute(k)end;function p:SetAttribute(k,v)attrs:SetAttribute(k,v)end;function p:FindFirstChild(k)return self[k]end
local existing={};for _,v in map:GetChildren() do existing[v]=true end;Service.Start()
local fresh={};for _,v in map:GetChildren() do if not existing[v] then fresh[v]=true end end
local hasFresh=next(fresh)~=nil
local black,red;local count=0;for _,v in map:GetChildren() do if not hasFresh or fresh[v] then if v:GetAttribute('SpiderTarget') then black=black or v;count+=1 elseif v:GetAttribute('RedSpider') then red=v end end end
assert(count==12 and red,'12 black spiders and one red stalker')
local function equip(strength)
 for _,v in rig:GetChildren() do if v:IsA('Tool') then v:Destroy() end end;picks:ClearAllChildren()
 local id;for name,d in Config.Pickaxes do if d.Strength==strength then id=name;break end end;assert(id)
 local item=Items.Pickaxe(p,id);p:SetAttribute('EquippedPickaxeItem',item.Name);p:SetAttribute('EquippedPickaxe',id)
 local tool=Instance.new('Tool');tool.Name='Isolated test pickaxe';tool:SetAttribute('PickaxeId',id);tool:SetAttribute('ItemId',item.Name);tool.Parent=rig
end
local ok,err=xpcall(function()
 black.CFrame=at(0,1,60);rig:PivotTo(at(0,3,64));equip(2)
 local can,why=Service.Check(p,black);assert(can,'Native spider check: '..tostring(why)..' health '..rig.Humanoid.Health..' sit '..tostring(rig.Humanoid.Sit))
 local _,hit=Service.Hit(p,black);assert(hit and black:GetAttribute('Legs')==8 and (p:GetAttribute('SpiderLegs') or 0)==0,'First wooden swing is partial work')
 Service.Hit(p,black);assert(black:GetAttribute('Legs')==7 and p:GetAttribute('SpiderLegs')==1,'Second wooden swing earns exactly one leg')
 equip(8);Service.Hit(p,black);assert(black:GetAttribute('Legs')==5 and p:GetAttribute('SpiderLegs')==3,'Eight strength earns two legs')
 p:SetAttribute('SpiderLegs',P.Capacity(p)-1);local before=black:GetAttribute('Legs');assert(not Service.Check(p,black));Service.Hit(p,black);assert(black:GetAttribute('Legs')==before,'Full bag preserves spider')
 p:SetAttribute('SpiderLegs',0);for i=1,3 do Service.Hit(p,black) end
 assert(black:GetAttribute('Legs')==0 and black:GetAttribute('Dead') and not black.CanQuery,'All eight legs removed; body remains')
 Service.Step(0,os.clock()+299,{});assert(black.Parent,'Corpse persists for five minutes');Service.Step(0,os.clock()+302,{});assert(not black.Parent,'Corpse expires after five minutes')
 rig:PivotTo(map.ForestTrader.CFrame*CFrame.new(0,.5,4));p:SetAttribute('SpiderLegs',31)
 assert(Service.Trade(p,'SellOne'):find('5') and p:GetAttribute('SpiderLegs')==30 and p.leaderstats.Cash.Value==5)
 Service.Trade(p,'Orb');assert(p:GetAttribute('SpiderLegs')==0 and p:GetAttribute('TeleportCrystals')==1,'Exact30-leg orb transaction')
 Service.Trade(p,'Orb');assert(p:GetAttribute('TeleportCrystals')==1,'No duplicate trade')
 p:SetAttribute('SpiderLegs',2);Service.Trade(p,'SellAll');assert(p:GetAttribute('SpiderLegs')==0 and p.leaderstats.Cash.Value==15)
 p:SetAttribute('SpiderLegs',9);Service.Trade(p,'Torch');assert(p:GetAttribute('SpiderLegs')==9 and (p:GetAttribute('Torches') or 0)==0,'Insufficient legs preserve inventory')
 Rules.TorchWrite(p,1,{120});p:SetAttribute('SpiderLegs',10);local cash=p.leaderstats.Cash.Value;Service.Trade(p,'Torch');local count,wear=Rules.TorchRead(p);assert(p:GetAttribute('SpiderLegs')==0 and count==2 and wear[1]==120 and p.leaderstats.Cash.Value==cash,'Ten legs adds one fresh torch, preserving existing wear and cash')
 Service.Trade(p,'Torch');assert(select(1,Rules.TorchRead(p))==2,'No duplicate torch trade')
 p:SetAttribute('SpiderLegs',3);rig:PivotTo(at(0,3,100));Service.Trade(p,'SellAll');assert(p:GetAttribute('SpiderLegs')==3,'Remote trader rejects distant requests')
 red.CFrame=offset*CFrame.lookAt(Vector3.new(-16,1.8,92),Vector3.new(-16,1.8,106));rig:PivotTo(at(-16,3,106))
 local distance=(red.Position-rig.HumanoidRootPart.Position).Magnitude;Service.Step(.1,os.clock(),{p});assert((red.Position-rig.HumanoidRootPart.Position).Magnitude<distance-.9,'Red spider chases nearby player')
 rig:PivotTo(at(0,3,19));local at=red.Position;Service.Step(.1,os.clock(),{p});assert((red.Position-at).Magnitude<=.26,'No nearby player: red spider moves slowly')
 rig:PivotTo(red.CFrame*CFrame.new(0,1.5,0));p:SetAttribute('Teleporting',true);assert(not Service.Touch(p,red) and rig.Humanoid.Health>0,'Teleport departure protected');p:SetAttribute('Teleporting',false)
 assert(Service.Touch(p,red) and rig.Humanoid.Health==0,'Red spider contact kills the isolated rig')
 print('PASS native spider harvesting, capacity, corpse lifetime, trader prices/guards, red chase/meander and lethal touch')
end,debug.traceback)
fixture:Destroy();for v in fresh do if v.Parent then v:Destroy() end end;if not ok then error(err) end
