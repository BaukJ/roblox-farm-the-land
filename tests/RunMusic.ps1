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
print('PASS music: rooms1-4 major, monotonic descent, minor/deep register, shared motif, sparse graveyard, voice bounds')
'@
$target=Join-Path $root '.tools/MusicTests.lua'
[IO.File]::WriteAllText($target,"local Score=(function()`n"+$source+"`nend)()`n"+$checks)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Music score checks failed'}
