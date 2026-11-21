local UI=require(script.Parent.UI)
local TutorialCard={}
function TutorialCard.Create(parent,name,onDismiss,warningText,buttonText)
 local gui=Instance.new("ScreenGui");gui.Name=name;gui.DisplayOrder=110;gui.ResetOnSpawn=false;gui.Enabled=false;gui.Parent=parent
 local shade=Instance.new("TextButton");shade.Name="Backdrop";shade.Text="";shade.AutoButtonColor=false;shade.Modal=true;shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.4;shade.Parent=gui
 local card=Instance.new("Frame");card.Name="WelcomeCard";card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5);card.Size=UDim2.fromOffset(420,292);card.BackgroundColor3=Color3.new(1,1,1);card.BorderSizePixel=0;card.Parent=shade
 Instance.new("UICorner",card).CornerRadius=UDim.new(0,18)
 local gradient=Instance.new("UIGradient",card);gradient.Color=ColorSequence.new(Color3.fromRGB(43,66,69),Color3.fromRGB(18,28,38));gradient.Rotation=75
 local stroke=Instance.new("UIStroke",card);stroke.Color=Color3.fromRGB(238,201,126);stroke.Transparency=.35
 local title=UI.Text(card,"",UDim2.new(1,-40,0,42),UDim2.fromOffset(20,18),20);title.Font=Enum.Font.GothamBold;title.TextColor3=Color3.fromRGB(255,216,139)
 local message=UI.Text(card,"",UDim2.new(1,-48,0,80),UDim2.fromOffset(24,70),18)
 local warning=UI.Text(card,warningText or "",UDim2.new(1,-48,0,48),UDim2.fromOffset(24,157),16);warning.Visible=false;warning.TextColor3=Color3.fromRGB(255,185,147)
 local button=UI.Button(card,buttonText or "Got it",UDim2.new(1,-48,0,44),UDim2.fromOffset(24,225),onDismiss);button.Name="Continue";button.BackgroundColor3=Color3.fromRGB(202,163,83);button.TextColor3=Color3.fromRGB(24,31,37)
 local function bindLayout(onResize)
  UI.Responsive(gui,function(_,viewport)
   if viewport.X<100 or viewport.Y<100 then return end
   local short=viewport.Y<450
   local height=short and 230 or 292
   card.Size=UDim2.fromOffset(420,height);card.Position=UDim2.new(.5,0,.5,short and -38 or 0)
   title.TextSize=short and 18 or 20
   message.Position=UDim2.fromOffset(24,short and 55 or 70);message.Size=UDim2.new(1,-48,0,warning.Visible and (short and 80 or 90) or (short and 118 or 138));message.TextSize=short and 16 or 18
   warning.Position=UDim2.fromOffset(24,short and 137 or 164);warning.Size=UDim2.new(1,-48,0,short and 36 or 48);warning.TextSize=short and 14 or 16
   button.Position=UDim2.fromOffset(24,short and 178 or 225);button.Size=UDim2.new(1,-48,0,short and 38 or 44)
   local scale=card:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",card)
   scale.Scale=math.min(1,(viewport.X-24)/420,(viewport.Y-(short and 100 or 24))/height)
   if onResize then onResize() end
  end)
 end
 return {Gui=gui,Card=card,Title=title,Message=message,Warning=warning,BindLayout=bindLayout}
end
return TutorialCard
