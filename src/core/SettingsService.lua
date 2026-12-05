local Settings={}
function Settings.Set(player,id,enabled)
 if player:GetAttribute("ProfileReady")~=true then return false end
 if id=="RunSpeedLimit" then
  if player:GetAttribute("RunSpeedLimitEnabled")~=true or typeof(enabled)~="number" or enabled%5~=0 or enabled<25 or enabled>100 then return false end
  if player:GetAttribute(id)==enabled then return false end
  player:SetAttribute(id,enabled)
  return true
 end
 if (id~="AutoMine" and id~="AutoRun") or typeof(enabled)~="boolean" then return false end
 if (player:GetAttribute(id) or 0)<1 or id=="AutoRun" and (player:GetAttribute("Run") or 0)<1 then return false end
 if player:GetAttribute(id.."Enabled")==enabled then return false end
 player:SetAttribute(id.."Enabled",enabled)
 return true
end
return Settings
