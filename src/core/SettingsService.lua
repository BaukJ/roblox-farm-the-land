local Settings={}
function Settings.Set(player,id,enabled)
 if player:GetAttribute("ProfileReady")~=true or (id~="AutoMine" and id~="AutoRun") or typeof(enabled)~="boolean" then return false end
 if (player:GetAttribute(id) or 0)<1 or id=="AutoRun" and (player:GetAttribute("Run") or 0)<1 then return false end
 if player:GetAttribute(id.."Enabled")==enabled then return false end
 player:SetAttribute(id.."Enabled",enabled)
 return true
end
return Settings
