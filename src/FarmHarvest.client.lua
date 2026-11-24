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
shared:WaitForChild("FarmWaterFX").OnClientEvent:Connect(function(origin,target,tool,key)
	local can=cans[key]
	if not can then return end
	local camera=workspace.CurrentCamera
	if not camera or (camera.CFrame.Position-target).Magnitude>90 then return end
	local effect=Instance.new("Folder",workspace)
	effect.Name="Watering"
	local function drop(size,color)
		local part=Instance.new("Part",effect)
		part.Size=Vector3.one*size
		part.Shape=Enum.PartType.Ball
		part.Color=color
		part.Material=Enum.Material.Glass
		part.Anchored=true
		part.CanCollide=false
		part.CanQuery=false
		part.CanTouch=false
		part.CastShadow=false
		return part
	end
	local hidden=drop(.1,Color3.new())
	hidden.Transparency=1
	local start=Instance.new("Attachment",hidden)
	local finish=Instance.new("Attachment",hidden)
	start.WorldPosition=origin
	finish.WorldPosition=target
	local tint=Color3.fromHex(can.Water)
	local beam=Instance.new("Beam",hidden)
	beam.Attachment0=start
	beam.Attachment1=finish
	beam.FaceCamera=true
	beam.Width0=.18*can.Scale
	beam.Width1=.29*can.Scale
	beam.LightEmission=.28
	beam.Color=ColorSequence.new(tint,Color3.fromHex("458DC2"))
	beam.Transparency=NumberSequence.new(.25,.73)
	local drops={}
	for index=1,20 do
		local splash=index>13
		local droplet=drop(splash and .075 or .105,tint)
		droplet.Transparency=1
		drops[index]={Part=droplet,Phase=(index-1)*.043,Splash=splash,
			Spread=Vector3.new(rng:NextNumber(-.7,.7),0,rng:NextNumber(-.7,.7))}
	end
	local nozzle=tool and tool:FindFirstChild("Nozzle",true)
	local elapsed=0
	local connection
	connection=Run.RenderStepped:Connect(function(dt)
		elapsed+=dt
		if elapsed>=1.12 then
			connection:Disconnect();effect:Destroy();return
		end
		if nozzle and nozzle:IsDescendantOf(workspace) and elapsed<.75 then origin=nozzle.WorldPosition end
		start.WorldPosition=origin
		beam.Transparency=NumberSequence.new(math.clamp(.2+math.max(0,elapsed-.6)*4,0,1),math.clamp(.6+math.max(0,elapsed-.6)*4,0,1))
		for _,entry in drops do
			local time=(elapsed-entry.Phase)/.37
			local visible=time>=0 and time<=1
			entry.Part.Transparency=visible and (.18+.72*time) or 1
			if not visible then continue end
			if entry.Splash then
				entry.Part.Position=target+entry.Spread*time+Vector3.yAxis*(.5*math.sin(time*math.pi))
			else
				entry.Part.Position=origin:Lerp(target+entry.Spread,time)+Vector3.yAxis*(.65*math.sin(time*math.pi))
			end
		end
	end)
end)
