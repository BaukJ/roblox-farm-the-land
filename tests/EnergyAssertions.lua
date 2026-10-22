local attrs={ProfileReady=true}
local h={WalkSpeed=16,Health=100}
local root={Position={X=0,Y=4,Z=110},AssemblyLinearVelocity={X=0,Y=0,Z=0}}
local p={Character={FindFirstChildOfClass=function() return h end,FindFirstChild=function() return root end},SetAttribute=function(_,k,v) attrs[k]=v end,GetAttribute=function(_,k) return attrs[k] end}
Vector3={new=function(x,y,z) return {Magnitude=math.sqrt(x*x+y*y+z*z)} end}
typeof=type
local map={}
workspace={FindFirstChild=function() return map end}
Sprint.Reset(p)
Sprint.SpendMining(p,2); assert(attrs.Energy==98,'Wooden hit costs two')
Sprint.SpendMining(p,6); assert(attrs.Energy==92,'Stronger hit costs six')
Sprint.Request(p,true); Sprint.Step(p,0); assert(h.WalkSpeed==32)
Sprint.Request(p,false); Sprint.Step(p,0); assert(h.WalkSpeed==16)
Sprint.Step(p,10); assert(attrs.Energy==93,'Regeneration is 0.1 per second')
Sprint.SpendMining(p,1000); assert(attrs.Energy==0 and not attrs.Sprinting and h.WalkSpeed==16,'Energy clamps and stops running')
local seat={IsA=function(_,class) return class=="Seat" end,GetAttribute=function() return true end,IsDescendantOf=function(_,parent) return parent==map end}
h.SeatPart=seat; h.Sit=true
Sprint.Step(p,10); assert(attrs.Energy==10 and attrs.Resting,'Village bench regenerates ten times faster')
seat.GetAttribute=function() return false end
Sprint.Step(p,10); assert(attrs.Energy==11 and not attrs.Resting,'Other seats get normal regeneration')
h.SeatPart=nil; h.Sit=false
Sprint.Step(p,10); assert(attrs.Energy==12 and not attrs.Resting,'Standing restores normal rate')
print('PASS mining energy, running, village bench recovery, other seats and standing recovery')
