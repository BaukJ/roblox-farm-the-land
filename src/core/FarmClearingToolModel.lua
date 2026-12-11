local Model={}

local function piece(parent,name,size,frame,color,material)
	local part=Instance.new("Part")
	part.Name=name
	part.Size=size
	part.CFrame=frame
	part.Color=color
	part.Material=material
	part.Anchored=true
	part.CanCollide=false
	part.CanTouch=false
	part.CanQuery=false
	part.Massless=true
	part.CastShadow=false
	part.Parent=parent
	return part
end

function Model.Build(parent,kind)
	local axe=kind=="Axe"
	local handle=piece(parent,"Handle",Vector3.new(.18,1.35,.18),CFrame.new(0,0,0),Color3.fromRGB(118,75,42),Enum.Material.Wood)
	local grip=piece(parent,"Grip",Vector3.new(.25,.22,.23),CFrame.new(0,-.38,.01),Color3.fromRGB(57,49,42),Enum.Material.SmoothPlastic)
	local bladeColor=Color3.fromRGB(190,207,212)
	local blade=piece(parent,axe and "Axe blade" or "Machete blade",axe and Vector3.new(.68,.48,.13) or Vector3.new(.24,.76,.11),
		CFrame.new(axe and .34 or .08,axe and .49 or 1.02,0)*CFrame.Angles(0,0,axe and -.12 or -.08),bladeColor,Enum.Material.Metal)
	if axe then
		local edge=piece(parent,"Axe edge",Vector3.new(.16,.53,.14),CFrame.new(.61,.45,0)*CFrame.Angles(0,0,-.18),Color3.fromRGB(221,228,226),Enum.Material.Metal)
		edge.Shape=Enum.PartType.Wedge
	else
		local point=piece(parent,"Machete tip",Vector3.new(.18,.22,.11),CFrame.new(.15,1.43,0)*CFrame.Angles(0,0,.5),Color3.fromRGB(221,228,226),Enum.Material.Metal)
		point.Shape=Enum.PartType.Wedge
	end
	for _,part in parent:GetChildren() do
		if not part:IsA("BasePart") or part==handle then continue end
		local weld=Instance.new("WeldConstraint")
		weld.Part0=handle;weld.Part1=part;weld.Parent=part
	end
	local anchored=not parent:IsA("Tool")
	for _,part in parent:GetChildren() do
		if part:IsA("BasePart") then part.Anchored=anchored end
	end
	return handle
end

return Model
