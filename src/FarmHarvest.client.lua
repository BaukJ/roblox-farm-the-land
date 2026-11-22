local shared=game.ReplicatedStorage:WaitForChild("Mining")
local Audio=require(shared.Audio)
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
