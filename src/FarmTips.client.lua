local player=game:GetService("Players").LocalPlayer
local Shared=game:GetService("ReplicatedStorage"):WaitForChild("Mining")
local UI=require(Shared.UI)
local Http=game:GetService("HttpService")
local Tween=game:GetService("TweenService")
local gold=Color3.fromRGB(238,201,126)
local green=Color3.fromRGB(49,69,66)
local gui=Instance.new("ScreenGui");gui.Name="FarmTips";gui.DisplayOrder=104;gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local opened=false
local render
local optimisticSeen={}
local narrow=false
local entry=UI.Button(gui,"",UDim2.fromOffset(60,46),nil,function()end);entry.Name="OpenTips";entry.AnchorPoint=Vector2.new(1,0);entry.BackgroundColor3=green
local attentionScale=Instance.new("UIScale");attentionScale.Name="AttentionScale";attentionScale.Parent=entry
local attentionTween
local function attention(enabled)
	if enabled and not attentionTween then
		attentionTween=Tween:Create(attentionScale,TweenInfo.new(.6,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Scale=1.18});attentionTween:Play()
	elseif not enabled and attentionTween then
		attentionTween:Cancel();attentionTween=nil;attentionScale.Scale=1
	end
end
local paper=Instance.new("Frame");paper.Name="TipScroll";paper.Size=UDim2.fromOffset(22,27);paper.AnchorPoint=Vector2.new(.5,0);paper.Position=UDim2.new(.5,0,0,4);paper.BackgroundColor3=Color3.fromRGB(237,216,174);paper.BorderSizePixel=0;paper.Parent=entry
Instance.new("UICorner",paper).CornerRadius=UDim.new(0,3)
for i=1,3 do
	local tick=UI.Text(paper,"!",UDim2.fromOffset(9,8),UDim2.fromOffset(2,2+(i-1)*8),9);tick.TextColor3=green;tick.Font=Enum.Font.GothamBold
	local line=Instance.new("Frame");line.Size=UDim2.fromOffset(9,2);line.Position=UDim2.fromOffset(11,6+(i-1)*8);line.BackgroundColor3=Color3.fromRGB(126,105,70);line.BorderSizePixel=0;line.Parent=paper
end
local caption=UI.Text(entry,"TIPS",UDim2.new(1,0,0,12),UDim2.new(0,0,1,-13),9);caption.Font=Enum.Font.GothamBold;caption.TextColor3=gold
local badge=UI.Text(entry,"",UDim2.fromOffset(23,23),UDim2.new(1,-20,0,-5),13);badge.Name="UnreadCount";badge.BackgroundTransparency=0;badge.BackgroundColor3=gold;badge.TextColor3=Color3.fromRGB(57,41,21);badge.Font=Enum.Font.GothamBold;badge.ZIndex=3
Instance.new("UICorner",badge).CornerRadius=UDim.new(1,0)
local stroke=Instance.new("UIStroke",entry);stroke.Color=gold;stroke.Thickness=2;stroke.Enabled=false
local shade=Instance.new("TextButton");shade.Name="Backdrop";shade.Size=UDim2.fromScale(1,1);shade.Text="";shade.Modal=true;shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.35;shade.Visible=false;shade.Parent=gui
local card=Instance.new("Frame");card.Name="TipsCard";card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5);card.Size=UDim2.fromOffset(760,600);card.BackgroundColor3=Color3.fromRGB(26,43,48);card.BorderSizePixel=0;card.Parent=shade
Instance.new("UICorner",card).CornerRadius=UDim.new(0,18)
local title=UI.Text(card,"TIPS",UDim2.new(1,-80,0,34),UDim2.fromOffset(20,14),22);title.Font=Enum.Font.GothamBold;title.TextColor3=gold
local scroll=Instance.new("ScrollingFrame");scroll.Name="TipList";scroll.Size=UDim2.new(1,-32,1,-68);scroll.Position=UDim2.fromOffset(16,58);scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0;scroll.ScrollBarThickness=5;scroll.ScrollingDirection=Enum.ScrollingDirection.Y;scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;scroll.CanvasSize=UDim2.new();scroll.Parent=card
local layout=Instance.new("UIListLayout",scroll);layout.Padding=UDim.new(0,8);layout.SortOrder=Enum.SortOrder.LayoutOrder
local cells={}
local function setOpen(value)
	if value==opened then return end
	opened=value;shade.Visible=value
	if value then
		attention(false)
	end
	if render then render() end
end
entry.Activated:Connect(function()
	setOpen(not opened)
end)
player:GetAttributeChangedSignal("GameplayResetVersion"):Connect(function()setOpen(false)end)
local close=UI.Button(card,"×",UDim2.fromOffset(48,48),UDim2.new(1,-56,0,4),function()setOpen(false)end);close.Name="Close";close.TextSize=32
UI.DismissOutside(card,function()setOpen(false)end)

local function decode()
	local raw=player:GetAttribute("FarmTips")
	if type(raw)~="string" then return {} end
	local ok,value=pcall(Http.JSONDecode,Http,raw)
	return ok and type(value)=="table" and value or {}
