local Players = game:GetService("Players")
local Mining = require(script.Parent.MiningService)
local feedback = game.ReplicatedStorage.Mining.Feedback
local Pickups = {}

-- Server owns the value and the one-time claim. Supports additional coin piles.
function Pickups.Collect(player, pile)
	if not player:GetAttribute("ProfileReady") or not pile.Parent or pile:GetAttribute("Collected") then return false end
	local value = pile:GetAttribute("CoinValue")
	if typeof(value) ~= "number" or value <= 0 or value % 1 ~= 0 then return false end
	local cash = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Cash")
	if not cash or not Mining.Near(player, pile, 4) then return false end
	-- No yielding between claim, payout and removal, even with simultaneous touches.
	pile:SetAttribute("Collected", true)
	cash.Value += value
	pile:Destroy()
	feedback:FireClient(player, "+$" .. value .. " collected!")
	return true
end

function Pickups.Bind(pile)
	pile.Touched:Connect(function(hit)
		local character = hit:FindFirstAncestorOfClass("Model")
		local player = character and Players:GetPlayerFromCharacter(character)
		if player then Pickups.Collect(player, pile) end
	end)
	-- Touch events can miss characters moved onto a trigger or standing still.
	-- Check the pile's footprint too, without relying on a client collection request.
	local elapsed = 0
	local connection
	connection = game:GetService("RunService").Heartbeat:Connect(function(dt)
		if not pile.Parent then connection:Disconnect(); return end
		elapsed += dt
		if elapsed < 0.1 then return end
		elapsed = 0
		for _, player in ipairs(Players:GetPlayers()) do
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if root then
				local offset = pile.CFrame:PointToObjectSpace(root.Position)
				if math.abs(offset.X) <= pile.Size.X/2 + 0.5 and math.abs(offset.Z) <= pile.Size.Z/2 + 0.5 and math.abs(offset.Y) <= 5 then
					if Pickups.Collect(player,pile) then break end
				end
			end
		end
	end)
	pile.Destroying:Connect(function() connection:Disconnect() end)
end
return Pickups
