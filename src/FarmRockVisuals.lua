-- The look of a rock or boulder lying on farm squares. The pieces are solid; clear a rock from beside it.
-- Pieces stay inside the squares they cover. Roblox keeps solid parts visible to rays, so ground checks hit
-- the stone; Plots.StandingTile then finds the plot from the farm grid.
local Visuals = {}

local stones = {"8E8A83","7B7871","9A958C","6F6D68","A29D93"}
local moss = Color3.fromHex("6D8F4E")

local function piece(model,name,size,frame,color,material,solid)
	local item = Instance.new("Part")
	item.Name = name
	item.Size = size
	item.CFrame = frame
	item.Color = color
	item.Material = material or Enum.Material.Slate
	item.Anchored = true
	item.CanCollide = solid ~= false
	item.CanTouch = false
	item.CanQuery = false
	item.Parent = model
	return item
end

-- center is the middle of the covered squares at ground level; boulders are the larger kind.
function Visuals.Build(parent,rock,center)
	local model = Instance.new("Model")
	model.Name = "Rock "..rock.Key
	model:SetAttribute("FarmRockKey",rock.Key)
	model:AddTag("FarmRock")
	model:SetAttribute("FarmRockCost",rock.Cost)
	model:SetAttribute("FarmRockRadius",rock.Size*4)
	model:SetAttribute("FarmRockCells",table.concat(rock.Cells,","))
	local seed = 0
	for index = 1,#rock.Key do seed = (seed*31+rock.Key:byte(index))%100003 end
	local random = Random.new(seed)
	local boulder = rock.Size>1
	local scale = boulder and 2 or 1
	local function tone() return Color3.fromHex(stones[random:NextInteger(1,#stones)]) end
	local function rotation()
		return CFrame.Angles(random:NextNumber(-.18,.18),random:NextNumber(0,math.pi*2),random:NextNumber(-.18,.18))
	end
	local mainSize = Vector3.new(4.6,3,4)*scale
	piece(model,"Boulder",mainSize,CFrame.new(center+Vector3.new(0,mainSize.Y/2-.35,0))*rotation(),tone())
	for index = 1,boulder and 5 or 3 do
		local size = Vector3.new(random:NextNumber(1.4,2.4),random:NextNumber(1.2,2.2),random:NextNumber(1.4,2.2))*scale
		local angle = random:NextNumber(0,math.pi*2)
		local reach = random:NextNumber(1.6,2.5)*scale
		local offset = Vector3.new(math.cos(angle)*reach,size.Y/2-.3,math.sin(angle)*reach)
		piece(model,"Rock "..index,size,CFrame.new(center+offset)*rotation(),tone())
	end
	for index = 1,boulder and 6 or 3 do
		local size = Vector3.one*random:NextNumber(.5,1.1)*math.sqrt(scale)
		local angle = random:NextNumber(0,math.pi*2)
		local reach = random:NextNumber(2.6,3.1)*scale
		piece(model,"Chunk "..index,size,CFrame.new(center+Vector3.new(math.cos(angle)*reach,size.Y/2-.2,math.sin(angle)*reach))*rotation(),tone())
	end
	-- A patch of moss on the top so the rock reads as old.
	piece(model,"Moss",Vector3.new(mainSize.X*.5,.25,mainSize.Z*.45),CFrame.new(center+Vector3.new(.3*scale,mainSize.Y-.3,-.2*scale)),moss,Enum.Material.Grass,false)
	local label = piece(model,"Label",Vector3.one*.2,CFrame.new(center+Vector3.new(0,mainSize.Y+.6,0)),Color3.new(1,1,1),Enum.Material.SmoothPlastic,false)
	label.Transparency = 1
	model.PrimaryPart = label
	model.Parent = parent
	return model
end

-- What the client needs to break a rock apart: where it was and the stones it was made of.
function Visuals.Pieces(model)
	local pieces = {}
	for _,item in model:GetChildren() do
		if item:IsA("BasePart") and (item.Name=="Boulder" or item.Name:find("^Rock ") or item.Name:find("^Chunk ")) and #pieces<14 then
			table.insert(pieces,{item.CFrame,item.Size,item.Color})
		end
	end
	return pieces
end

return Visuals
