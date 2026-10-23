local beat
local function event() return {Connect=function(self,f) self.fire=f end} end
local tags={};local added=event()
local function obj(kind,parent)
 local o={Parent=parent,kind=kind,ChildAdded=event(),children={}}
 function o:IsA(k) return k==self.kind end
 function o:GetChildren() return self.children end
 function o:FindFirstChildOfClass() return nil end
 function o:SetAttribute() end
 function o:IsDescendantOf(root) local a=self.Parent;while a do if a==root then return true end;a=a.Parent end;return false end
 function o:Destroy() self.Parent=nil;self.destroyed=true end
 return o
end
workspace=obj("Workspace");function workspace:GetServerTimeNow() return 0 end
local folder=obj("Folder",workspace);function workspace:FindFirstChild() return folder end
local tagged=obj("Part",workspace);tags[tagged]=true
local Tags={GetTagged=function() return {tagged} end,GetInstanceAddedSignal=function() return added end,HasTag=function(_,o) return tags[o]==true end}
game={GetService=function(_,id) if id=="CollectionService" then return Tags end;return {Heartbeat={Connect=function(_,fn) beat=fn end}} end}
local function assertions()
 beat(299);assert(not tagged.destroyed);beat(1);assert(tagged.destroyed,"Dropped item did not expire after 5m")
 local tool=obj("Tool",workspace);workspace.ChildAdded.fire(tool);beat(200)
 tool.Parent=obj("Backpack");beat(100);assert(not tool.destroyed,"Picked-up tool expired inside bag")
 tool.Parent=workspace;workspace.ChildAdded.fire(tool);beat(299);assert(not tool.destroyed);beat(1);assert(tool.destroyed,"Re-dropped tool did not receive fresh lifetime")
 local chest=obj("Part",folder);folder.ChildAdded.fire(chest);beat(299);assert(not chest.destroyed);beat(1);assert(chest.destroyed,"Shared death chest lifetime")
 print("PASS floor item expiry at five minutes, pickup cancellation and fresh re-drop lifetime")
end
