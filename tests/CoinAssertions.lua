local occupants={}
local heartbeat
local Players={GetPlayers=function() return occupants end}
local Mining={Near=function() return true end}
local feedback={FireClient=function() end}
game={GetService=function() return {Heartbeat={Connect=function(_,callback) heartbeat=callback end}} end}
local function run(Pickups)
 local spawned=0;Pickups.SpawnVillageCoin=function() spawned+=1 end
 Pickups.Start();heartbeat(300);assert(spawned==0,"Coin spawned on empty server")
 occupants={{}};heartbeat(299);assert(spawned==0);heartbeat(1);assert(spawned==1)
 heartbeat(300);assert(spawned==2,"One shared spawn per five minutes")
 occupants={};heartbeat(1);occupants={{}};heartbeat(299);assert(spawned==2);heartbeat(1);assert(spawned==3)
 local cash={Value=10};local stats={FindFirstChild=function() return cash end};local p={leaderstats=stats,GetAttribute=function() return true end,FindFirstChild=function() return stats end}
 local attributes={CoinValue=1};local pile={Parent=true,GetAttribute=function(_,id) return attributes[id] end,SetAttribute=function(_,id,v) attributes[id]=v end,Destroy=function(self) self.Parent=nil end}
 assert(Pickups.Collect(p,pile));assert(cash.Value==11 and not pile.Parent)
 assert(not Pickups.Collect(p,pile) and cash.Value==11,"Coin paid twice")
 print("PASS shared one-coin timer, empty-server reset and atomic single payout")
end
