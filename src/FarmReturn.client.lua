-- A one-time, local welcome-back view of the server's arrival snapshot.
local Players=game:GetService("Players")
local Http=game:GetService("HttpService")
local player=Players.LocalPlayer
local playerGui=player:WaitForChild("PlayerGui")
local ink=Color3.fromHex("263F35")
local muted=Color3.fromHex("52685A")
local cream=Color3.fromHex("FFF5DC")
local gold=Color3.fromHex("E4B35D")
local cardRadius=22

local function box(parent,name,x,y,w,h,color,radius,rotation)
	local f=Instance.new("Frame")
	f.Name=name;f.BorderSizePixel=0;f.BackgroundColor3=color
	f.Position=UDim2.fromOffset(x,y);f.Size=UDim2.fromOffset(w,h);f.Rotation=rotation or 0;f.Parent=parent
	if radius then Instance.new("UICorner",f).CornerRadius=UDim.new(0,radius) end
	return f
end
local function label(parent,text,x,y,w,h,size,color,bold,align)
	local l=Instance.new("TextLabel")
	l.BackgroundTransparency=1;l.Position=UDim2.fromOffset(x,y);l.Size=UDim2.fromOffset(w,h)
	l.Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham;l.TextSize=size;l.TextColor3=color
	l.TextXAlignment=align or Enum.TextXAlignment.Left;l.Text=text;l.Parent=parent
	return l
end
local function gradient(parent,top,bottom)
	local g=Instance.new("UIGradient",parent);g.Color=ColorSequence.new(top,bottom);g.Rotation=90
end
local function circle(parent,name,x,y,d,color)
	return box(parent,name,x,y,d,d,color,d/2)
end
local function cropArt(parent,kind,x,y)
	local leaf=Color3.fromHex("57864A")
	local dark=Color3.fromHex("365F39")
	local bark=Color3.fromHex("98633C")
	if kind=="Grains" then
		for i=0,2 do
			local xx=x+12+i*17;local yy=y+math.abs(1-i)*7
			box(parent,"Stem",xx,yy+15,3,34,leaf,2,(i-1)*8)
			for j=0,2 do
				box(parent,"Grain",xx-5,yy+j*6,7,11,gold,4,-35)
				box(parent,"Grain",xx+2,yy+j*6,7,11,Color3.fromHex("F3CA70"),4,35)
			end
		end
	elseif kind=="Bushes" then
		box(parent,"Stem",x+25,y+28,5,20,bark,2)
		for _,p in {{0,19,25},{15,9,31},{31,19,25}} do circle(parent,"Leaves",x+p[1],y+p[2],p[3],leaf) end
		for _,p in {{8,25},{22,17},{35,26},{19,34},{42,20}} do circle(parent,"Berry",x+p[1],y+p[2],8,Color3.fromHex("76549B")) end
	else
		box(parent,"Trunk",x+24,y+26,9,23,bark,3)
		for _,p in {{2,12,27},{17,2,29},{30,13,26}} do circle(parent,"Canopy",x+p[1],y+p[2],p[3],dark) end
		for _,p in {{9,19},{25,10},{37,21}} do circle(parent,"Fruit",x+p[1],y+p[2],8,Color3.fromHex("E49B49")) end
	end
end

