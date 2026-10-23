local Config=require(game.ReplicatedStorage.Mining.Config)
local Mining=require(script.Parent.MiningService)
local Items=require(script.Parent.BagItems)
local Energy=require(script.Parent.SprintService)
local Shortcuts={}
function Shortcuts.Check(player,barrier)
 local map=workspace:FindFirstChild("MiningValley")
 if not player:GetAttribute("ProfileReady") or not player:FindFirstChild("Shortcuts") then return false,"Progress is loading." end
 if not map or not map:FindFirstChild("Shortcuts") or barrier.Parent~=map.Shortcuts then return false end
 if player.Shortcuts:GetAttribute(barrier.Name)==true then return false end
 if not Mining.Near(player,barrier,Config.MiningRange) then return false,"Move closer to the cracked passage." end
 local tool=player.Character and player.Character:FindFirstChildOfClass("Tool")
 local pick=tool and Config.Pickaxes[tool:GetAttribute("PickaxeId")]
 if not pick or pick.Strength<barrier:GetAttribute("RequiredStrength") then return false,"Requires "..barrier:GetAttribute("PickaxeName").." pickaxe or better." end
 if not Items.CanHit(player,barrier:GetAttribute("RequiredStrength")) then return false,"This pickaxe is too worn for this rock. Choose another tool from your bag." end
 if not Energy.CanMine(player,pick.Strength) then return false,"Not enough energy to mine. Rest on a village bench." end
 return true
end
function Shortcuts.Hit(player,barrier)
 local valid,message=Shortcuts.Check(player,barrier); if not valid then return message end
 local hits=math.min(Config.PassageHits,(player.Shortcuts:GetAttribute(barrier.Name.."Hits") or 0)+1)
 player.Shortcuts:SetAttribute(barrier.Name.."Hits",hits)
 if hits==Config.PassageHits then player.Shortcuts:SetAttribute(barrier.Name,true); return "Passage wall cleared!",true end
 return "The passage cracks further.",true
end
return Shortcuts
