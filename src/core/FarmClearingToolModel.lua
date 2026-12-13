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
	local handle=piece(parent,"Handle",Vector3.new(.22,1.8,.22),CFrame.new(0,0,0),Color3.fromRGB(118,75,42),Enum.Material.Wood)
	local grip=piece(parent,"Grip",Vector3.new(.29,.28,.27),CFrame.new(0,-.52,.01),Color3.fromRGB(57,49,42),Enum.Material.SmoothPlastic)
	local bladeColor=Color3.fromRGB(190,207,212)
	local blade=piece(parent,axe and "Axe blade" or "Machete blade",axe and Vector3.new(.92,.64,.17) or Vector3.new(.30,.55,.14),
		CFrame.new(axe and .47 or .08,axe and .66 or 1.03,0)*CFrame.Angles(0,0,axe and -.12 or -.08),bladeColor,Enum.Material.Metal)
	if axe then
		local edge=piece(parent,"Axe edge",Vector3.new(.22,.70,.17),CFrame.new(.83,.61,0)*CFrame.Angles(0,0,-.18),Color3.fromRGB(221,228,226),Enum.Material.Metal)
		edge.Shape=Enum.PartType.Wedge
	else
		-- Short overlapping metal segments form a visible inward sweep along the edge.
		piece(parent,"Machete curve 1",Vector3.new(.27,.48,.14),CFrame.new(.18,1.42,0)*CFrame.Angles(0,0,-.18),bladeColor,Enum.Material.Metal)
		piece(parent,"Machete curve 2",Vector3.new(.25,.43,.14),CFrame.new(.33,1.77,0)*CFrame.Angles(0,0,-.38),Color3.fromRGB(205,218,220),Enum.Material.Metal)
		local point=piece(parent,"Machete tip",Vector3.new(.22,.28,.14),CFrame.new(.51,2.04,0)*CFrame.Angles(0,0,.3),Color3.fromRGB(221,228,226),Enum.Material.Metal)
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
