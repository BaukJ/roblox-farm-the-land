Service.Start();Service.Step(player,0);assert(saved==0,'Arrival grace')
attrs.ProfileReady=false;Service.Step(player,7);assert(saved==0);attrs.ProfileReady=true
root.Position=Vector3.new(0,3,-20);Service.Step(player,7);assert(saved==0,'Range gate')
root.Position=Vector3.new(0,3,-5);human.FloorMaterial='Air';Service.Step(player,7);assert(saved==0,'Airborne gate');human.FloorMaterial='Ground'
sightBlocked=true;Service.Step(player,7);assert(saved==0,'Sight gate');sightBlocked=false
saveOK=false;Service.Step(player,7);assert(saved==1 and teleported==0 and not root.Anchored and not attrs.Teleporting,'Failed save cancels travel')
Service.Step(player,8);assert(saved==1,'No retry until leaving gate')
local function away()root.Position=Vector3.new(0,3,-20);Service.Step(player,9);root.Position=Vector3.new(0,3,-5)end
away();saveOK=true;Service.Step(player,10);assert(teleported==1 and teleport.Destination==200 and root.Anchored and attrs.Teleporting,'Village to forest')
teleport.TeleportInitFailed.Callback(player,nil,nil,200);assert(not root.Anchored and not attrs.Teleporting,'Async failure recovers')
away();teleportOK=false;Service.Step(player,11);assert(teleported==2 and not root.Anchored and not attrs.Teleporting,'Thrown teleport recovers')
away();teleportOK=true;forest=true;Service.Step(player,12);assert(teleport.Destination==100,'Forest return targets village')
teleport.TeleportInitFailed.Callback(player,nil,nil,100);away();forest=false;Config.ForestPlaceId=0;local before=teleported;Service.Step(player,13);assert(teleported==before,'Unconfigured destination fails closed');Config.ForestPlaceId=200
source=999;assert(not Service.Handoff(player),'Unknown join source');source=200;assert(Service.Handoff(player));Service.Arrive(player,character,human,root);assert(attrs.EventArrivalDone and character.Arrival,'Return arrival uses fixed gate position')
print('PASS event gate: grace/range/sight/profile/ground guards, save-before-travel, retry debounce, sync/async failure recovery, fixed destinations and return arrival')

attrs.TeleportCrystals=1;attrs.TeleportOrbOneCharge=1;attrs.TeleportOrbTwoCharges=0;studio=true
Service.UseOrb(player);assert(attrs.TeleportCrystals==1 and not root.Anchored,'Studio orb spends nothing');studio=false
saveOK=false;Service.UseOrb(player);assert(attrs.TeleportCrystals==1 and attrs.TeleportOrbOneCharge==1 and not attrs.Teleporting,'Save failure refunds orb');saveOK=true
Service.UseOrb(player);assert(attrs.TeleportCrystals==0 and root.Anchored and teleport.Destination==100,'Forest orb charge reserved before village travel')
attrs.TeleportCrystals+=2;teleport.TeleportInitFailed.Callback(player,nil,nil,100)
assert(attrs.TeleportCrystals==3 and attrs.TeleportOrbOneCharge==1 and not root.Anchored,'Async refund preserves concurrent new full orbs')
attrs.TeleportOrbOneCharge=0;attrs.TeleportCrystals=1;Service.UseOrb(player);assert(attrs.TeleportOrbTwoCharges==1 and attrs.TeleportCrystals==1)
teleport.TeleportInitFailed.Callback(player,nil,nil,100);assert(attrs.TeleportOrbTwoCharges==0 and attrs.TeleportCrystals==1,'Partial wear refunded exactly')
print('PASS forest orb return: no Studio use, save-before-travel, exact charge refunds and concurrent grants preserved')
