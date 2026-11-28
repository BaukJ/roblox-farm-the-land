local Grain={}

-- Each head is drawn in its own local plane so the field and the shop share a silhouette.
local heads={
	Wheat={3,1.35,"7F9F54",function(g,stem)
		stem(0,0,0,1.38)
		for row=1,6 do g(0,.12+row*.19,.31,.25,row%2) end
	end},
	Barley={3,1.55,"92A64E",function(g,stem)
		stem(0,0,-.22,1.48)
		for row=1,5 do
			local y=.12+row*.21
			local x=-row*.035
			g(x,y,.26,.27,row%2,-.18)
			stem(x,y,x+.55,y+.46,.035,true)
		end
	end},
	Oats={3,1.4,"759F5C",function(g,stem,leaf)
		stem(0,0,.04,1.48)
		for row=1,3 do
			local y=.34+row*.32
			local x=(row%2==0 and -1 or 1)*(.73-row*.08)
			stem(0,y,x,y+.13)
			g(x,y-.08,.22,.42,row%2,.22)
		end
		leaf(-.3,.12,.88,.18,.5)
	end},
	Rye={3,1.85,"516E4B",function(g,stem)
		stem(0,0,.08,1.62)
		for row=0,5 do
			g(-.14,.28+row*.22,.22,.33,0,-.38)
			g(.17,.36+row*.22,.22,.33,1,.38)
		end
	end},
	Rice={3,1.45,"498F50",function(g,stem,leaf)
		stem(-.26,0,-.19,.94)
		stem(-.19,.94,.24,1.24)
		stem(.24,1.24,.76,.98)
		for row=0,4 do
			local x=-.03+row*.18
			local y=1.03-math.abs(row-1)*.08
			g(x,y-.12,.18,.35,row%2,-.55)
		end
		leaf(-.51,.40,1.02,.17,-.93)
	end},
	Millet={3,1.2,"789346",function(g,stem,leaf)
		stem(0,0,0,1.3)
		g(0,.92,.6,1.05,0)
		for row=0,3 do
			local y=.59+row*.22
			g(-.21,y,.19,.20,row%2)
			g(.21,y+.06,.19,.20,1)
		end
		leaf(.45,.25,.88,.19,-.6)
	end},
	Corn={2,2.0,"4F773D",function(g,stem,leaf)
		stem(0,0,0,1.4,.12)
		g(-.03,.91,.72,1.35,0,-.2)
		for row=0,4 do
			g(-.27,.52+row*.21,.22,.18,1,-.2)
			g(.05,.59+row*.21,.22,.18,1,-.2)
		end
		leaf(-.36,.51,1.15,.29,-.87)
		leaf(.41,.58,1.29,.33,.62)
	end},
	Sorghum={3,1.65,"658147",function(g,stem)
		for branch=-1,1 do
			local x=branch*.47
			local top=1.52-math.abs(branch)*.34
			stem(0,0,x,top)
			g(x,top-.32,.37,.70,branch==0 and 0 or 1,-branch*.19)
			g(x,top+.06,.22,.28,0)
		end
	end},
	Teff={3,1.25,"A9A362",function(g,stem)
		for branch=-2,2 do
			local x=branch*.42
			local y=1.23-math.abs(branch)*.19
			stem(0,0,x,y,.038)
			g(x,y+.16,.14,.32,branch%2,-branch*.30)
		end
	end},
	Quinoa={3,1.5,"729265",function(g,stem,leaf)
		stem(0,0,0,1.5)
		for row=0,3 do
			local width=.89-row*.17
			g(-.12,.38+row*.28,width,.34,row%2,.2)
			g(.16,.5+row*.28,width*.67,.32,1-row%2,-.1)
		end
		leaf(-.5,.22,.83,.37,-.9)
		leaf(.53,.2,.73,.33,.8)
	end},
	Amaranth={2,1.65,"714D55",function(g,stem,leaf)
		stem(-.13,0,-.18,1.25)
		stem(-.18,1.25,.54,1.35)
		for row=1,3 do
			local x=row*.24-.04
			local length=.45+row*.17
			g(x,1.35-length*.47,.24,length,row%2,-.20)
		end
		leaf(-.52,.58,1.06,.36,-.83)
	end},
	GoldenCorn={2,2.1,"87793F",function(g,stem,leaf)
		stem(0,0,0,1.1,.13)
		for side=-1,1,2 do
			g(side*.43,.91,.53,1.16,0,-side*.42)
			for row=0,3 do g(side*(.30+row*.08),.61+row*.20,.22,.19,1,-side*.4) end
			leaf(side*.68,.46,1,.26,side*.61)
		end
		stem(0,.86,-.24,1.62,.055,true)
		stem(0,.86,.24,1.62,.055,true)
	end},
	SunRice={3,1.5,"AA8E38",function(g,stem,leaf)
		for branch=-2,2 do
			local x=branch*.37
			local y=1.27-math.abs(branch)*.15
			stem(0,0,x,y,.05)
			g(x,y+.17,.22,.49,branch%2,-branch*.42)
			g(x*.85,y-.13,.15,.29,1,-branch*.42)
		end
		leaf(-.36,.27,.85,.14,-.93)
	end},
	MoonMillet={2,1.45,"547F77",function(g,stem,leaf)
		stem(0,0,.31,.54,.07)
		for index=0,7 do
			local angle=math.rad(-88+index*29)
			local x=math.cos(angle)*.59
			local y=.99+math.sin(angle)*.64
			local size=.36-math.abs(index-3.5)*.047
			g(x,y,size,size,index%2)
		end
		leaf(-.45,.27,.95,.16,-.78)
	end},
	CrimsonSpelt={3,1.95,"70804B",function(g,stem,leaf)
		stem(0,0,.08,1.85,.075)
		for row=0,5 do
			local y=.56+row*.21
			local x=.3-row*.033
			for _,side in {-1,1} do
				g(x*side,y,.23,.38,row%2,-side*.56)
				stem(x*side,y,x*side*1.5,y+.47,.033,true)
			end
		end
		g(.06,1.77,.18,.31,2)
		leaf(-.43,.28,1.0,.17,-.78)
	end},
	OpalSorghum={2,1.6,"5D8B8B",function(g,stem,leaf)
		stem(0,0,0,1.67,.11)
		for _,side in {-1,1} do
			for row=0,3 do
				local y=.88+row*.21
				local x=side*(.58-row*.112)
				stem(0,y-.27,x,y,.052)
				g(x,y,.28,.25,row%2,side*.24)
				g(x*.86,y+.13,.17,.19,2)
			end
			leaf(side*.45,.33,.99,.23,side*.66)
		end
		g(0,1.75,.23,.31,2)
	end},
	DragonAmaranth={2,2.18,"795369",function(g,stem,leaf)
		stem(0,0,-.23,1.57,.11)
		stem(-.23,1.57,.45,1.73,.084)
		stem(.45,1.73,.83,1.39,.066)
		for row=0,6 do
			local x=.07+row*.128
			local y=x<.45 and 1.57+(x+.23)*.16/.68 or 1.73-(x-.45)*.34/.38
			local length=.54-row*.046
			stem(x,y,x+.065,y-.27,.049,true)
			g(x+.075,y-length*.43,.27,length,row%2,.29)
			g(x,y-.18,.16,.19,2)
		end
		leaf(-.53,.48,1.1,.36,-.89)
		leaf(.41,.42,1.0,.3,.88)
	end},
}

