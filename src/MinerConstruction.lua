local Economy=require(script.Parent.Economy)
local remote=game.ReplicatedStorage.Mining.MinerBuildStatus
local Construction={};local pending={}
function Construction.Start(player,key)
 if pending[player] then return "A miner is already being built." end
 local message,item=Economy.PurchaseMiner(player,key)
 if not item then remote:FireClient(player,"Rejected");return message end
 -- Reserve the paid item immediately so leaving during construction cannot lose it.
 -- Building is transient; saved items are available normally on the next join.
 item:SetAttribute("Building",true);pending[player]=item
 remote:FireClient(player,"Start",item.Name,key,workspace:GetServerTimeNow()+3)
 task.delay(3,function()
  if pending[player]~=item then return end
  pending[player]=nil
  if item.Parent then item:SetAttribute("Building",false) end
  if player.Parent then player:SetAttribute("MinerBuiltTipTriggered",true);remote:FireClient(player,"Complete",item.Name) end
 end)
end
function Construction.Cancel(player)
 pending[player]=nil
 if player.Parent then remote:FireClient(player,"Rejected") end
end
game.Players.PlayerRemoving:Connect(function(player) pending[player]=nil end)
return Construction
