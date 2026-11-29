-- Effects left on watered soil. Every can has its own look, chosen by its GroundEffect.
-- The server builds the pieces inside the tile's WetGroundEffect folder; each client
-- renders the particles, lights and beams itself, so a tile only costs a few parts.
local Ground={}
local effects={}

local Block,Ball,Cylinder=Enum.PartType.Block,Enum.PartType.Ball,Enum.PartType.Cylinder
local sparkles="rbxasset://textures/particles/sparkles_main.dds"
local smoke="rbxasset://textures/particles/smoke_main.dds"
local rainbowHex={"FF4B4B","FF9A3C","FFE14D","5FE06F","3FC4FF","6B6DFF","C46BFF"}

local function key(time,value) return NumberSequenceKeypoint.new(time,value) end
local function hex(value) return Color3.fromHex(value) end
local function tint(source,field,fallback) return hex(source[field] or fallback) end
local function pair(first,second) return ColorSequence.new(first,second or first) end
local function rainbow()
	local keys={}
	for index,value in rainbowHex do keys[index]=ColorSequenceKeypoint.new((index-1)/(#rainbowHex-1),hex(value)) end
	return ColorSequence.new(keys)
end

local function context(tile,folder)
	local surface=tile.PlotSurface
	return {
		Tile=tile,Folder=folder,
		Top=tile.CFrame+Vector3.yAxis*(surface.Position.Y+surface.Size.Y/2-tile.Position.Y),
		Half=tile.Size.X/2-.7,
		Random=Random.new((tile:GetAttribute("PlotId") or 0)*397+61),
	}
end

local function inert(part)
	part.Anchored=true
	part.CanCollide=false
	part.CanTouch=false
	part.CanQuery=false
	part.CastShadow=false
end

-- A solid decoration placed relative to the soil surface.
local function solid(ctx,name,shape,size,frame,color,material,transparency)
	local part=Instance.new("Part")
	part.Name=name
	part.Shape=shape
	part.Size=size
	part.CFrame=ctx.Top*frame
	part.Color=color
	part.Material=material
	part.Transparency=transparency or 0
	inert(part)
	part.Parent=ctx.Folder
	return part
end

local function disc(ctx,name,diameter,thickness,x,y,z,color,material,transparency)
	return solid(ctx,name,Cylinder,Vector3.new(thickness,diameter,diameter),
		CFrame.new(x,y,z)*CFrame.Angles(0,0,math.pi/2),color,material,transparency)
end

-- A random spot on the tile that keeps clear of the crop in the middle.
local function spot(ctx,clear)
	local x,z=0,0
	for _=1,10 do
		x,z=ctx.Random:NextNumber(-ctx.Half,ctx.Half),ctx.Random:NextNumber(-ctx.Half,ctx.Half)
		if math.max(math.abs(x),math.abs(z))>=clear then break end
	end
	return x,z
end

-- An invisible part that carries emitters, lights and beam attachments.
local function airspace(ctx,name,height,size)
	local part=Instance.new("Part")
	part.Name=name
	part.Size=size or Vector3.new(ctx.Tile.Size.X-1.4,.1,ctx.Tile.Size.Z-1.4)
	part.CFrame=ctx.Top*CFrame.new(0,height,0)
	part.Transparency=1
	inert(part)
	part.Parent=ctx.Folder
	return part
end

local function emitter(parent,settings)
	local particles=Instance.new("ParticleEmitter")
	particles.Texture=sparkles
	particles.EmissionDirection=Enum.NormalId.Top
	particles.LightInfluence=0
	for property,value in settings do particles[property]=value end
	particles.Parent=parent
	return particles
end

-- Small glowing specks that drift up from the soil.
local function motes(parent,colors,rate,speed,size,life,extra)
	local settings={
		Color=colors,Rate=rate,Speed=speed,Lifetime=life,
		Size=NumberSequence.new({key(0,size*.3),key(.35,size),key(1,0)}),
		Transparency=NumberSequence.new({key(0,1),key(.15,.1),key(.7,.35),key(1,1)}),
		SpreadAngle=Vector2.new(30,30),LightEmission=1,
		Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(-80,80),
	}
	if extra then for property,value in extra do settings[property]=value end end
	return emitter(parent,settings)
end

-- A short, dense flurry when the soil is first watered.
local function burst(parent,colors,rate,seconds,speed,size,extra)
	local particles=motes(parent,colors,rate,speed,size,NumberRange.new(.8,1.5),extra)
	task.delay(seconds,function() if particles.Parent then particles.Enabled=false end end)
	return particles
end

-- Soft drifting cloud.
local function haze(parent,colors,rate,size,life,opacity,extra)
	local settings={
		Texture=smoke,Color=colors,Rate=rate,Lifetime=life,Speed=NumberRange.new(.25,.6),
		Size=NumberSequence.new({key(0,size*.55),key(1,size)}),
		Transparency=NumberSequence.new({key(0,1),key(.3,opacity),key(1,1)}),
		SpreadAngle=Vector2.new(25,25),Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(-12,12),
		LightEmission=.25,
	}
	if extra then for property,value in extra do settings[property]=value end end
	return emitter(parent,settings)
end

local function light(parent,color,brightness,range)
	local source=Instance.new("PointLight")
	source.Color=color
	source.Brightness=brightness
	source.Range=range
	source.Shadows=false
	source.Parent=parent
end

local function attachment(parent,position)
	local point=Instance.new("Attachment")
	point.Axis=Vector3.yAxis
	point.Position=position
	point.Parent=parent
	return point
end

-- The first can only darkens the soil in uneven patches.
function effects.Damp(ctx)
	for _=1,7 do
		local x,z=spot(ctx,0)
		disc(ctx,"Wet patch",ctx.Random:NextNumber(1.1,2.3),.012,x,.014,z,hex("2B2018"),Enum.Material.Ground,.5)
	end
end

-- Large can: pools, clinging water beads and the odd glint.
function effects.Droplets(ctx)
	local random=ctx.Random
	local function pool(name,size,frame,color,transparency,material)
		solid(ctx,name,Cylinder,size,frame*CFrame.Angles(0,0,math.pi/2),color,material,transparency)
	end
	for _,side in {-1,1} do
		local height=random:NextNumber(.65,1.15)
		local length=random:NextNumber(1.20,2.15)
		local frame=CFrame.new(side*random:NextNumber(1.2,2.7),.016,random:NextNumber(-2.65,2.65))
			*CFrame.Angles(0,random:NextNumber(0,math.pi),0)
		pool("Water pool",Vector3.new(.022,height,length),frame,hex("68B5DB"),.30,Enum.Material.Glass)
		pool("Water reflection",Vector3.new(.012,height*.17,length*.50),frame*CFrame.new(height*.16,.02,-length*.10),
			hex("B9E7F4"),.48,Enum.Material.SmoothPlastic)
	end
	for _=1,16 do
		local x,z=spot(ctx,0)
		local size=random:NextNumber(.14,.3)
		solid(ctx,"Water bead",Ball,Vector3.new(size,size*.62,size),CFrame.new(x,size*.2,z),
			hex("A8DDF7"),Enum.Material.Glass,.12)
	end
	local air=airspace(ctx,"Glints",.3)
	motes(air,pair(hex("FFFFFF"),hex("9AD6F5")),3,NumberRange.new(.2,.6),.16,NumberRange.new(.8,1.4),{LightEmission=.7})
end

-- Christmas can: snow settles on the soil and more drifts down.
function effects.Snow(ctx)
	local random=ctx.Random
	for index=1,22 do
		local x,z=spot(ctx,0)
		local size=random:NextNumber(.18,.42)
		solid(ctx,"Snow",Ball,Vector3.new(size*1.6,size*.55,size*1.4),
			CFrame.new(x,size*.12,z)*CFrame.Angles(0,random:NextNumber(0,math.pi),0),
			index%4==0 and hex("E3EEF8") or hex("FBFDFF"),Enum.Material.Snow)
	end
	local sky=airspace(ctx,"Snowfall",5.5)
	motes(sky,pair(hex("FFFFFF"),hex("DCEAF7")),7,NumberRange.new(1.6,2.4),.24,NumberRange.new(3.2,4),{
		EmissionDirection=Enum.NormalId.Bottom,LightEmission=.25,Acceleration=Vector3.new(.25,0,.1),
		Transparency=NumberSequence.new({key(0,1),key(.15,.05),key(.85,.1),key(1,1)}),
	})
	burst(sky,pair(hex("FFFFFF")),30,.9,NumberRange.new(1,2.4),.26,{EmissionDirection=Enum.NormalId.Bottom})
end

-- Copper Bloom: blossoms open on the soil and petals float up.
function effects.Bloom(ctx,source)
	local random=ctx.Random
	local petals={tint(source,"Aura","FFAF65"),tint(source,"Trim","F5CC72"),hex("FF8F6B")}
	for index=1,3 do
		local x,z=spot(ctx,1.7)
		local height=random:NextNumber(.55,.95)
		local base=CFrame.new(x,0,z)*CFrame.Angles(0,random:NextNumber(0,math.pi*2),0)
		solid(ctx,"Stem",Block,Vector3.new(.07,height,.07),base*CFrame.new(0,height/2,0),hex("5E8F3C"),Enum.Material.Grass)
		local head=base*CFrame.new(0,height,0)
		for petal=0,4 do
			solid(ctx,"Petal",Ball,Vector3.new(.34,.07,.2),
				head*CFrame.Angles(0,petal*math.pi*2/5,0)*CFrame.new(.17,0,0)*CFrame.Angles(0,0,.22),
				petals[(petal+index)%#petals+1],Enum.Material.SmoothPlastic)
		end
		solid(ctx,"Blossom heart",Ball,Vector3.one*.17,head*CFrame.new(0,.03,0),petals[2],Enum.Material.Neon)
	end
	local air=airspace(ctx,"Petals",.4)
	local colors=pair(petals[1],petals[2])
	motes(air,colors,6,NumberRange.new(.4,1.1),.36,NumberRange.new(2,3.2),{Acceleration=Vector3.new(.2,.5,.1),LightEmission=.5})
	burst(air,colors,70,1,NumberRange.new(1.5,3.5),.4)
end

-- Frostglass: ice shards, frost patches and a cold mist.
function effects.Crystal(ctx,source)
	local random=ctx.Random
	local ice=tint(source,"Trim","C5F5F4")
	for _=1,5 do
		local x,z=spot(ctx,1.7)
		for _=1,3 do
			local height=random:NextNumber(.5,1.1)
			local width=random:NextNumber(.16,.26)
			solid(ctx,"Ice shard",Block,Vector3.new(width,height,width),
				CFrame.new(x+random:NextNumber(-.25,.25),height*.45,z+random:NextNumber(-.25,.25))
					*CFrame.Angles(random:NextNumber(-.3,.3),random:NextNumber(0,math.pi),random:NextNumber(-.3,.3)),
				ice,Enum.Material.Glass,.3)
		end
	end
	for _=1,5 do
		local x,z=spot(ctx,0)
		disc(ctx,"Frost",random:NextNumber(1.1,2.2),.02,x,.02,z,hex("E8FBFF"),Enum.Material.Ice,.4)
	end
	local air=airspace(ctx,"Cold air",.3)
	local glow=tint(source,"Aura","8DE9FF")
	haze(air,pair(hex("F2FDFF"),glow),3,3,NumberRange.new(2.5,3.5),.78)
	motes(air,pair(hex("FFFFFF"),glow),6,NumberRange.new(.4,1.2),.24,NumberRange.new(1.2,2))
	burst(air,pair(hex("FFFFFF"),glow),60,1,NumberRange.new(1.5,3.5),.3)
	light(air,glow,.6,8)
end

-- Jade Lotus: small ponds with lily pads and lotus flowers.
function effects.Lotus(ctx,source)
	local random=ctx.Random
	local mint=tint(source,"Aura","6CF5AA")
	local cream=tint(source,"Trim","C2E183")
	for index,side in {-1,1} do
		local x=side*random:NextNumber(1.9,2.6)
		local z=random:NextNumber(-2.3,2.3)
		local length=random:NextNumber(1.7,2.3)
		disc(ctx,"Pond",length,.022,x,.016,z,hex("3FB596"),Enum.Material.Glass,.3).Size=Vector3.new(.022,length*.75,length)
		disc(ctx,"Pond shine",length*.45,.012,x-.1,.04,z-.1,hex("D2FFF0"),Enum.Material.SmoothPlastic,.55)
		disc(ctx,"Lily pad",.8,.05,x+.25,.06,z+.1,hex("2F8F4F"),Enum.Material.Grass)
		local head=CFrame.new(x-.2,.12,z-.15)
		for petal=0,5 do
			solid(ctx,"Lotus petal",Ball,Vector3.new(.3,.07,.17),
				head*CFrame.Angles(0,petal*math.pi/3+index,0)*CFrame.new(.14,0,0)*CFrame.Angles(0,0,.3),
				petal%2==0 and cream or hex("F4F7D6"),Enum.Material.SmoothPlastic)
		end
		solid(ctx,"Lotus heart",Ball,Vector3.one*.14,head*CFrame.new(0,.05,0),mint,Enum.Material.Neon)
	end
	local air=airspace(ctx,"Fireflies",.5)
	motes(air,pair(mint,cream),4,NumberRange.new(.2,.6),.24,NumberRange.new(3,4),{Acceleration=Vector3.new(0,.15,0),SpreadAngle=Vector2.new(60,60)})
	burst(air,pair(mint,cream),50,1,NumberRange.new(1,2.6),.3)
	light(air,mint,.4,7)
end

-- Emberforge: glowing cracks in scorched soil, embers and steam.
function effects.Forge(ctx,source)
	local random=ctx.Random
	local ember=tint(source,"Aura","FF7949")
	local hot=tint(source,"Trim","EF8150")
	for _=1,4 do
		local x,z=spot(ctx,0)
		disc(ctx,"Scorch",random:NextNumber(1.4,2.4),.02,x,.02,z,hex("2B2220"),Enum.Material.Slate,.25)
	end
	for crack=1,5 do
		local x,z=spot(ctx,1.4)
		local angle=random:NextNumber(0,math.pi*2)
		local from=Vector3.new(x,.05,z)
		for _=1,2 do
			angle+=random:NextNumber(-.9,.9)
			local to=from+Vector3.new(math.cos(angle),0,math.sin(angle))*random:NextNumber(.8,1.4)
			local length=(to-from).Magnitude
			solid(ctx,"Lava crack",Block,Vector3.new(.09,.03,length),CFrame.lookAt((from+to)/2,to),
				crack%2==0 and hot or ember,Enum.Material.Neon,.1)
			from=to
		end
	end
	local air=airspace(ctx,"Embers",.3)
	local sparks=ColorSequence.new({
		ColorSequenceKeypoint.new(0,hex("FFE0A0")),ColorSequenceKeypoint.new(.4,ember),ColorSequenceKeypoint.new(1,hex("A02A18")),
	})
	motes(air,sparks,8,NumberRange.new(2,4),.2,NumberRange.new(1.2,2),{Acceleration=Vector3.new(0,2,0),SpreadAngle=Vector2.new(20,20)})
	burst(air,sparks,60,.9,NumberRange.new(3,6),.24,{Acceleration=Vector3.new(0,2,0)})
	haze(air,pair(hex("FFFFFF"),hex("D8D8D8")),4,3.2,NumberRange.new(1.6,2.4),.8,{Speed=NumberRange.new(1,1.8),LightEmission=0})
	light(air,ember,1,9)
end

-- Lavender Mist: low drifting cloud and sprigs of lavender.
function effects.Mist(ctx,source)
	local random=ctx.Random
	local pale=tint(source,"Trim","E9B6F2")
	local violet=tint(source,"Aura","CF97FF")
	for _=1,5 do
		local x,z=spot(ctx,1.5)
		local height=random:NextNumber(.6,.9)
		local base=CFrame.new(x,0,z)
		solid(ctx,"Sprig",Block,Vector3.new(.05,height,.05),base*CFrame.new(0,height/2,0),hex("5E8F3C"),Enum.Material.Grass)
		for bud=1,3 do
			solid(ctx,"Lavender bud",Ball,Vector3.new(.14,.17,.14),base*CFrame.new(0,height-.04+bud*.1,0),
				bud%2==0 and pale or violet,Enum.Material.SmoothPlastic)
		end
	end
	local air=airspace(ctx,"Mist",.3)
	haze(air,pair(pale,violet),3,5.5,NumberRange.new(4,5),.72)
	motes(air,pair(pale,violet),5,NumberRange.new(.2,.7),.22,NumberRange.new(2,3.2),{SpreadAngle=Vector2.new(50,50)})
	burst(air,pair(pale,violet),50,1,NumberRange.new(1,2.5),.28)
	light(air,violet,.4,8)
end

-- Sunspire: rays on the soil, rising golden light and a warm glow.
function effects.Sun(ctx,source)
	local random=ctx.Random
	local gold=tint(source,"Aura","FFDD6E")
	local pale=tint(source,"Trim","FFED8D")
	for ray=0,11 do
		local angle=ray*math.pi/6+random:NextNumber(-.05,.05)
		local length=random:NextNumber(.9,1.6)
		local radius=1.7+length/2+random:NextNumber(0,.5)
		solid(ctx,"Sun ray",Block,Vector3.new(.1,.03,length),
			CFrame.new(math.cos(angle)*radius,.05,math.sin(angle)*radius)*CFrame.Angles(0,-angle+math.pi/2,0),
			ray%2==0 and gold or pale,Enum.Material.Neon,.3)
	end
	local air=airspace(ctx,"Sunlight",.3)
	local colors=pair(pale,gold)
	motes(air,colors,7,NumberRange.new(1.5,3),.3,NumberRange.new(1.5,2.5),{SpreadAngle=Vector2.new(15,15)})
	emitter(air,{
		Color=pair(pale,gold),Rate=1,Lifetime=NumberRange.new(2.4,3),Speed=NumberRange.new(0,0),
		Size=NumberSequence.new({key(0,4),key(.5,6.5),key(1,4)}),
		Transparency=NumberSequence.new({key(0,1),key(.4,.86),key(1,1)}),LightEmission=1,
	})
	burst(air,colors,60,1,NumberRange.new(2.5,5),.38)
	light(air,gold,1.2,11)
end

-- Stormcoil: crackling arcs over the soil, scorch lines and sparks.
function effects.Coil(ctx,source)
	local random=ctx.Random
	local blue=tint(source,"Aura","6E98FF")
	local bright=tint(source,"Trim","8BEDFE")
	for _=1,3 do
		local x,z=spot(ctx,1.2)
		local from=Vector3.new(x,.05,z)
		local angle=random:NextNumber(0,math.pi*2)
		for _=1,5 do
			angle+=random:NextNumber(-1.2,1.2)
			local to=from+Vector3.new(math.cos(angle),0,math.sin(angle))*random:NextNumber(.5,.9)
			solid(ctx,"Lightning scar",Block,Vector3.new(.07,.03,(to-from).Magnitude),CFrame.lookAt((from+to)/2,to),
				bright,Enum.Material.Neon,.15)
			from=to
		end
	end
	local air=airspace(ctx,"Storm",.3)
	local reach=ctx.Half
	for _=1,3 do
		local first=attachment(air,Vector3.new(random:NextNumber(-reach,reach),.5,random:NextNumber(-reach,reach)))
		local second=attachment(air,Vector3.new(random:NextNumber(-reach,reach),.5,random:NextNumber(-reach,reach)))
		local arc=Instance.new("Beam")
		arc.Attachment0,arc.Attachment1=first,second
		arc.Texture=sparkles
		arc.TextureMode=Enum.TextureMode.Wrap
		arc.TextureLength=1
		arc.TextureSpeed=4
		arc.Color=ColorSequence.new({
			ColorSequenceKeypoint.new(0,bright),ColorSequenceKeypoint.new(.5,hex("FFFFFF")),ColorSequenceKeypoint.new(1,blue),
		})
		arc.LightEmission=1
		arc.LightInfluence=0
		arc.Width0,arc.Width1=.14,.14
		arc.Segments=8
		arc.CurveSize0,arc.CurveSize1=random:NextNumber(-.7,.7),random:NextNumber(-.7,.7)
		arc.Transparency=NumberSequence.new(.1)
		arc.FaceCamera=true
		arc.Parent=air
	end
	local sparks=pair(hex("FFFFFF"),blue)
	motes(air,sparks,10,NumberRange.new(3,7),.2,NumberRange.new(.25,.5),{SpreadAngle=Vector2.new(180,180)})
	burst(air,sparks,80,.9,NumberRange.new(4,8),.24,{SpreadAngle=Vector2.new(180,180)})
	light(air,blue,1,9)
end

-- Aurora: a rainbow arches over the soil in a shimmer of colour.
function effects.Aurora(ctx)
	local air=airspace(ctx,"Rainbow",.12)
	for index,value in rainbowHex do
		local radius=2.9-(index-1)*.14
		local curve=radius*1.15/.75
		local arc=Instance.new("Beam")
		arc.Attachment0=attachment(air,Vector3.new(-radius,0,0))
		arc.Attachment1=attachment(air,Vector3.new(radius,0,0))
		arc.Color=pair(hex(value))
		arc.LightEmission=.8
		arc.LightInfluence=0
		arc.Width0,arc.Width1=.14,.14
		arc.Segments=14
		arc.CurveSize0,arc.CurveSize1=curve,-curve
		arc.Transparency=NumberSequence.new({key(0,1),key(.12,.25),key(.88,.25),key(1,1)})
		arc.FaceCamera=true
		arc.Parent=air
	end
	local colors=rainbow()
	motes(air,colors,10,NumberRange.new(1,2.5),.32,NumberRange.new(2,3),{SpreadAngle=Vector2.new(25,25)})
	haze(air,colors,2,6,NumberRange.new(3.5,4.5),.82,{LightEmission=.6})
	burst(air,colors,70,1.1,NumberRange.new(2,5),.38)
	light(air,hex("E8D8FF"),.8,10)
end

-- Builds the can's ground effect. Returns false when the can has none.
function Ground.Render(tile,folder,source)
	local render=effects[source.GroundEffect]
	if not render then return false end
	render(context(tile,folder),source)
	return true
end

return Ground
