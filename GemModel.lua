-- A cut emerald that follows the shared wallet icon. Use one faceted MeshPart
-- when runtime mesh generation is enabled; retain a fully local fallback otherwise.
local AssetService=game:GetService("AssetService")
local Gem={}

local palette={
	Color3.fromHex("184836"),Color3.fromHex("248A54"),Color3.fromHex("35C87B"),
	Color3.fromHex("24714B"),Color3.fromHex("3AAE70"),Color3.fromHex("72EDAB"),
	Color3.fromHex("1E5B3C"),Color3.fromHex("A6F2C1"),
}

local meshTemplate
local meshUnavailable=false

local function createMeshTemplate()
	local mesh=AssetService:CreateEditableMesh()
	if not mesh then return nil end
	local vertices={}
	local function vertex(position)
		local id=mesh:AddVertex(position)
		vertices[id]=position
		return id
	end
	local function ring(radius,height,count,phase)
		local ids={}
		for index=1,count do
			local angle=(index-1)*2*math.pi/count+(phase or 0)
			ids[index]=vertex(Vector3.new(math.cos(angle)*radius,height,math.sin(angle)*radius))
		end
		return ids
	end
	local function face(a,b,c,color,outward)
		local normal=(vertices[b]-vertices[a]):Cross(vertices[c]-vertices[a])
		if normal:Dot(outward)<0 then b,c=c,b end
		normal=(vertices[b]-vertices[a]):Cross(vertices[c]-vertices[a]).Unit
		local id=mesh:AddTriangle(a,b,c)
		local colorId=mesh:AddColor(color,1)
		mesh:SetFaceColors(id,{colorId,colorId,colorId})
		local normalId=mesh:AddNormal(normal)
		mesh:SetFaceNormals(id,{normalId,normalId,normalId})
	end
	local function band(upper,lower,colors,upwardBias)
		for index=1,8 do
			local nextIndex=index%8+1
			local a,b=upper[index],upper[nextIndex]
			local c,d=lower[index],lower[nextIndex]
			local outward=(vertices[a]+vertices[b]+vertices[c]+vertices[d])/4
			outward=Vector3.new(outward.X,upwardBias or 0,outward.Z)
			if outward.Magnitude<.001 then outward=Vector3.xAxis end
			outward=outward.Unit
			local shade=colors[(index-1)%#colors+1]
			face(a,b,c,shade,outward)
			face(b,d,c,colors[index%#colors+1],outward)
		end
	end

	local tableCenter=vertex(Vector3.new(0,.58,0))
	local tableRing=ring(.23,.58,8,math.pi/8)
	local crownRing=ring(.55,.38,8,math.pi/8)
	local girdleTop=ring(.86,.04,8,math.pi/8)
	local girdleBottom=ring(.86,-.08,8,math.pi/8)
	local culet=vertex(Vector3.new(0,-.64,0))

	for index=1,8 do
		local nextIndex=index%8+1
		face(tableCenter,tableRing[index],tableRing[nextIndex],palette[8],Vector3.yAxis)
	end
	band(tableRing,crownRing,{palette[6],palette[3],palette[5]},.6)
	band(crownRing,girdleTop,{palette[2],palette[4],palette[3],palette[1]},.38)
	band(girdleTop,girdleBottom,{palette[1],palette[2],palette[4]},0)
	for index=1,8 do
		local nextIndex=index%8+1
		local outward=(vertices[girdleBottom[index]]+vertices[girdleBottom[nextIndex]])/2
		outward=Vector3.new(outward.X,-.45,outward.Z).Unit
		face(girdleBottom[index],girdleBottom[nextIndex],culet,
			index%2==0 and palette[1] or palette[2],outward)
	end

	local content=Content.fromObject(mesh)
	local part=AssetService:CreateMeshPartAsync(content,{
		CollisionFidelity=Enum.CollisionFidelity.Box,
		RenderFidelity=Enum.RenderFidelity.Precise,
	})
	part.Name="Emerald"
	part.Size=Vector3.new(1.72,1.22,1.72)
	part.Color=Color3.new(1,1,1)
	part.Material=Enum.Material.Glass
	part.Reflectance=.1
	part.Anchored=false
	part.CanCollide=false
	part.CanTouch=false
	part.CanQuery=false
	part.Massless=true
	return part
end

local function buildFallback(parent)
	local root=Instance.new("Part")
	root.Name="GemRoot"
	root.Size=Vector3.new(.12,.12,.12)
	root.Transparency=1
	root.Anchored=false
	root.CanCollide=false
	root.CanTouch=false
	root.CanQuery=true
	root.Massless=true
	root.CFrame=CFrame.new()
	root.Parent=parent

	local function piece(name,size,position,color,shape,rotation,material,transparency)
		local part=Instance.new("Part")
		part.Name=name
		part.Shape=shape or Enum.PartType.Block
		part.Size=size
		part.CFrame=CFrame.new(position)*rotation
		part.Color=color
		part.Material=material or Enum.Material.Glass
		part.Transparency=transparency or .04
		part.Reflectance=.08
		part.Anchored=false
		part.CanCollide=false
		part.CanTouch=false
		part.CanQuery=false
		part.Massless=true
		part.Parent=parent
		local weld=Instance.new("WeldConstraint")
		weld.Part0=root
		weld.Part1=part
		weld.Parent=part
		return part
	end

	piece("Emerald body",Vector3.new(1.28,1.12,1.28),Vector3.new(0,0,0),palette[1],Enum.PartType.Ball,CFrame.new())
	piece("Bright table",Vector3.new(.92,.12,.92),Vector3.new(0,.52,0),palette[6],Enum.PartType.Cylinder,CFrame.Angles(0,0,math.pi/2),Enum.Material.Glass)
	piece("Lower point",Vector3.new(.22,.34,.22),Vector3.new(0,-.57,0),palette[2],Enum.PartType.Ball,CFrame.new())
	for index=1,8 do
		local angle=(index-1)*math.pi/4
		local direction=Vector3.new(math.cos(angle),0,math.sin(angle))
		local color=palette[(index%6)+2]
		local upper=piece("Crown facet",Vector3.new(.48,.54,.56),direction*.34+Vector3.new(0,.16,0),color,
			Enum.PartType.Block,CFrame.Angles(0,-angle,math.rad(index%2==0 and 12 or -12)),Enum.Material.Glass,.08)
		upper.Shape=Enum.PartType.Block
		local lower=piece("Pavilion facet",Vector3.new(.42,.42,.5),direction*.3+Vector3.new(0,-.27,0),palette[index%2==0 and 1 or 4],
			Enum.PartType.Block,CFrame.Angles(0,-angle,math.rad(index%2==0 and -14 or 14)),Enum.Material.Glass,.06)
		lower.Shape=Enum.PartType.Block
	end
	return root
end

function Gem.Build(parent)
	if not meshUnavailable and not meshTemplate then
		local ok,result=pcall(createMeshTemplate)
		if ok and result then
			meshTemplate=result
		else
			meshUnavailable=true
		end
	end

	if meshTemplate then
		local root=meshTemplate:Clone()
		root.Name="GemRoot"
		root.Parent=parent
		return root
	end
	return buildFallback(parent)
end

return Gem
