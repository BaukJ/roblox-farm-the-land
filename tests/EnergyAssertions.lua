local attrs={ProfileReady=true}
local h={WalkSpeed=16,Health=100}
local root={Position={X=0,Y=4,Z=110},AssemblyLinearVelocity={X=0,Y=0,Z=0}}
local p={Character={FindFirstChildOfClass=function() return h end,FindFirstChild=function() return root end},SetAttribute=function(_,k,v) attrs[k]=v end,GetAttribute=function(_,k) return attrs[k] end}
Vector3={new=function(x,y,z) return {Magnitude=math.sqrt(x*x+y*y+z*z)} end}
typeof=type
Sprint.Reset(p)
Sprint.SpendMining(p,2); assert(attrs.Energy==98,'Wooden hit costs two')
Sprint.SpendMining(p,6); assert(attrs.Energy==92,'Stronger hit costs six')
Sprint.Request(p,true); Sprint.Step(p,0); assert(h.WalkSpeed==32)
Sprint.Request(p,false); Sprint.Step(p,0); assert(h.WalkSpeed==16)
Sprint.Step(p,10); assert(attrs.Energy==93,'Regeneration is 0.1 per second')
Sprint.SpendMining(p,1000); assert(attrs.Energy==0 and not attrs.Sprinting and h.WalkSpeed==16,'Energy clamps and stops running')
print('PASS mining energy cost, slow recovery, run toggle requests and exhaustion')
