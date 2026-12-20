local CoinPile={}

function CoinPile.Build(model)
	local root=Instance.new("Part")
	root.Name="Coin pile pivot"
	root.Size=Vector3.new(.12,.12,.12)
	root.Transparency=1
	root.CanCollide=false
	root.CanTouch=false
	root.CanQuery=false
	root.Parent=model

	local function disc(name,frame,diameter,thickness,tint)
		local part=Instance.new("Part")
		part.Name=name
		part.Shape=Enum.PartType.Cylinder
		part.Size=Vector3.new(thickness,diameter,diameter)
		part.CFrame=frame*CFrame.Angles(0,0,math.pi/2)
		part.Color=Color3.fromHex(tint)
		part.Material=Enum.Material.Metal
		part.CanCollide=false
		part.CanTouch=false
		part.CanQuery=false
		part.Massless=true
		part.Parent=model
		local weld=Instance.new("WeldConstraint")
		weld.Part0=root
		weld.Part1=part
		weld.Parent=part
	end

	for _,stack in {{-.59,-.19,5},{.50,-.09,3},{.03,.64,2}} do
		local x,z,count=table.unpack(stack)
		for index=1,count do
			local height=(index-.5)*.14
			disc("Gold coin",CFrame.new(x,height,z),.96,.13,index%2==0 and "E8A932" or "D58A19")
		end
		disc("Coin face",CFrame.new(x,count*.14+.006,z),.77,.035,"FFCB51")
		disc("Mint stamp",CFrame.new(x,count*.14+.026,z),.31,.02,"FFE58B")
	end
	return root
end

return CoinPile
