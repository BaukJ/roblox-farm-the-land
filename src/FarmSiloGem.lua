local Gem={}

local crownColors={"72EDAB","35C87B","A6F2C1","3AAE70"}
local pavilionColors={"248A54","184836","35C87B","1E5B3C"}

local function buildHalf(model,root,height,colors,flip)
	local radius=.85
	for index,hex in colors do
		local frame=CFrame.Angles(0,(index-1)*math.pi/2+math.pi/4,flip)
		local facet=Instance.new("CornerWedgePart")
		facet.Name="Gem facet"
		facet.Size=Vector3.new(radius,height,radius)
		facet.CFrame=frame*CFrame.new(-radius/2,height/2,radius/2)
		facet.Color=Color3.fromHex(hex)
		facet.Material=Enum.Material.SmoothPlastic
		facet.CanCollide=false
		facet.CanTouch=false
		facet.CanQuery=false
		facet.Massless=true
		facet.Parent=model

		local weld=Instance.new("WeldConstraint")
		weld.Part0=root
		weld.Part1=facet
		weld.Parent=facet
	end
end

function Gem.Build(model)
	local root=Instance.new("Part")
	root.Name="GemRoot"
	root.Size=Vector3.new(.12,.12,.12)
	root.Transparency=1
	root.CanCollide=false
	root.CanTouch=false
	root.Massless=true
	root.Parent=model

	buildHalf(model,root,.48,crownColors,0)
	buildHalf(model,root,1.02,pavilionColors,math.pi)
	return root
end

return Gem
