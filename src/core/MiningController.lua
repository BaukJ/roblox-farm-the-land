local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Mining.Config)
local Progression = require(game.ReplicatedStorage.Mining.Progression)
local Mining = require(script.Parent.MiningService)
local Shortcuts = require(script.Parent.ShortcutsService)
local Energy = require(script.Parent.SprintService)
local Items = require(script.Parent.BagItems)
local Forest=require(script.Parent.ForestService)
local function check(player,wall)
 if wall:GetAttribute("SpiderTarget") then return Forest.Check(player,wall) end
 if wall:GetAttribute("RequiredStrength") then return Shortcuts.Check(player,wall) end
 return Mining.Check(player,wall)
end
local cycle = game.ReplicatedStorage.Mining.MiningCycle
local feedback = game.ReplicatedStorage.Mining.Feedback
local Controller = {}
local sessions = {}
local attempts = {}

function Controller.Stop(player)
	if sessions[player] then
		sessions[player] = nil
		cycle:FireClient(player, "Stop")
	end
end

local function automaticAllowed(player)
 return player:GetAttribute("ProfileReady")==true and Progression.Level(player,"AutoMine")>0 and player:GetAttribute("AutoMineEnabled")==true and not player:GetAttribute("Teleporting")
end
function Controller.Start(player, wall, automatic)
	if sessions[player] or automatic and not automaticAllowed(player) then return end
	local now = os.clock()
	if now - (attempts[player] or -math.huge) < 0.12 then return end
	attempts[player] = now
	local map = workspace:FindFirstChild("MiningValley")
	if typeof(wall) ~= "Instance" or not wall:IsA("BasePart") or not map then return end
 local passage=wall.Parent==map:FindFirstChild("Shortcuts") and wall:GetAttribute("RequiredStrength")
 local spider=(wall.Parent==map or wall.Parent==map:FindFirstChild("Halloween forest")) and wall:GetAttribute("SpiderTarget")==true
 local winter=wall:GetAttribute("SnowMound")==true and map:FindFirstChild("Christmas valley")
 local snow=winter and wall.Parent==winter:FindFirstChild("Snow mounds")
 if not passage and not spider and not snow and (wall.Parent~=map or not wall:GetAttribute("OreType")) then return end
	if not player:FindFirstChild("Inventory") then return end
	local valid, message = check(player, wall)
	if not valid then if not automatic then feedback:FireClient(player, message) end; return end
	local state = {Wall = wall, Tool = player.Character:FindFirstChildOfClass("Tool")}
	sessions[player] = state
	task.spawn(function()
		repeat
			local duration = Progression.Duration(player,state.Tool:GetAttribute("PickaxeId"))
			local deadline = workspace:GetServerTimeNow() + duration
			cycle:FireClient(player, "Start", deadline, duration, automatic==true)
			repeat
				RunService.Heartbeat:Wait()
				if sessions[player] ~= state then return end
				local canMine,reason = check(player, wall)
				if not canMine or state.Tool.Parent ~= player.Character or automatic and not automaticAllowed(player) then
     if not automatic and not canMine and reason then feedback:FireClient(player,reason) end
					Controller.Stop(player)
					return
				end
			until workspace:GetServerTimeNow() >= deadline
			if sessions[player] ~= state then return end
			local pick=Config.Pickaxes[state.Tool:GetAttribute("PickaxeId")]
   local result,success,amount
   if spider then result,success=Forest.Hit(player,wall) elseif passage then result,success=Shortcuts.Hit(player,wall) else result,success,amount=Mining.Mine(player,wall) end
   if success and pick then
    cycle:FireClient(player,"Hit",wall,amount)
    Energy.SpendMining(player,pick.EnergyCost or pick.Strength)
    local cost=spider and 4 or passage and wall:GetAttribute("RequiredStrength") or Config.Ores[snow and "Copper" or wall:GetAttribute("OreType")].WearCost
    if Items.Wear(player,cost) then result..=" • Pickaxe worn out!" end
   end
			if result then feedback:FireClient(player, result) end
			if not automatic and Progression.Level(player, "ContinuousMining") == 0 then break end
		until not check(player, wall)
		Controller.Stop(player)
	end)
end

function Controller.Cleanup(player)
	sessions[player] = nil
	attempts[player] = nil
end
return Controller
