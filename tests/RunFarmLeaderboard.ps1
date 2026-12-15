$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$source=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/FarmLeaderboard.lua')
$start=$source.IndexOf('local Service={}')
if($start -lt 0){throw 'Farm leaderboard module body not found'}
$prelude=@'
local Config={WorldName='Farm',Features={FractionalCoins=true},EarningsDataStore='earnings',RebirthsDataStore='rebirths',TotalCoinsEarnedDataStore='native',ProfileDataStore='profiles'}
local Run={Studio=false}
function Run:IsStudio() return self.Studio end
local function makeStore()
 local s={Values={},Writes=0,Fail=false}
 function s:SetAsync(key,value)
  if self.Fail then error('temporary failure') end
  self.Values[key]=value;self.Writes+=1
 end
 return s
end
local earnings,rebirths,native=makeStore(),makeStore(),makeStore()
local Stores={}
function Stores:GetOrderedDataStore(name) return ({earnings=earnings,rebirths=rebirths,native=native})[name] end
function Stores:GetDataStore() return {} end
local saved
local Profiles={OnSaved=function(callback) saved=callback end}
local board={GetAttribute=function(_,key) return key=='FarmEarningsBoard' and true or 'frame' end}
local map={FindFirstChild=function() return board end}
local workspace={WaitForChild=function() return map end}
local script={Parent={FarmMarket={}}}
local function require() return {LeaderboardPlacement=function() return 'frame',1 end} end
local task={spawn=function() end,wait=function() end}
local Players,Http,Rules,Board,CrownRanks,Progression={},{},{},{},{},{}
'@
$assertions=@'
service.Start()
assert(saved,'save listener registered')
saved(123,0,false,0,12);service.Flush()
assert(rebirths.Values['123']==12 and rebirths.Writes==1,'saved rebirth count written')
saved(123,0,false,0,12);service.Flush()
assert(rebirths.Writes==1,'unchanged count is not rewritten')
saved(123,0,false,0,13);service.Flush()
assert(rebirths.Values['123']==12,'repeat writes are throttled')
saved(123,0,true,0,13);service.Flush()
assert(rebirths.Values['123']==13,'final save bypasses throttle')
saved(123,0,true,0,0);service.Flush()
assert(rebirths.Values['123']==0,'reset is reflected')
rebirths.Fail=true
saved(456,0,false,0,4);service.Flush()
assert(rebirths.Values['456']==nil,'failed write is not marked saved')
rebirths.Fail=false;service.Flush()
assert(rebirths.Values['456']==4,'failed write is retried')
service.Update({UserId=789},0,100)
saved(789,0,true,0,2);service.Flush()
assert(earnings.Values['789'] and rebirths.Values['789']==2,'earnings and rebirths use separate stores')
assert(native.Values['789']==100 and earnings.Values['789']~=100,'native store contains actual coins')
service.Update({UserId=789},0,12345.75)
saved(789,0,false,0,2);service.Flush()
assert(native.Values['789']==100,'native writes are throttled')
native.Fail=true
saved(789,0,true,0,2);service.Flush()
assert(native.Values['789']==100,'failed native write is not marked saved')
native.Fail=false;service.Flush()
assert(native.Values['789']==12345,'native writes retry and use whole coins')
service.Update({UserId=789},0,1e30)
saved(789,0,true,0,2);service.Flush()
assert(native.Values['789']==EarningsScore.NativeMaximum,'native score stays within the integer limit')
assert(EarningsScore.Native(-1)==0 and EarningsScore.Native(0/0)==0 and EarningsScore.Native(math.huge)==0)
service.Update({UserId=789},0,0)
saved(789,0,true,0,0);service.Flush()
assert(native.Values['789']==0,'reset updates the native store')
saved(999,0,false,0,-1);service.Flush()
assert(rebirths.Values['999']==nil,'invalid counts are ignored')
Run.Studio=true;saved(888,0,true,0,3);service.Flush()
assert(rebirths.Values['888']==nil,'Studio does not write live scores')
assert(native.Values['888']==nil,'Studio does not write native scores')
print('PASS: Farm earnings and rebirth leaderboard saves, limits, throttling, reset, retry and Studio guard')
'@
$score=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/FarmEarningsScore.lua')
$bundle=$prelude+"`nlocal EarningsScore=(function()`n"+$score+"`nend)()`nlocal service=(function()`n"+$source.Substring($start)+"`nend)()`n"+$assertions
$target=Join-Path $root '.tools/FarmLeaderboardTests.lua'
[IO.File]::WriteAllText($target,$bundle,(New-Object Text.UTF8Encoding($false)))
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Farm leaderboard checks failed'}
