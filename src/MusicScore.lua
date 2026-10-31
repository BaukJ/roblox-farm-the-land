-- Pure score: one 16-bar tune, reharmonized rather than randomly transposed.
local Score={Tick=.3,Fade=3,Gain=.50}
local melody={
 {12,0,16,19,0,16,14,0},{12,0,7,0,9,0,11,0},
 {12,0,16,19,0,21,19,0},{16,0,14,0,12,0,0,0},
 {9,0,12,16,0,14,12,0},{7,0,11,14,0,16,14,0},
 {12,0,14,16,0,19,14,0},{12,0,0,0,0,0,0,0},
 {19,0,21,24,0,21,19,0},{16,0,19,16,0,14,12,0},
 {17,0,21,24,0,21,19,0},{14,0,19,17,0,16,14,0},
 {9,0,12,16,0,19,16,0},{17,0,16,14,0,11,7,0},
 {12,0,16,19,0,14,11,0},{12,0,0,0,0,0,0,0},
}
local roots={0,0,5,7,9,7,5,0,0,9,5,7,9,5,7,0}
function Score.Profile(kind,index)
 local depth=kind=='Mine' and math.clamp(index or 1,1,10) or 0
 local darkness=kind=='Graveyard' and 1 or math.max(0,depth-4)/6
 return {Kind=kind,Depth=depth,Darkness=darkness,Minor=darkness>=1/3,
  Register=(kind=='Graveyard' or depth>=8) and -12 or 0}
end
local function pitch(note,p)
 if p.Minor then
  local pc=note%12
  if pc==4 or pc==9 or pc==11 then note-=1 end
 end
 return note+p.Register
end
function Score.Events(p,step)
 local bar=math.floor(step/8)%16+1;local pulse=step%8+1
 local root=roots[bar];local events={}
 local function add(note,gain,length,voice)
  table.insert(events,{Pitch=pitch(note,p),Gain=gain,Length=length,Voice=voice})
 end
 -- Melody keeps its rhythm and opening rising figure in every arrangement.
 local m=melody[bar][pulse]
 if m~=0 and not (p.Kind=='Graveyard' and bar%2==0 and pulse>4) then
  add(m,.14-p.Darkness*.025,.42+p.Darkness*.42,'Melody')
 end
 if pulse==1 or pulse==5 then
  add(root-24+(pulse==5 and 7 or 0),.10,.95,'Bass')
 end
 if pulse==1 then
  add(root-12,.038,1.9,'Harmony');add(root-8,.032,1.9,'Harmony');add(root-5,.03,1.9,'Harmony')
 end
 -- Light, lilting arpeggios give the village and first four rooms a playful bed.
 if p.Darkness==0 and pulse%2==0 then
  local arp={0,7,12,4}
  add(root+arp[pulse/2],p.Kind=='Village' and .055 or .045,.26,'Arpeggio')
 elseif p.Darkness>0 and pulse==7 then
  add(root+7,.035,.8,'Echo')
 end
 -- Suspended seconds begin after room4; deepest rooms add a quiet tritone.
 if p.Darkness>0 and pulse==3 then add(root+2,.025*p.Darkness,1.2,'Suspension') end
 if p.Darkness>=.8 and bar%4==0 and pulse==7 then add(root+6,.025,1.5,'Unease') end
 return events
end
return Score