function Grain.Add(parent,crop,origin,scale)
	local style=heads[crop.Id]
	local green=Color3.fromHex(style[3])
	local primary=Color3.fromHex(crop.Color)
	local highlight=primary:Lerp(Color3.fromHex("FFF8E4"),.57)
	local accent=primary:Lerp(crop.Id=="MoonMillet" and Color3.fromHex("6962B5") or Color3.fromHex("754C33"),.33)

	local function piece(name,x,y,z,width,height,depth,tint,angle,rounded)
		local part=Instance.new("Part")
		part.Name=name
		part.Anchored=true
		part.CanCollide=false
		part.CanQuery=false
		part.CanTouch=false
		part.CastShadow=false
		part.Shape=rounded and Enum.PartType.Ball or Enum.PartType.Block
		part.Color=tint
		part.Size=Vector3.new(width,height,depth)*scale
		part.CFrame=origin*CFrame.new(x*scale,y*scale,z*scale)*CFrame.Angles(0,0,angle or 0)
		part.Parent=parent
	end
	local function seed(x,y,width,height,tone,angle)
		piece("Fruit",x,y,.055,width,height,math.min(width,.29),tone==2 and highlight or tone==1 and accent or primary,angle,true)
	end
	local function stem(x,y,endX,endY,width,awn)
		local dx,dy=endX-x,endY-y
		width=width or .06
		piece("Growth",(x+endX)/2,(y+endY)/2,0,width,math.sqrt(dx*dx+dy*dy),width,
			awn and accent or green,math.atan2(-dx,dy))
	end
	local function leaf(x,y,length,width,angle)
		piece("Growth",x,y,-.02,width,length,.12,green,angle,true)
	end
	style[4](seed,stem,leaf)
end

function Grain.Field(parent,crop,position)
	local count,height,green=table.unpack(heads[crop.Id],1,3)
	for index=1,count do
		local angle=index*2.4
		local radius=count==2 and .65 or .78
		local base=position+Vector3.new(math.cos(angle)*radius,0,math.sin(angle)*radius)
		local tall=height*(.82+index*.07)
		local stalk=Instance.new("Part")
		stalk.Name="Growth"
		stalk.Size=Vector3.new(.08,tall,.08)
		stalk.CFrame=CFrame.new(base+Vector3.yAxis*tall/2)
		stalk.Anchored=true
		stalk.CanCollide=false
		stalk.CanTouch=false
		stalk.CanQuery=false
		stalk.CastShadow=false
		stalk.Color=Color3.fromHex(green)
		stalk.Parent=parent
		Grain.Add(parent,crop,CFrame.new(base+Vector3.yAxis*tall)*CFrame.Angles(0,angle,0),.72)
	end
end

return Grain
