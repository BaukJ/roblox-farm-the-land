local fs=require('@lune/fs');local r=require('@lune/roblox');local B=require('../src/LeaderboardBoard')
local game=r.deserializePlace(fs.readFile('MiningValley-Shop.rbxlx'));local server=game:GetService('ServerScriptService')
for _,name in {'LeaderboardBoard','WealthLeaderboard','WealthRules'} do
 local module=server:FindFirstChild(name) or r.Instance.new('ModuleScript');module.Name=name;module.Parent=server
end
local map=game:GetService('Workspace').MiningValley
local old=map:FindFirstChild('Village leaderboard')
local before={};for _,p in map:GetDescendants() do if p:IsA('BasePart') and p.CanCollide and not (old and p:IsDescendantOf(old)) then before[p]={p.CFrame,p.Size} end end
local board=B.Upgrade(map,r);local count=#board:GetDescendants();board=B.Upgrade(map,r);assert(#board:GetDescendants()==count)
assert(board.AllTime.Notice.Row10.Money and board.Server.Notice.Row10.PlayerName)
for p,v in before do assert(p.Parent and p.CFrame==v[1] and p.Size==v[2] and p.CanCollide) end
for _,obj in game:GetDescendants() do if obj:IsA('LuaSourceContainer') then
 local name=obj.Name..(obj.ClassName=='LocalScript' and '.client' or obj.ClassName=='Script' and '.server' or '')..'.lua'
 if fs.isFile('src/'..name) then obj.Source=fs.readFile('src/'..name) end
end end
fs.writeFile('.tools/LeaderboardBake.rbxlx',r.serializePlace(game,true))
print('PASS two-list wooden board, idempotence and unchanged village collision',count)
