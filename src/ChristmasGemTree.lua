-- A broad, snow-capped evergreen decorated with ripening gemstone clusters.
local Tree={}
local V,C=Vector3,CFrame
local function part(model,name,size,frame,color,material,shape)
	local p=Instance.new("Part")
	p.Name=name;p.Size=size;p.CFrame=frame;p.Color=Color3.fromHex(color);p.Material=material or Enum.Material.SmoothPlastic
	p.Shape=shape or Enum.PartType.Block;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
	p.Parent=model
	return p
end

local function wedge(model,name,a,b,width,color,material)
	local center=(a+b)/2
	local axis=(b-a).Unit
	local side=axis:Cross(V.zAxis)
	if side.Magnitude<.01 then side=axis:Cross(V.xAxis) end
	side=side.Unit
	local frame=C.fromMatrix(center,side,axis:Cross(side).Unit)
	local item=Instance.new("WedgePart")
	item.Name=name;item.Size=V.new(width,(b-a).Magnitude,width);item.CFrame=frame
	item.Color=Color3.fromHex(color);item.Material=material or Enum.Material.SmoothPlastic
	item.Anchored=true;item.CanCollide=false;item.CanTouch=false;item.CanQuery=false
	item.Parent=model
	return item
end

function Tree.Plant(model,crop,frame)
	local trunk=Instance.new("Part")
	trunk.Name="Growth";trunk.Shape=Enum.PartType.Cylinder;trunk.Size=V.new(1.35,24,1.35)
	trunk.CFrame=frame*C.new(0,12,0)*C.Angles(0,0,math.pi/2)
	trunk.Color=Color3.fromHex("68452F");trunk.Material=Enum.Material.Wood
	trunk.Anchored=true;trunk.CanCollide=false;trunk.CanTouch=false;trunk.CanQuery=false;trunk.Parent=model

	-- Five overlapping, spreading boughs make a full conical crown nearly 26 studs tall.
	local tiers={{3,10.4,11},{8,8.3,9},{13,6.2,7},{18,4.3,5},{22,2.5,3.2}}
	for index,tier in tiers do
		local y,radius,depth=table.unpack(tier)
		local count=index==1 and 10 or 8
		for leaf=0,count-1 do
			local angle=(leaf/count)*math.pi*2+(index%2)*.2
			local center=V.new(math.cos(angle)*radius*.25,y,math.sin(angle)*radius*.25)
			local tip=center+V.new(math.cos(angle)*radius*.51,depth*.42,math.sin(angle)*radius*.51)
			local branch=wedge(model,"Growth",frame*center,frame*tip,radius*.67,index%2==0 and "28764D" or "348459")
			branch.Size=V.new(radius*1.55,depth,radius*1.2)
			branch.CFrame=frame*C.new(center)*C.Angles(0,-angle,0)*C.Angles(-.18,0,0)
			-- A bright snowy rim follows the bough tips and catches light.
			local cap=wedge(model,"Growth",frame*(center+V.new(0,depth*.29,0)),frame*(tip+V.new(0,depth*.29,0)),radius*.32,"F4F7F4",Enum.Material.Snow)
			cap.Size=V.new(radius*.65,depth*.34,radius*.5)
			cap.CFrame=frame*C.new(center+V.new(0,depth*.35,0))*C.Angles(0,-angle,0)*C.Angles(-.18,0,0)
		end
		-- Snow drifts sit along the broad front edge of each tier.
		for drift=0,2 do
			local angle=drift*math.pi*2/3+index*.34
			local center=V.new(math.cos(angle)*radius*.42,y+depth*.47,math.sin(angle)*radius*.42)
			local puff=part(model,"Growth",V.new(radius*.28,.34,radius*.24),frame*C.new(center),"FFFFFF",Enum.Material.Snow,Enum.PartType.Ball)
			puff.CastShadow=false
		end
	end

	-- A luminous winter star crowns the tree.
	for i=0,7 do
		local angle=i*math.pi/4
		local center=V.new(math.cos(angle)*.33,24.5,math.sin(angle)*.33)
		local star=Instance.new("WedgePart");star.Name="Growth";star.Size=V.new(.34,1.45,.42)
		star.CFrame=frame*C.new(center)*C.Angles(0,-angle,0)*C.Angles(0,0,math.rad(28))
		star.Color=Color3.fromHex(i%2==0 and "FFD978" or "FFF0B4");star.Material=Enum.Material.Neon
		star.Anchored=true;star.CanCollide=false;star.CanTouch=false;star.CanQuery=false;star.Parent=model
	end

	-- Gem clusters hang below snowy tips; they scale from tiny buds as the fruit ripens.
	local colors={"65E5FF","9B7BFF","F38BEA","A5F3C4","F5C96D"}
	local n=0
	for tierIndex,tier in tiers do
		local y,radius,depth=table.unpack(tier)
		local count=math.max(5,math.floor(radius*.95))
		for i=0,count-1 do
			n+=1
			local angle=i/count*math.pi*2+tierIndex*.23
			local pos=V.new(math.cos(angle)*radius*.66,y-depth*.16,math.sin(angle)*radius*.66)
			local center=frame*C.new(pos)
			local tint=colors[(n-1)%#colors+1]
			local crystal=Instance.new("WedgePart");crystal.Name="Fruit";crystal.Size=V.new(.48,.72,.47)
			crystal.CFrame=center*C.Angles(0,-angle,0)*C.Angles(math.rad(180),0,0)
			crystal.Color=Color3.fromHex(tint);crystal.Material=Enum.Material.Neon
			crystal.Anchored=true;crystal.CanCollide=false;crystal.CanTouch=false;crystal.CanQuery=false
			crystal:SetAttribute("FruitGroup",n);crystal:SetAttribute("FruitPivot",center.Position);crystal.Parent=model
			local glint=part(model,"Fruit",V.new(.16,.2,.18),center*C.new(.09,.1,-.19),"FFFFFF",Enum.Material.Neon,Enum.PartType.Ball)
			glint:SetAttribute("FruitDetail",true);glint:SetAttribute("FruitGroup",n);glint:SetAttribute("FruitPivot",center.Position)
		end
	end
	return trunk
end

return Tree
