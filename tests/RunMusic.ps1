$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$source=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/MusicScore.lua')
$checks=@'
local previous=-1
for depth=1,10 do
 local p=Score.Profile('Mine',depth)
 assert(p.Darkness>=previous);previous=p.Darkness
 if depth<=4 then assert(p.Darkness==0 and not p.Minor and p.Register==0) end
 for step=0,255 do
  local events=Score.Events(p,step)
  assert(#events<=6)
  for _,e in events do
   assert(e.Gain>0 and e.Gain<=.15 and e.Length>0 and e.Pitch>=-36 and e.Pitch<=30)
  end
 end
end
local village=Score.Events(Score.Profile('Village'),0)
local deep=Score.Events(Score.Profile('Mine',10),0)
local grave=Score.Profile('Graveyard')
assert(grave.Darkness==1 and grave.Minor and grave.Register==-12)
assert(village[1].Pitch%12==deep[1].Pitch%12,'Shared opening motif lost')
assert(Score.Events(Score.Profile('Mine',4),2)[1].Pitch==16)
assert(Score.Events(Score.Profile('Mine',10),2)[1].Pitch==3,'Deep minor third missing')
assert(#Score.Events(grave,13)<#Score.Events(Score.Profile('Village'),13),'Graveyard needs breathing space')
local villageProfile=Score.Profile('Village')
local christmas=Score.Profile('Christmas')
for step=0,127 do
 local normal=Score.Events(villageProfile,step)
 local festive=Score.Events(christmas,step)
 assert(#festive<=6)
 if normal[1] and normal[1].Voice=='Melody' then
  assert(festive[1].Voice=='Melody' and festive[1].Pitch==normal[1].Pitch,'Christmas melody changed')
 end
 local bellCount=0
 for _,event in festive do
  if event.Voice=='Bell' then
   assert(event.Pitch>=12 and event.Pitch<=33 and event.Gain<=.05)
   bellCount+=1
  end
 end
 assert(bellCount==step%2,'Christmas bells should play on the offbeats')
end
assert(village[2].Length>=4*Score.Tick,'Bass should bridge half-bar changes')
assert(village[3].Length>=8*Score.Tick,'Harmony should bridge bar changes')
assert(Score.Events(grave,0)[3].Length<8*Score.Tick,'Graveyard harmony should stay sparse')
print('PASS music: shared melody, sustained backing, Christmas bells, mine depth, sparse graveyard and voice bounds')
'@
$target=Join-Path $root '.tools/MusicTests.lua'
[IO.File]::WriteAllText($target,"local Score=(function()`n"+$source+"`nend)()`n"+$checks)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Music score checks failed'}