end
render=function()
	local tips=decode()
	for _,tip in tips do
		if optimisticSeen[tip.Id] then tip.Seen=true end
	end
	table.sort(tips,function(a,b)
		if a.Seen~=b.Seen then return a.Seen==false end
		return (a.Order or 0)<(b.Order or 0)
	end)
	for _,cell in cells do cell.Row:Destroy() end
	table.clear(cells)
	for i,tip in tips do
		local row=Instance.new("Frame");row.Name="Tip"..tip.Id;row.Size=UDim2.new(1,-8,0,narrow and 98 or 84);row.BackgroundColor3=tip.Seen and Color3.fromRGB(39,56,60) or Color3.fromRGB(92,72,35);row.BorderSizePixel=0;row.LayoutOrder=i;row.Parent=scroll
		Instance.new("UICorner",row).CornerRadius=UDim.new(0,8)
		local text=UI.Text(row,tip.Text,UDim2.new(1,-(narrow and 112 or 148),1,-14),UDim2.fromOffset(14,7),narrow and 20 or 24);text.Name="Description";text.TextWrapped=true;text.TextXAlignment=Enum.TextXAlignment.Left;text.TextYAlignment=Enum.TextYAlignment.Center
		text.TextColor3=tip.Seen and Color3.fromRGB(237,242,247) or gold
		local dismiss=UI.Button(row,tip.Seen and "Dismissed ✓" or "Dismiss",UDim2.fromOffset(narrow and 94 or 122,48),UDim2.new(1,-(narrow and 104 or 132),.5,-24),function()
			if tip.Seen then return end
			optimisticSeen[tip.Id]=true
			Shared.GameRequest:FireServer("FarmTipDismiss",tip.Id)
			render()
		end);dismiss.Name="Dismiss";dismiss.TextSize=16
		dismiss.Active=not tip.Seen;dismiss.AutoButtonColor=not tip.Seen
		dismiss.BackgroundColor3=tip.Seen and green or Color3.fromRGB(180,136,58)
		cells[i]={Row=row,Text=text,Dismiss=dismiss}
	end
	local unseen=0
	for _,tip in tips do if tip.Seen~=true then unseen+=1 end end
	local available=player:GetAttribute("ProfileReady")==true and #tips>0
	local blocked=player:GetAttribute("LocalShopActive") or player:GetAttribute("LocalMerchantActive") or player:GetAttribute("LocalGiftActive") or player:GetAttribute("LocalLevelActive") or player:GetAttribute("LocalSettingsActive") or player:GetAttribute("LocalTutorialActive") or player:GetAttribute("LocalBoostsActive") or ((player:GetAttribute("LocalDailyActive") or player:GetAttribute("LocalQuestActive")) and not opened)
	entry.Visible=available and not blocked
	if blocked and opened then setOpen(false) end
	if not available then setOpen(false) end
	attention(entry.Visible and not opened and unseen>0)
	badge.Visible=unseen>0;badge.Text=tostring(unseen)
	stroke.Enabled=unseen>0
	entry.BackgroundColor3=unseen>0 and Color3.fromRGB(49,69,66) or green
	if not opened then return end
	if #tips==0 then
		local row=Instance.new("Frame");row.Name="Empty";row.Size=UDim2.new(1,-8,0,70);row.BackgroundColor3=Color3.fromRGB(39,56,60);row.BorderSizePixel=0;row.LayoutOrder=1;row.Parent=scroll;Instance.new("UICorner",row).CornerRadius=UDim.new(0,8)
		local text=UI.Text(row,"More tips will appear as you earn coins.",UDim2.new(1,-28,1,-14),UDim2.fromOffset(14,7),19);text.TextWrapped=true;text.TextXAlignment=Enum.TextXAlignment.Left
		cells[1]={Row=row,Text=text}
	end
end
player:GetAttributeChangedSignal("FarmTips"):Connect(function()
	table.clear(optimisticSeen)
	render()
end)
for _,name in {"ProfileReady","LocalShopActive","LocalMerchantActive","LocalGiftActive","LocalLevelActive","LocalSettingsActive","LocalTutorialActive","LocalDailyActive","LocalQuestActive","LocalBoostsActive"} do
	player:GetAttributeChangedSignal(name):Connect(render)
end
UI.Responsive(gui,function(_,viewport)
	local hud=UI.HUDLayout(viewport);narrow=viewport.X<600
	entry.Position=hud.WarehousePosition+UDim2.fromOffset(0,38)
	entry.Size=UDim2.fromOffset(narrow and 46 or 60,46)
	local width=narrow and 380 or 760;local height=narrow and 560 or 600
	card.Size=UDim2.fromOffset(width,height)
	local scale=card:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",card);scale.Scale=math.min(1,(viewport.X-24)/width,(viewport.Y-30)/height)
	for _,cell in cells do
		cell.Row.Size=UDim2.new(1,-8,0,narrow and 98 or 84)
		cell.Text.Size=UDim2.new(1,-(narrow and 112 or 148),1,-14)
		cell.Text.TextSize=narrow and 20 or 24
		if cell.Dismiss then
			cell.Dismiss.Size=UDim2.fromOffset(narrow and 94 or 122,48)
			cell.Dismiss.Position=UDim2.new(1,-(narrow and 104 or 132),.5,-24)
			cell.Dismiss.TextSize=narrow and 13 or 16
		end
	end
end)
render()




