local Config=require(game.ReplicatedStorage.Mining.Config)
local Mining=require(script.Parent.MiningService)
local Shortcuts={}
function Shortcuts.Open(player,barrier)
 if not player:GetAttribute("ProfileReady") or not player:FindFirstChild("Shortcuts") then return false end
 if player.Shortcuts:GetAttribute(barrier.Name) then return false end
 if not Mining.Near(player,barrier,13) then return false,"Move closer to the cracked pass." end
 local tool=player.Character and player.Character:FindFirstChildOfClass("Tool")
 local pick=tool and Config.Pickaxes[tool:GetAttribute("PickaxeId")]
 if not pick or pick.Strength<barrier:GetAttribute("RequiredStrength") then return false,"Requires the "..barrier:GetAttribute("PickaxeName").." pickaxe or better." end
 player.Shortcuts:SetAttribute(barrier.Name,true)
 return true,"Shortcut opened permanently!"
end
function Shortcuts.Bind(map)
 for _,barrier in ipairs(map.Shortcuts:GetChildren()) do
  barrier:FindFirstChild("OpenPass",true).Triggered:Connect(function(player)
   local _,message=Shortcuts.Open(player,barrier)
   if message then game.ReplicatedStorage.Mining.Feedback:FireClient(player,message) end
  end)
 end
end
return Shortcuts
