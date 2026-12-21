local Config=require(game.ReplicatedStorage.Mining.Config)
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
	feedback:FireClient(player, "+◉ " .. value .. " collected!", "CoinPickup")
	return true
end

function Pickups.Bind(pile,collect)
 collect=collect or Pickups.Collect
 game:GetService("CollectionService"):AddTag(pile,"DroppedItem")
	pile.Touched:Connect(function(hit)
		local character = hit:FindFirstAncestorOfClass("Model")
		local player = character and Players:GetPlayerFromCharacter(character)
		if player then collect(player, pile) end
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
					if collect(player,pile) then break end
				end
			end
		end
	end)
	pile.Destroying:Connect(function() connection:Disconnect() end)
end
function Pickups.SpawnVillageCoin(onCollected)
 local map=workspace:FindFirstChild(Config.WorldName)
 local floor=map and map:FindFirstChild(Config.CoinFloor,true)
 if not floor then return end
 local random=Random.new()
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={}
 params.RespectCanCollide=true
 local farm=map:GetAttribute("FarmMarket")
 local center=farm and Vector3.new(0,floor.Position.Y,0) or floor.Position
 for attempt=1,40 do
  local point=center+Vector3.new(random:NextNumber(-Config.CoinScatter.X,Config.CoinScatter.X),0,random:NextNumber(-Config.CoinScatter.Z,Config.CoinScatter.Z))
  local hit=workspace:Raycast(point+Vector3.new(0,30,0),Vector3.new(0,-40,0),params)
  if hit and (hit.Instance==floor or farm and hit.Instance:GetAttribute("FarmCoinFloor")) then
   local coin=Instance.new("Part");coin.Name="VillageCoin";coin.Size=Vector3.new(3,1,3)
   coin.CFrame=CFrame.new(hit.Position+Vector3.new(0,.3,0));coin.Transparency=1;coin.Anchored=true;coin.CanCollide=false
   local visual=Instance.new("Part");visual.Name="Coin";visual.Shape=Enum.PartType.Cylinder;visual.Size=Vector3.new(.25,1.4,1.4)
   visual.CFrame=coin.CFrame*CFrame.Angles(0,0,math.pi/2);visual.Anchored=true;visual.CanCollide=false
   visual.Color=Color3.fromRGB(255,201,55);visual.Material=Enum.Material.Metal;visual.Parent=coin
   coin:SetAttribute("CoinValue",Config.FarmCoinScale or 1);coin.Parent=map
   Pickups.Bind(coin,onCollected and function(player,pile)
    if not Pickups.Collect(player,pile) then return false end
    onCollected(player)
    return true
   end)
   return coin
  end
 end
end
function Pickups.Start(onVillageCoinCollected)
 local elapsed=0
 game:GetService("RunService").Heartbeat:Connect(function(dt)
  if #Players:GetPlayers()==0 then elapsed=0;return end
  elapsed+=dt
  if elapsed>=60 then elapsed-=60;Pickups.SpawnVillageCoin(onVillageCoinCollected) end
 end)
end
return Pickups
