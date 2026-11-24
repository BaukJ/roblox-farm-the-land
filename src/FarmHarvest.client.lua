local shared=game.ReplicatedStorage:WaitForChild("Mining")
local Audio=require(shared.Audio)
local cans=require(shared.Config).FarmWateringCans
local Run=game:GetService("RunService")
local Debris=game:GetService("Debris")
local world=workspace:WaitForChild("MiningValley")
local effects={}
local rng=Random.new()
local ground=RaycastParams.new()
ground.FilterType=Enum.RaycastFilterType.Include
ground.FilterDescendantsInstances={world}
ground.RespectCanCollide=true

local function soundAt(center,cue)
	local anchor=Instance.new("Part")
	anchor.Name="Harvest audio"
	anchor.Size=Vector3.one*.2
	anchor.Position=center
	anchor.Anchored=true
	anchor.Transparency=1
	anchor.CanCollide=false
	anchor.CanTouch=false
	anchor.CanQuery=false
	anchor.Parent=workspace
	Audio.Play(cue,anchor)
	Debris:AddItem(anchor,2)
end

shared:WaitForChild("FarmPlantFX").OnClientEvent:Connect(function(position)
	local camera=workspace.CurrentCamera
	if camera and (camera.CFrame.Position-position).Magnitude<50 then
		soundAt(position,"FarmPlant")
	end
end)

shared:WaitForChild("FarmHarvestFX").OnClientEvent:Connect(function(center,parts,tree)
	if not tree then soundAt(center,"FarmCut") end
	local landed=false
	for _,spec in parts do
		local frame,size,color=table.unpack(spec)
		if #effects>=180 then break end
		local part=Instance.new("Part")
		part.Name=tree and "Falling fruit" or "Falling grain"
		part.Shape=Enum.PartType.Ball
		part.Size=size
		part.Color=color
		part.CFrame=frame
		part.Anchored=true
		part.CanCollide=false
		part.CanTouch=false
		part.CanQuery=false
		part.CastShadow=false
		part.Parent=workspace
		local direction=Vector3.new(frame.X-center.X,0,frame.Z-center.Z)
		local sideways=direction.Magnitude>.01 and direction.Unit or Vector3.xAxis
		table.insert(effects,{
			Part=part,Position=frame.Position,Rotation=frame.Rotation,
			Velocity=sideways*rng:NextNumber(1.3,3.3)+Vector3.yAxis*rng:NextNumber(.2,1.8),
			Spin=Vector3.new(rng:NextNumber(-5,5),rng:NextNumber(-4,4),rng:NextNumber(-6,6)),
			Radius=math.min(size.X,size.Y,size.Z)*.5,Age=0,
			Land=function()
				if landed then return end
				landed=true
				soundAt(center,tree and "FarmFruitFall" or "OreScatter")
			end,
		})
	end
end)

Run.RenderStepped:Connect(function(dt)
	dt=math.min(dt,.05)
	for i=#effects,1,-1 do
		local effect=effects[i]
		effect.Age+=dt
		if effect.Age>=1.65 then
			effect.Part:Destroy()
			table.remove(effects,i)
			continue
		end
		if not effect.Resting then
			effect.Velocity-=Vector3.yAxis*(32*dt)
			local move=effect.Velocity*dt
			local position=effect.Position+move
			local hit=workspace:Raycast(effect.Position,move-Vector3.yAxis*effect.Radius,ground)
			if hit and effect.Velocity.Y<0 then
				position=hit.Position+hit.Normal*effect.Radius
				effect.Land()
				if effect.Bounced then
					effect.Resting=true
					effect.Rotation*=CFrame.Angles(0,0,.7)
				else
					effect.Bounced=true
					local flat=Vector3.new(effect.Velocity.X,0,effect.Velocity.Z)
					effect.Velocity=flat*.45+Vector3.yAxis*math.max(1,-effect.Velocity.Y*.25)
				end
			end
			effect.Position=position
			effect.Rotation*=CFrame.Angles(effect.Spin.X*dt,effect.Spin.Y*dt,effect.Spin.Z*dt)
			effect.Part.CFrame=CFrame.new(position)*effect.Rotation
		end
		effect.Part.Transparency=math.clamp((effect.Age-1.05)/.6,0,1)
	end
end)
shared:WaitForChild("FarmWaterFX").OnClientEvent:Connect(function(origin,tool,key)
	local can=cans[key]
	local camera=workspace.CurrentCamera
	if not can or not camera or (camera.CFrame.Position-origin).Magnitude>90 then return end
	soundAt(origin,"FarmPour")
	local effect=Instance.new("Folder")
	effect.Name="Watering"
	effect.Parent=workspace
	local palette=type(can.Water)=="table" and can.Water or {can.Water}
	local colors={}
	for _,hex in palette do table.insert(colors,Color3.fromHex(hex)) end
	local droplets={}
	local nozzle=tool and tool:FindFirstChild("Nozzle",true)
	local gravity=Vector3.new(0,-74,0)
	local elapsed,credit=0,0
	local flow=.65
	local function emit()
		local offset=Vector3.new(rng:NextNumber(-.055,.055),rng:NextNumber(-.04,.04),rng:NextNumber(-.055,.055))
		local position=origin+offset
		local hit=workspace:Raycast(position,-Vector3.yAxis*12,ground)
		local height=hit and hit.Position.Y or position.Y-6
		local part=Instance.new("Part")
		part.Name="Water droplet"
		part.Size=Vector3.one*rng:NextNumber(.038,.081)
		part.Shape=Enum.PartType.Ball
		part.Color=colors[rng:NextInteger(1,#colors)]
		part.Material=Enum.Material.Glass
		part.Transparency=.10
		part.Position=position
		part.Anchored=true
		part.CanCollide=false
		part.CanQuery=false
		part.CanTouch=false
		part.CastShadow=false
		part.Parent=effect
		table.insert(droplets,{
			Part=part,Position=position,Floor=height,
			Velocity=Vector3.new(rng:NextNumber(-.65,.65),-rng:NextNumber(.7,2.1),rng:NextNumber(-.65,.65)),
		})
	end
	local connection
	connection=Run.RenderStepped:Connect(function(dt)
		elapsed+=dt
		if elapsed>=1.25 then
			connection:Disconnect()
			effect:Destroy()
			return
		end
		if nozzle and nozzle:IsDescendantOf(workspace) then origin=nozzle.WorldPosition end
		for index=#droplets,1,-1 do
			local droplet=droplets[index]
			droplet.Position+=droplet.Velocity*dt+gravity*(.5*dt*dt)
			droplet.Velocity+=gravity*dt
			if droplet.Position.Y<=droplet.Floor then
				droplet.Part:Destroy()
				table.remove(droplets,index)
			else
				droplet.Part.Position=droplet.Position
			end
		end
		if elapsed<flow then
			credit+=math.min(dt,.045)*(145+can.Scale*45)
			while credit>=1 do
				credit-=1
				emit()
			end
		end
	end)
end)
