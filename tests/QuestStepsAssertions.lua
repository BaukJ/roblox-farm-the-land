local function point(x,root,active,y,speed)return {Root=root or 'rig',X=x,Y=y or 0,Z=0,Active=active~=false,Speed=speed or 16}end
local state,count=Steps.Sample(nil,point(0),.25);assert(count==0)
local total=0
for i=1,20 do state,count=Steps.Sample(state,point(i*.75),.25);total+=count end
assert(total==5,'Fractional movement accumulates into steps')
state,count=Steps.Sample(state,point(15),.25);assert(count==0,'Standing still')
state,count=Steps.Sample(state,point(1000),.25);assert(count==0,'Teleport cannot count')
state,count=Steps.Sample(state,point(1003),.25);assert(count==1,'Resume after teleport without carrying its distance')
state,count=Steps.Sample(state,point(1006,'new rig'),.25);assert(count==0,'Respawn cannot count')
state,count=Steps.Sample(state,point(1009,'new rig',false),.25);assert(count==0 and not state,'Seated/flying/airborne/dead/teleporting samples reset')
state,count=Steps.Sample(state,point(1012,'new rig'),.25);assert(count==0)
state,count=Steps.Sample(state,point(1015,'new rig'),2);assert(count==0,'Long frame gap resets')
state,count=Steps.Sample(state,point(1018,'new rig',true,30),.25);assert(count==0,'Vertical jump/fall excluded')
state,count=Steps.Sample(nil,point(0,'run',true,0,81),.25)
state,count=Steps.Sample(state,point(20,'run',true,0,81),.25);assert(count==6,'Upgraded running counts ground travel')
print('PASS quest steps: grounded distance, fractions, stationary, teleport, respawn, inactive, lag and vertical discontinuities')

state,count=Steps.Sample(nil,point(0,'crown',true,0,121.5),.25)
state,count=Steps.Sample(state,point(30.375,'crown',true,0,121.5),.25);assert(count==10,'Gold crown running counts normal ground travel')
