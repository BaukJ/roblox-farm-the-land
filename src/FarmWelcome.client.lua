-- First-join welcome card, like Mining Valley's. It shows once, while the tutorial is still at its start.
local player=game.Players.LocalPlayer
local shared=game.ReplicatedStorage:WaitForChild("Mining")
local TutorialCard=require(shared:WaitForChild("TutorialCard"))
local Tutorial=require(shared:WaitForChild("FarmTutorial"))
local dismissed=false
local view
view=TutorialCard.Create(player:WaitForChild("PlayerGui"),"FarmWelcome",function()
	dismissed=true
	shared.ShopRequest:FireServer("FarmWelcomeSeen")
	view.Gui.Enabled=false
	player:SetAttribute("LocalWelcomeModal",false)
	player:SetAttribute("LocalTutorialActive",false)
end)
view.Title.Text="WELCOME TO FARM THE LAND"
view.Message.Text="Buy Wheat seeds, plant them on your land, then harvest and sell."

-- A small illustrated field makes the first card recognizable at a glance.
local art=Instance.new("Frame")
art.Name="FieldIllustration";art.BackgroundColor3=Color3.fromHex("78B8BF")
art.BorderSizePixel=0;art.ClipsDescendants=true;art.Parent=view.Card
Instance.new("UICorner",art).CornerRadius=UDim.new(0,9)
local function shape(name,color,x,y,w,h,round,rotation)
	local item=Instance.new("Frame")
	item.Name=name;item.BorderSizePixel=0;item.BackgroundColor3=Color3.fromHex(color)
	item.AnchorPoint=Vector2.new(.5,.5);item.Position=UDim2.fromScale(x,y)
	item.Size=UDim2.fromScale(w,h);item.Rotation=rotation or 0;item.Parent=art
	if round then Instance.new("UICorner",item).CornerRadius=UDim.new(1,0) end
	return item
end
shape("Sun","F7D785",.78,.26,.062,.27,true)
shape("Distant hill","86A85F",.28,.83,.85,.7,true)
shape("Near hill","5D854D",.87,.86,.9,.72,true)
shape("Field","AA7846",.5,1.12,1.12,.64,false)
for i=1,9 do
	local x=.05+(i-1)*.112
	shape("Crop row","D9A75C",x,.94,.018,.33,true,(x-.5)*32)
end
-- Barn and roof sit above the rows.
shape("Barn","A84F39",.31,.62,.13,.33,false)
shape("Roof left","623D2D",.266,.44,.105,.075,true,-13)
shape("Roof right","623D2D",.354,.44,.105,.075,true,13)
shape("Door","F0D5A0",.31,.69,.04,.19,false)
shape("Window","F5D992",.35,.55,.021,.07,false)
for i=1,5 do
	local x=.56+i*.069
	shape("Wheat stem","688342",x,.73,.008,.36,true)
	local y=.53-(i%2)*.07
	shape("Wheat head","F1C76A",x,y,.018,.18,true)
	for grain=1,3 do
		local side=grain%2==0 and 1 or -1
		shape("Wheat grain","F5D787",x+side*.008,y+.055-grain*.04,.015,.067,true,side*30)
	end
end
view.BindLayout(function()
	local viewport=view.Gui.AbsoluteSize
	local short=viewport.Y<450
	view.Title.Position=UDim2.fromOffset(20,short and 8 or 14)
	view.Title.Size=UDim2.new(1,-40,0,short and 34 or 38)
	art.Position=UDim2.fromOffset(24,short and 46 or 58)
	art.Size=UDim2.new(1,-48,0,short and 65 or 88)
	view.Message.Position=UDim2.fromOffset(24,short and 116 or 153)
	view.Message.Size=UDim2.new(1,-48,0,short and 52 or 62)
end)
local function update()
	local show=player:GetAttribute("ProfileReady")==true and not dismissed
		and player:GetAttribute("FarmWelcomeSeen")==false and player:GetAttribute("FarmTutorial")==Tutorial.Buy
	if show~=view.Gui.Enabled then
		view.Gui.Enabled=show
		player:SetAttribute("LocalWelcomeModal",show)
		player:SetAttribute("LocalTutorialActive",show)
	end
end
for _,name in {"ProfileReady","FarmWelcomeSeen","FarmTutorial"} do
	player:GetAttributeChangedSignal(name):Connect(update)
end
update()