local definitions={
	{Key="Grains",Name="Grains",Tint=Color3.fromHex("F7E4AC"),Edge=Color3.fromHex("CDA54F")},
	{Key="Bushes",Name="Bushes",Tint=Color3.fromHex("E8E1F1"),Edge=Color3.fromHex("A693BF")},
	{Key="Saplings",Name="Trees",Tint=Color3.fromHex("DDEBCB"),Edge=Color3.fromHex("8DAA70")},
}
local shown=false
local waiting=false
local function show(summary)
	local compact=workspace.CurrentCamera.ViewportSize.Y<520
	local cardHeight=compact and 390 or 438
	local gui=Instance.new("ScreenGui")
	gui.Name="FarmReturn";gui.ResetOnSpawn=false;gui.DisplayOrder=105;gui.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets;gui.Parent=playerGui
	local shade=Instance.new("TextButton")
	shade.Name="Backdrop";shade.Text="";shade.AutoButtonColor=false;shade.Modal=true
	shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.fromHex("15271E");shade.BackgroundTransparency=.32;shade.Parent=gui
	local card=box(shade,"Welcome back",0,0,720,cardHeight,cream,cardRadius)
	card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5);card.ClipsDescendants=true
	local border=Instance.new("UIStroke",card);border.Color=gold;border.Thickness=2
	local scale=Instance.new("UIScale",card)
	local function resize()
		local v=gui.AbsoluteSize
		if v.X>0 and v.Y>0 then
			local short=v.Y<520
			card.Position=UDim2.new(.5,0,.5,short and 18 or 0)
			scale.Scale=math.clamp(math.min((v.X-20)/720,(v.Y-(short and 60 or 16))/cardHeight),.01,1)
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize);resize()

	-- Illustrated landscape banner.
	local bannerHeight=compact and 104 or 132
	local banner=box(card,"Landscape",0,0,720,bannerHeight,Color3.fromHex("92C6C1"))
	banner.ClipsDescendants=true
	-- Rounded cards only clip descendants to a rectangle. Round the banner itself.
	local bannerCorners=Instance.new("UICorner")
	bannerCorners.TopLeftRadius=UDim.new(0,cardRadius)
	bannerCorners.TopRightRadius=UDim.new(0,cardRadius)
	bannerCorners.BottomLeftRadius=UDim.new(0,0)
	bannerCorners.BottomRightRadius=UDim.new(0,0)
	bannerCorners.Parent=banner
	gradient(banner,Color3.fromHex("A7D6D1"),Color3.fromHex("EAD7A1"))
	local ratio=bannerHeight/132
	local function paint(name,x,y,w,h,color,radius,rotation)
		return box(banner,name,x,y*ratio,w,h*ratio,color,radius,rotation)
	end
	local function dot(name,x,y,d,color) return circle(banner,name,x,y*ratio,d*ratio,color) end
	dot("Sun",616,12,40,Color3.fromHex("FFE49B"))
	paint("Distant hill",348,75,280,82,Color3.fromHex("8DAE72"),70,-8)
	paint("Hill",509,77,250,90,Color3.fromHex("668E55"),70,8)
	paint("Field",349,112,395,50,Color3.fromHex("A77D48"),28,-2)
	for i=0,10 do paint("Field row",365+i*35,113,3,36,Color3.fromHex("DBB46E"),2,(i-5)*4) end
	paint("Barn",378,78,39,30,Color3.fromHex("A4583D"),3)
	paint("Barn door",393,89,10,19,Color3.fromHex("E6C58D"),2)
	paint("Roof left",374,74,27,5,Color3.fromHex("68452F"),2,-24)
	paint("Roof right",396,74,27,5,Color3.fromHex("68452F"),2,24)
	paint("Tree trunk",429,87,5,22,Color3.fromHex("805B39"),2)
	dot("Tree crown",419,70,22,Color3.fromHex("537E49"))
	dot("Tree crown",429,75,16,Color3.fromHex("70994F"))
	for _,bird in {{474,29},{493,39}} do
		paint("Bird wing",bird[1],bird[2],8,2,Color3.fromHex("60877A"),1,24)
		paint("Bird wing",bird[1]+7,bird[2],8,2,Color3.fromHex("60877A"),1,-24)
	end
	for i=0,4 do
		local x=452+i*32
		paint("Wheat stem",x,82-(i%2)*5,3,28,Color3.fromHex("577C40"),2)
		paint("Wheat head",x-3,75-(i%2)*5,9,16,Color3.fromHex("F4C66D"),5)
	end
	label(banner,"Welcome back!",27,compact and 15 or 25,335,43,32,ink,true)
	label(banner,"Your farm update",29,compact and 57 or 71,310,27,18,ink,false)
	box(card,"Banner edge",0,bannerHeight-2,720,2,gold)
	label(card,summary.Known and "SINCE YOUR LAST VISIT" or "YOUR CURRENT CROPS",29,compact and 111 or 143,500,25,14,muted,true)

	local groups={};local ready=0
	for _,def in definitions do
		local counts=summary[def.Key]
		if type(counts)=="table" and (counts.Total or 0)>0 then
			table.insert(groups,{Def=def,Counts=counts});ready+=counts.Ready or 0
		end
	end
	local tileY,tileHeight=compact and 140 or 176,compact and 164 or 184
	if #groups==0 then
		local empty=box(card,"Empty",29,tileY,662,tileHeight,Color3.fromHex("F2E7C9"),14)
		label(empty,"No crops planted",20,39,622,34,24,ink,true,Enum.TextXAlignment.Center)
		label(empty,"Plant seeds on your plots to start growing.",20,80,622,30,17,muted,false,Enum.TextXAlignment.Center)
	else
		local width=math.min(246,math.floor((662-(#groups-1)*12)/#groups))
		local left=(720-(width*#groups+12*(#groups-1)))/2
		for i,group in groups do
			local def,counts=group.Def,group.Counts
			local tile=box(card,def.Name,left+(i-1)*(width+12),tileY,width,tileHeight,def.Tint,14)
			local edge=Instance.new("UIStroke",tile);edge.Color=def.Edge;edge.Transparency=.3
			local med=circle(tile,"Illustration",width/2-(compact and 24 or 29),compact and 5 or 8,58,Color3.fromHex("FFF4D7"))
			if compact then Instance.new("UIScale",med).Scale=.83 end
			cropArt(med,def.Key,1,5)
			label(tile,def.Name,8,compact and 53 or 66,width-16,30,21,ink,true,Enum.TextXAlignment.Center)
			box(tile,"Divider",14,compact and 85 or 101,width-28,1,def.Edge)
			local grownY,readyY=compact and 88 or 107,compact and 119 or 140
			label(tile,summary.Known and "Grown while away" or "Planted",14,grownY,width-63,28,15,muted,false)
			label(tile,tostring(summary.Known and counts.Grown or counts.Total),width-48,grownY,34,28,18,ink,true,Enum.TextXAlignment.Right)
			label(tile,"Ready to harvest",14,readyY,width-63,28,15,muted,false)
			label(tile,tostring(counts.Ready or 0),width-48,readyY,34,28,18,ink,true,Enum.TextXAlignment.Right)
		end
	end
	local footer=compact and 328 or 376
	label(card,tostring(ready).." ready to harvest now",29,footer,360,43,18,ink,true)
	local button=Instance.new("TextButton")
	button.Name="Continue";button.Text="Back to the farm";button.Font=Enum.Font.GothamBold;button.TextSize=18
	button.TextColor3=Color3.fromHex("FFF5DC");button.BackgroundColor3=Color3.fromHex("456F43")
	button.BorderSizePixel=0;button.Position=UDim2.fromOffset(463,footer);button.Size=UDim2.fromOffset(228,44);button.Parent=card
	Instance.new("UICorner",button).CornerRadius=UDim.new(0,12)
	local stroke=Instance.new("UIStroke",button);stroke.Color=Color3.fromHex("7E9D65");stroke.Transparency=.2
	button.Activated:Once(function()
		player:SetAttribute("LocalTutorialActive",false)
		gui:Destroy()
	end)
end

local function check()
	if shown or waiting or player:GetAttribute("ProfileReady")~=true then return end
	local encoded=player:GetAttribute("FarmReturnSummary")
	if type(encoded)~="string" then return end
	local ok,summary=pcall(Http.JSONDecode,Http,encoded)
	if not ok or type(summary)~="table" then return end
	waiting=true
	task.spawn(function()
		while player.Parent and player:GetAttribute("ProfileReady")==true do
			local blocked=false
			for _,flag in {"LocalTutorialActive","LocalShopActive","LocalDailyActive","LocalGiftActive","LocalSettingsActive","LocalMerchantActive","LocalSantaActive","LocalLevelActive"} do
				if player:GetAttribute(flag) then blocked=true;break end
			end
			if not blocked then
				shown=true;waiting=false;player:SetAttribute("LocalTutorialActive",true);show(summary);return
			end
			task.wait(.3)
		end
		waiting=false
	end)
end
player:GetAttributeChangedSignal("ProfileReady"):Connect(check)
player:GetAttributeChangedSignal("FarmReturnSummary"):Connect(check)
check()
