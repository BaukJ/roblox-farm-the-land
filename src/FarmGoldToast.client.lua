local Players=game:GetService("Players")
local TextService=game:GetService("TextService")
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
local gui=player:WaitForChild("PlayerGui"):WaitForChild("GameInterface")
local regular=gui:WaitForChild("Toast")
local warning=gui:WaitForChild("WarningToast")

local gold=regular:Clone()
gold.Name="FarmGoldNotice"
gold.ZIndex=22
gold.BackgroundColor3=Color3.fromRGB(91,69,29)
gold.BackgroundTransparency=.08
gold.TextColor3=Color3.fromRGB(255,218,128)
gold.Visible=false
gold.Parent=gui

local event=Instance.new("BindableEvent")
event.Name="FarmGoldToast"

local revision=0
local fade

local function layout()
	gold.TextSize=regular.TextSize
	local available=math.max(24,math.min(600,gui.AbsoluteSize.X-24))
	local width=TextService:GetTextSize(gold.ContentText,gold.TextSize,gold.Font,Vector2.new(available,100000)).X
	gold.Size=UDim2.fromOffset(math.min(available,math.ceil(width)+24),regular.Size.Y.Offset)

	if warning.Visible then
		gold.Position=warning.Position+UDim2.fromOffset(0,warning.AbsoluteSize.Y+8)
	else
		gold.Position=regular.Position+UDim2.fromOffset(0,regular.AbsoluteSize.Y+8)
	end
end

regular:GetPropertyChangedSignal("Position"):Connect(layout)
regular:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
regular:GetPropertyChangedSignal("TextSize"):Connect(layout)
warning:GetPropertyChangedSignal("Position"):Connect(layout)
warning:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
warning:GetPropertyChangedSignal("Visible"):Connect(layout)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
gold:GetPropertyChangedSignal("ContentText"):Connect(layout)
layout()

event.Event:Connect(function(message)
	if type(message)~="string" or message=="" then return end
	if fade then fade:Cancel();fade=nil end
	revision+=1
	local shown=revision
	gold.Text=message
	gold.TextTransparency=0
	gold.BackgroundTransparency=.08
	layout()
	gold.Visible=true
	task.delay(math.clamp(#message/22,2.5,6),function()
		if revision~=shown then return end
		fade=TweenService:Create(gold,TweenInfo.new(.25),{TextTransparency=1,BackgroundTransparency=1})
		fade:Play()
		task.delay(.25,function()
			if revision==shown then gold.Visible=false;fade=nil end
		end)
	end)
end)
event.Parent=gui
