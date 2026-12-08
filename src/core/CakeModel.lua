-- A compact strawberry-and-cream cake shared by the Bag tool and shop preview.
local Cake={}
function Cake.Add(parent,origin,scale,anchored)
	origin=origin or CFrame.new();scale=scale or 1
	local sponge=Color3.fromRGB(205,139,69)
	local browned=Color3.fromRGB(155,89,43)
	local cream=Color3.fromRGB(255,239,207)
	local strawberry=Color3.fromRGB(203,48,59)
	local leaf=Color3.fromRGB(61,132,70)
	local handle
	local function part(name,size,offset,color,shape,material)
		local p=Instance.new("Part");p.Name=name;p.Size=size*scale;p.CFrame=origin*offset;p.Color=color;p.Material=material or Enum.Material.SmoothPlastic
		p.Anchored=anchored==true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Massless=true
		if shape then p.Shape=shape end
		p.Parent=parent
		if not handle then handle=p;p.Name="Handle" elseif not anchored then
			local weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=p;weld.Parent=p
		end
		return p
	end
	local function layer(name,radius,height,y,color)
		return part(name,Vector3.new(height,radius*2,radius*2),CFrame.new(0,y,0)*CFrame.Angles(0,0,math.pi/2),color,Enum.PartType.Cylinder)
	end
	-- Two golden sponge layers, vanilla filling and a neat white frosted top.
	layer("Golden sponge",1.05,.34,.38,sponge)
	layer("Toasted edge",1.08,.06,.23,browned)
	layer("Vanilla cream filling",1.08,.14,.62,cream)
	layer("Top sponge",1.02,.28,.81,sponge)
	layer("Whipped frosting",1.07,.18,1.00,cream)
	-- Soft scallops around the frosting rim and six red berries make the silhouette read at small sizes.
	for i=1,12 do
		local angle=(i-1)*math.pi/6
		local r=.94
		part("Cream piping",Vector3.new(.23,.19,.23),CFrame.new(math.cos(angle)*r,1.07,math.sin(angle)*r),cream,Enum.PartType.Ball)
	end
	for i=1,6 do
		local angle=(i-1)*math.pi/3+.18
		local x,z=math.cos(angle)*.56,math.sin(angle)*.56
		local berry=part("Strawberry",Vector3.new(.26,.34,.26),CFrame.new(x,1.28,z)*CFrame.Angles(.12,angle,-.15),strawberry,Enum.PartType.Ball)
		berry.Material=Enum.Material.SmoothPlastic
		for j=-1,1 do
			part("Strawberry leaf",Vector3.new(.12,.035,.07),CFrame.new(x+j*.055,1.44,z)*CFrame.Angles(0,angle+j*.4,0),leaf)
		end
	end
	return handle
end
return Cake
