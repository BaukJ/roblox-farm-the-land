local Config={Features={Consumables=true,Crops=false}}
local function signal()return {Connect=function()return {Disconnect=function()end}end}end
local function node(kind)
 local values={Class=kind,Children={},Attributes={},CFrame=setmetatable({},{__mul=function(a)return a end})}
 local n={Values=values,Destroying=signal()}
 function n:GetChildren()local result={};for _,c in values.Children do if c.Parent==self then table.insert(result,c) end end;return result end
 function n:IsA(class)return kind==class end
 function n:GetAttribute(k)return values.Attributes[k]end
 function n:SetAttribute(k,v)values.Attributes[k]=v end
 function n:Destroy()values.Destroyed=true;self.Parent=nil end
 return setmetatable(n,{__index=function(_,k)return values[k]end,__newindex=function(self,k,v)values[k]=v;if k=='Parent' and type(v)=='table' and v.Values then table.insert(v.Values.Children,self)end end})
end
local Crystal={Add=function(parent,handle)parent:SetAttribute("CrystalGraphic",true);handle.Transparency=1 end}
local Instance={new=node}
local Vector3={new=function(...)return {...}end}
local Color3={fromRGB=function(...)return {...}end}
local function frame()return setmetatable({},{__mul=function(a)return a end})end
local CFrame={new=frame,Angles=frame}
local Enum={Material={Glass=1,Metal=2,SmoothPlastic=3},PartType={Ball=1,Cylinder=2}}
local used=0;local capacity=5
local Rules={BagUsed=function(p)return used+(p:GetAttribute('EnergyDrinks') or 0)+(p:GetAttribute('Bread') or 0)+(p:GetAttribute('TeleportCrystals') or 0)end}
local Progression={Capacity=function()return capacity end}
local function run(Drinks)
 local p=node('Player');p.Parent=true;p:SetAttribute('ProfileReady',true);p:SetAttribute('EnergyDrinks',2)
 local backpack=node('Backpack');local character=node('Model')
 p.Character=character
 local h={Health=100,EquipTool=function(_,tool)tool.Parent=character end}
 function character:FindFirstChildOfClass(class)if class=='Humanoid' then return h end;for _,tool in self:GetChildren()do if tool:IsA(class)then return tool end end end
 function p:FindFirstChildOfClass(class)if class=='Backpack' then return backpack end end
 Drinks.Sync(p);local tool=backpack:GetChildren()[1]
 assert(tool and tool:GetAttribute('EnergyDrinkTool') and tool.Name=='Energy drink ×2 • 4/4' and not tool.CanBeDropped)
 assert(tool.Grip and tool:GetChildren()[1].Shape==Enum.PartType.Cylinder,'Carried drink is a can with an upright grip')
 Drinks.Sync(p);assert(#backpack:GetChildren()==1,'Sync does not duplicate native tools')
 Drinks.Equip(p);assert(Drinks.Equipped(p)==tool,'Bag can equip the real server tool')
 p:SetAttribute('EnergyDrinks',1);Drinks.Sync(p)
 assert(Drinks.Equipped(p)==tool and tool.Name=='Energy drink ×1 • 4/4','Stack updates preserve equipped tool')
 p:SetAttribute('EnergyDrinks',0);Drinks.Sync(p);assert(tool.Destroyed and not Drinks.Equipped(p),'Last drink removes its tool')
 used=5;p:SetAttribute('PendingEnergyDrinks',2)
 assert(Drinks.Deliver(p)==0 and p:GetAttribute('EnergyDrinks')==0,'No paid delivery can overfill bag')
 used=4;assert(Drinks.Deliver(p)==1 and p:GetAttribute('PendingEnergyDrinks')==1)
 used=3;assert(Drinks.Deliver(p)==1 and p:GetAttribute('EnergyDrinks')==2 and Rules.BagUsed(p)==5)
 p:SetAttribute('PendingEnergyDrinks',1);used=0;h.Health=0
 assert(Drinks.Deliver(p)==0,'Pending drinks are not delivered into a dead character')
 h.Health=100;p:SetAttribute('Bread',2);p:SetAttribute('EnergyDrinks',0);p:SetAttribute('PendingEnergyDrinks',0);Drinks.Sync(p)
 local loaf;for _,t in backpack:GetChildren() do if t:GetAttribute('BreadTool') then loaf=t end end
 assert(loaf and loaf.Name=='Bread ×2');Drinks.Equip(p,'BreadTool');assert(Drinks.Equipped(p,'BreadTool')==loaf)
 p:SetAttribute('Bread',1);Drinks.Sync(p);assert(loaf.Name=='Bread ×1');p:SetAttribute('Bread',0);Drinks.Sync(p);assert(loaf.Destroyed)
 print('PASS native bread stack creation, equip, count and depletion')
 used=5;p:SetAttribute('PendingBread',5);p:SetAttribute('PendingEnergyDrinks',3);p:SetAttribute('Bread',0);p:SetAttribute('EnergyDrinks',0)
 assert(Drinks.Deliver(p)==0 and p:GetAttribute('PendingBread')==5,'Full bag retains chest supplies')
 used=0;assert(Drinks.Deliver(p)==5 and p:GetAttribute('EnergyDrinks')==3 and p:GetAttribute('Bread')==2 and p:GetAttribute('PendingBread')==3,'Mixed chest delivery respects bag capacity')
 p:SetAttribute('Bread',0);assert(Drinks.Deliver(p)==2 and p:GetAttribute('PendingBread')==1,'Pending bread arrives as space becomes free')
 print('PASS full-bag daily chest supplies persist and deliver without overflow')
 used=0;capacity=5;p:SetAttribute('Bread',0);p:SetAttribute('PendingBread',0);p:SetAttribute('EnergyDrinks',0);p:SetAttribute('PendingEnergyDrinks',0);p:SetAttribute('PendingTeleportCrystals',7)
 assert(Drinks.Deliver(p)==5 and p:GetAttribute('TeleportCrystals')==5 and p:GetAttribute('PendingTeleportCrystals')==2)
 Drinks.Sync(p);local crystal;for _,t in backpack:GetChildren()do if t:GetAttribute('TeleportCrystalTool')then crystal=t end end
 assert(crystal and crystal.Name=='Village teleport orb ×5 • 3/3' and crystal:GetAttribute('CrystalGraphic'),'Counted crystal has a held graphic')
 Drinks.Equip(p,'TeleportCrystalTool');assert(Drinks.Equipped(p,'TeleportCrystalTool')==crystal)
 p:SetAttribute('PendingTeleportCrystals',0);assert(Rules.SpendOrb(p));Drinks.Sync(p);assert(crystal.Name=='Village teleport orb ×5 • 2/3' and Drinks.Equipped(p,'TeleportCrystalTool')==crystal,'Charge changes preserve equipped tool')
 assert(Rules.SpendOrb(p));Drinks.Sync(p);assert(crystal.Name=='Village teleport orb ×5 • 1/3')
 assert(Rules.SpendOrb(p));Drinks.Sync(p);assert(crystal.Name=='Village teleport orb ×4 • 3/3' and not crystal.Destroyed,'Third use removes one orb, next starts full')
 p:SetAttribute('PendingTeleportCrystals',0);p:SetAttribute('TeleportCrystals',0);Drinks.Sync(p);assert(crystal.Destroyed,'Last crystal removes tool')
 used=0;capacity=20;p:SetAttribute('EnergyDrinks',0);p:SetAttribute('Bread',0);p:SetAttribute('TeleportCrystals',0)
 p:SetAttribute('PendingEnergyDrinks',3);p:SetAttribute('PendingBread',3);p:SetAttribute('PendingTeleportCrystals',3)
 Drinks.Sync(p)
 assert(p:GetAttribute('PendingEnergyDrinks')==3 and p:GetAttribute('PendingBread')==3 and p:GetAttribute('PendingTeleportCrystals')==3,'Sync and free space must not auto-collect shop stock')
 assert(Drinks.Deliver(p,{Bread=1})==1 and p:GetAttribute('Bread')==1 and p:GetAttribute('PendingBread')==2 and p:GetAttribute('EnergyDrinks')==0,'Manual pickup delivers only one chosen kind')
 assert(Drinks.Deliver(p,{EnergyDrinks=1})==1 and p:GetAttribute('EnergyDrinks')==1 and p:GetAttribute('PendingEnergyDrinks')==2)
 assert(Drinks.Deliver(p,{TeleportCrystals=1})==1 and p:GetAttribute('TeleportCrystals')==1 and p:GetAttribute('PendingTeleportCrystals')==2)
 print('PASS overflow remains at the shop until explicitly collected, exactly one per chosen item')
 print('PASS counted crystal tool, held graphic, equip, depletion and capacity-safe pending delivery')
 print('PASS real drink tool creation/equip/stack/depletion and capacity-safe paid delivery')
end
