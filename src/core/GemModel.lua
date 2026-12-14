-- A small faceted green gem shaped and colored like the shared wallet icon.
local Gem={}

function Gem.Build(parent)
	local root=Instance.new("Part")
	root.Name="GemRoot"
	root.Size=Vector3.new(.12,.12,.12)
	root.Transparency=1
	root.Anchored=false
	root.CanCollide=false
	root.CanTouch=false
	root.CanQuery=true
	root.Massless=true
	root.Parent=parent
	local facets={
		{"248A54",Vector3.new(.42,.55,.32),Vector3.new(-.2,0,0),CFrame.Angles(0,0,math.rad(-18))},
		{"35C87B",Vector3.new(.42,.55,.32),Vector3.new(.2,0,0),CFrame.Angles(0,math.pi,math.rad(18))},
		{"184836",Vector3.new(.4,.58,.32),Vector3.new(0,-.04,-.15),CFrame.Angles(math.rad(90),0,0)},
		{"72EDAB",Vector3.new(.2,.16,.3),Vector3.new(0,.26,0),CFrame.Angles(0,0,0)},
	}
	for _,facet in facets do
		local piece=Instance.new("WedgePart")
		piece.Name="Gem facet"
		piece.Size=facet[2]
		piece.CFrame=root.CFrame*CFrame.new(facet[3])*facet[4]
		piece.Color=Color3.fromHex(facet[1])
		piece.Material=Enum.Material.Glass
		piece.Transparency=.08
		piece.Anchored=false
		piece.CanCollide=false
		piece.CanTouch=false
		piece.CanQuery=false
		piece.Massless=true
		piece.Parent=parent
		local weld=Instance.new("WeldConstraint")
		weld.Part0=root
		weld.Part1=piece
		weld.Parent=piece
	end
	local glint=Instance.new("Part")
	glint.Name="Gem glint"
	glint.Shape=Enum.PartType.Ball
	glint.Size=Vector3.new(.12,.12,.05)
	glint.CFrame=root.CFrame*CFrame.new(-.16,.24,.17)
	glint.Color=Color3.fromHex("F0FFF5")
	glint.Material=Enum.Material.Neon
	glint.Anchored=false
	glint.CanCollide=false
	glint.CanTouch=false
	glint.CanQuery=false
	glint.Massless=true
	glint.Parent=parent
	local weld=Instance.new("WeldConstraint")
	weld.Part0=root
	weld.Part1=glint
	weld.Parent=glint
	return root
end

return Gem
