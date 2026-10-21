-- Map construction is independent of player economy and mining rules.
local World = {}
function World.Build()
	local map = Instance.new("Model")
	map.Name = "MiningValley"
	map.Parent = workspace
	local function part(name, size, position, color, material)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Position = name, size, position
		p.Anchored = true
		p.Color = color
		p.Material = material or Enum.Material.Slate
		p.TopSurface = Enum.SurfaceType.Smooth
		p.Parent = map
		return p
	end
	local function sign(p, text)
		local ore = p:GetAttribute("OreType")
		local direction = ore == "Clay" and Vector3.new(-1,0,0) or ore == "Copper" and Vector3.new(0,0,-1) or Vector3.new(1,0,0)
		local board = part(p.Name .. "Sign", Vector3.new(16, 4, 0.4), p.Position + Vector3.new(0, p.Size.Y / 2 + (ore and 3 or 8), 0), Color3.fromRGB(25,30,38), Enum.Material.Wood)
		board.CanCollide = false
		if not ore then board.Position += Vector3.new(-16,0,0) end
		board.CFrame = CFrame.lookAt(board.Position, board.Position + direction)
		for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.CanvasSize = Vector2.new(640,160)
		gui.AlwaysOnTop = false
		gui.Parent = board
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 0.2
		label.BackgroundColor3 = Color3.fromRGB(25, 30, 38)
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Font = Enum.Font.GothamBold
		label.TextSize = 32
		label.TextWrapped = true
		label.Text = text
		label.Parent = gui
		end
	end
	local stone = Color3.fromRGB(74, 83, 84)
	part("Ground", Vector3.new(150, 2, 150), Vector3.new(0, -1, 0), Color3.fromRGB(85, 113, 82), Enum.Material.Grass)
	-- A central rock mass and outer cliffs leave a continuous rectangular loop.
	part("CentralRidge", Vector3.new(56, 22, 56), Vector3.new(0, 11, 0), stone)
	for _, z in ipairs({-70, 70}) do part("Cliff", Vector3.new(150, 26, 10), Vector3.new(0, 13, z), stone) end
	for _, x in ipairs({-70, 70}) do part("Cliff", Vector3.new(10, 26, 130), Vector3.new(x, 13, 0), stone) end
	local path = Color3.fromRGB(164, 151, 119)
	for _, z in ipairs({-44, 44}) do part("LoopPath", Vector3.new(106, 0.12, 23), Vector3.new(0, 0.06, z), path, Enum.Material.Ground) end
	for _, x in ipairs({-44, 44}) do part("LoopPath", Vector3.new(23, 0.12, 106), Vector3.new(x, 0.06, 0), path, Enum.Material.Ground) end
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "CampSpawn"
	spawn.Size = Vector3.new(7, 1, 7)
	spawn.Position = Vector3.new(-44, 0.5, 34)
	spawn.Anchored, spawn.Neutral = true, true
	spawn.Duration = 0
	spawn.Parent = map
	local sell = part("SellPoint", Vector3.new(12, 0.5, 12), Vector3.new(-44, 0.25, 48), Color3.fromRGB(75, 201, 123), Enum.Material.Neon)
	sign(sell, "SELL ORE\nHold E to empty your bag")
	local walls = {}
	local config = require(game.ReplicatedStorage.Mining.Config)
	local positions = {Clay = Vector3.new(-29, 6, 20), Copper = Vector3.new(5, 6, -29), Coal = Vector3.new(29, 6, 10)}
	for _, name in ipairs({"Clay", "Copper", "Coal"}) do
		local ore = config.Ores[name]
		local size = name == "Copper" and Vector3.new(18, 12, 3) or Vector3.new(3, 12, 18)
		local wall = part(name .. "Wall", size, positions[name], ore.Color)
		wall:SetAttribute("OreType", name)
		local required = ({Clay = "Wooden", Copper = "Copper", Coal = "Iron"})[name]
		sign(wall, name:upper() .. "  |  $" .. ore.Value .. " each\n" .. required .. " Pickaxe or better • Hold E")
		walls[#walls + 1] = wall
	end
	sign(spawn, "MINING VALLEY\nEquip pickaxe [1] • Follow the loop")
	return walls, sell
end
return World
