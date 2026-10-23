local function distance(a,b) return math.sqrt((a[1]-b[1])^2+(a[2]-b[2])^2+(a[3]-b[3])^2) end
assert(Plan.Version==3 and #Plan.Rooms==11 and #Plan.Shortcuts==2)
local start={0,0,0};local total=110
for i,point in Plan.Rooms do
 local previous=i==1 and start or Plan.Rooms[i-1]
 total+=distance(previous,point)
 local horizontal=math.sqrt((point[1]-previous[1])^2+(point[3]-previous[3])^2)-(i==1 and 61 or i==2 and 106 or 90)
 assert(horizontal>0 and math.abs(point[2]-previous[2])/horizontal<.19,'Main road must stay gently graded: '..i)
 assert(point[1]>Config.MapBounds.MinX+80 and point[1]<Config.MapBounds.MaxX-80 and point[3]>Config.MapBounds.MinZ+80 and point[3]<Config.MapBounds.MaxZ-80)
end
assert(total>2200 and total<2700,'Retain a substantial winding main route')
local ids={}
for _,link in Plan.Shortcuts do
 assert(not ids[link.Id] and not ids[link.ExitId]);ids[link.Id]=true;ids[link.ExitId]=true
 assert(table.find(Config.PassageIds,link.Id) and table.find(Config.PassageIds,link.ExitId),'Shortcut progress must save')
 local from=link.FromRoom and Plan.Rooms[link.FromRoom] or link.Village
 local to=Plan.Rooms[link.ToRoom];local via=link.FromRoom and 0 or distance(from,start)
 for i=(link.FromRoom or 0)+1,link.ToRoom do via+=distance(i==1 and start or Plan.Rooms[i-1],Plan.Rooms[i]) end
 assert(distance(from,to)<via*.55,'Shortcuts must save at least 45% of their journey')
 local run=math.sqrt((from[1]-to[1])^2+(from[3]-to[3])^2)-(link.FromRoom and 106 or 45)
 assert(math.abs(from[2]-to[2])/run<.65,'Shortcut slope must remain walkable')
end
assert(Plan.Shortcuts[1].FromRoom==1 and Plan.Shortcuts[1].ToRoom==3)
assert(Plan.Shortcuts[2].Village and Plan.Shortcuts[2].ToRoom==7)
print('PASS compact zigzag route, gentle main road, two useful shortcuts, walkable steep descent and stable saved IDs')
