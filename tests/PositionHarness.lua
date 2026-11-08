local Vector={};Vector.__index=Vector
Vector.__add=function(a,b)return setmetatable({X=a.X+b.X,Y=a.Y+b.Y,Z=a.Z+b.Z},Vector)end
local Vector3={new=function(x,y,z)return setmetatable({X=x,Y=y,Z=z},Vector)end};Vector3.zero=Vector3.new(0,0,0)
local Frame={};Frame.__index=Frame
Frame.__mul=function(a,b)return setmetatable({Position=a.Position,Yaw=b.Yaw,LookVector=Vector3.new(-math.sin(b.Yaw),0,-math.cos(b.Yaw))},Frame)end
local CFrame={new=function(p)return setmetatable({Position=p,Yaw=0,LookVector=Vector3.new(0,0,-1)},Frame)end,Angles=function(_,yaw)return {Yaw=yaw}end}
local Config={MapBounds={MinX=-470,MaxX=550,MinZ=-720,MaxZ=310,MinY=-230}}
local typeof=type
local Enum={RaycastFilterType={Include=1}}
local RaycastParams={new=function()return {}end}
local floorY=0;local roofBlocked=false;local wallBlocked=false;local noFloor=false
local eventWorld=false;local integrated=false;local winter=false
local workspace={StreamingEnabled=true,FindFirstChild=function()return {FindFirstChild=function(_,name)if name=="Christmas valley" and winter then return {GetAttribute=function(_,key)if key=="SeasonMinX" then return -75 elseif key=="SeasonMaxX" then return 180 elseif key=="SeasonFrame" then return {PointToObjectSpace=function(_,p)return Vector3.new(p.X+500,p.Y,p.Z)end} end end} elseif name=="Halloween forest" and integrated then return {GetAttribute=function()return {PointToObjectSpace=function(_,p)return Vector3.new(p.X+2400,p.Y,p.Z)end}end} end end,GetAttribute=function(_,k)return k=="EventWorld" and eventWorld end}end,Raycast=function(_,origin,direction)
 if direction.Y<0 then
  if not noFloor and origin.Y>=floorY and origin.Y+direction.Y<=floorY then return {Position=Vector3.new(origin.X,floorY,origin.Z),Normal=Vector3.new(0,1,0)} end
 elseif direction.Y>0 and roofBlocked or direction.Y==0 and wallBlocked then return {} end
end}
local function player()
 local root=setmetatable({Values={Position=Vector3.new(0,3,110),CFrame=CFrame.new(Vector3.new(0,3,110)),Parent=true,Anchored=false,Size=Vector3.new(2,2,1),AssemblyLinearVelocity=Vector3.zero}},
 {__index=function(self,k)return self.Values[k]end,__newindex=function(self,k,v)self.Values[k]=v;if k=='CFrame' then self.Values.Position=v.Position end end})
 local humanoid={Health=100,HipHeight=2}
 local character={FindFirstChildOfClass=function()return humanoid end,FindFirstChild=function()return root end}
 local p={Parent=true,Character=character,Attributes={ProfileReady=true},Streams=0}
 function p:GetAttribute(k)return self.Attributes[k]end
 function p:RequestStreamAroundAsync(position,timeout)
  assert(root.Anchored and timeout==3,'Hold character safely while requesting native streaming')
  self.Streams+=1;self.StreamDestination=position
 end
 return p,character,humanoid,root
end
local function run(Positions)
 winter=true;assert(Positions.Valid({X=-500,Y=3,Z=200}) and not Positions.Valid({X=-700,Y=3,Z=200}),"Only authored winter bounds are restorable");winter=false
 assert(not Positions.Valid({X=-500,Y=3,Z=200}),"Hidden winter positions must fall back to village")
 integrated=true;assert(Positions.Valid({X=-2400,Y=3,Z=19}) and not Positions.Valid({X=-2400,Y=3,Z=500}));integrated=false;assert(not Positions.Valid({X=-2400,Y=3,Z=19}))
 assert(not Positions.Valid({X=0/0,Y=3,Z=110}) and not Positions.Valid({X=math.huge,Y=3,Z=110}))
 assert(not Positions.Valid({X=10000,Y=3,Z=110}) and not Positions.Valid({X=0,Y=-1000,Z=110}))
 assert(not Positions.Valid({X='0',Y=3,Z=110}) and not Positions.Valid(nil))
 local p,character,h,root=player();local saved={X=140,Y=-65,Z=-200,Yaw=1};floorY=-68
 Positions.Load(p,saved)
 local snapshot=Positions.Capture(p);assert(snapshot.X==140,'Initial village spawn cannot overwrite loaded location')
 snapshot.X=0;assert(Positions.Capture(p).X==140,'Save snapshots cannot mutate stored location')
 Positions.Restore(p,character,h,root)
 assert(p.Streams==1 and root.Position.X==140 and root.Position.Z==-200 and root.Position.Y==-64.75 and root.CFrame.Yaw==1)
 assert(not root.Anchored and root.AssemblyLinearVelocity==Vector3.zero,'Restore clears motion and releases anchor')
 root.Position=Vector3.new(150,-64.75,-205)
 assert(Positions.Capture(p).X==150,'Walking updates saved location')
 root.AssemblyLinearVelocity=Vector3.new(0,-50,0);root.Position=Vector3.new(200,-100,-300)
 assert(Positions.Capture(p).X==150,'Falling does not replace last safe location')
 root.AssemblyLinearVelocity=Vector3.zero;p.Attributes.StudioFlying=true
 assert(Positions.Capture(p).X==150,'Flying/noclip locations are not recorded');p.Attributes.StudioFlying=false
 roofBlocked=true;assert(not Positions.Resolve(p,saved,h,root),'Obstructed headroom rejects saved point');roofBlocked=false
 wallBlocked=true;assert(not Positions.Resolve(p,saved,h,root),'Walls reject saved point')
 root.Position=Vector3.new(160,-64.75,-205);assert(Positions.Capture(p).X==150,'Unsafe clearance cannot overwrite the last safe location');wallBlocked=false
 noFloor=true;assert(not Positions.Resolve(p,saved,h,root),'Missing floor rejects saved point');noFloor=false
 h.Health=0;Positions.Forget(p);assert(not Positions.Capture(p),'Death forgets old rejoin point')
 h.Health=100;floorY=0;root.Position=Vector3.new(0,3,110)
 Positions.Restore(p,character,h,root)
 assert(root.Position.X==0 and p.Streams==1,'Respawning does not return to pre-death coordinates')
 assert(Positions.Capture(p).Z==110)
 Positions.Forget(p);root.Position=Vector3.new(0,3,110);assert(Positions.Capture(p).X==0,'Reset records village location')
 local fresh,fc,fh,fr=player();Positions.Load(fresh,nil);Positions.Restore(fresh,fc,fh,fr)
 assert(fr.Position.Z==110 and fresh.Streams==0,'Old/new saves without position spawn in village')
 local unsafe,uc,uh,ur=player();Positions.Load(unsafe,saved);floorY=0
 Positions.Restore(unsafe,uc,uh,ur)
 assert(unsafe.Streams==0 and ur.Position.Z==110 and Positions.Capture(unsafe).Z==110,'Changed/missing geometry safely falls back to village')
 local departing,dc,dh,dr=player();floorY=-68;Positions.Load(departing,saved)
 departing.RequestStreamAroundAsync=function(self)self.Attributes.ProfileReady=false end
 Positions.Restore(departing,dc,dh,dr)
 assert(dr.Position.Z==110 and not dr.Anchored and Positions.Capture(departing).X==140,'Leaving during streaming preserves loaded location instead of saving temporary village spawn')
 local resetting,rc,rh,rr=player();floorY=-68;Positions.Load(resetting,saved)
 resetting.RequestStreamAroundAsync=function(self)Positions.Forget(self);floorY=0 end
 Positions.Restore(resetting,rc,rh,rr)
 assert(rr.Position.Z==110 and Positions.Capture(resetting).X==0,'Reset during streaming cancels stale restore')
 local visitor,vc,vh,vr=player();Positions.Load(visitor,saved);eventWorld=true;Positions.Restore(visitor,vc,vh,vr)
 vr.Position=Vector3.new(0,3,19);assert(Positions.Capture(visitor).X==saved.X and visitor.Streams==0,'Forest must preserve village position and use gate spawn');eventWorld=false;Positions.Cleanup(visitor)
 print('PASS forest travel preserves loaded village position')
 Positions.Cleanup(p);assert(not Positions.Capture(p),'Departure clears position cache')
 print('PASS saved position/yaw, native streaming request, ground/headroom checks, first-spawn restore, death/reset fallback and legacy saves')
end
