local player=game:GetService("Players").LocalPlayer
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(mining:WaitForChild("UI"))
local config=require(mining:WaitForChild("Config"))
local messages={
 CocoaGreeting="Hello there. Don't go playing with the snow or you'll get too cold",
 CocoaOffer="Oh, you've gone playing in the snow haven't you. Let me take 5 of those snowballs and get you a nice cup of hot chocolate",
 Waiting="Ho ho ho! I have a special present for you. Come back on Christmas Day to open it!",
 Ready="Ho ho ho! Here's a Snow Pickaxe for being so good this year. It takes half the energy to swing!",
 Claimed="I hope you're enjoying your present. I'll see you again next year!",
}

local gui=Instance.new("ScreenGui")
gui.Name="Santa's present";gui.DisplayOrder=82;gui.ResetOnSpawn=false;gui.Enabled=false
gui.Parent=player:WaitForChild("PlayerGui")
local shade=Instance.new("Frame")
shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.new(0,0,0)
shade.BackgroundTransparency=.58;shade.BorderSizePixel=0;shade.Active=true;shade.Parent=gui
local card=Instance.new("Frame")
card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5)
card.Size=UDim2.new(1,-24,0,298);card.BackgroundColor3=Color3.fromRGB(20,55,51);card.Parent=shade
Instance.new("UICorner",card).CornerRadius=UDim.new(0,18)
local limit=Instance.new("UISizeConstraint",card);limit.MaxSize=Vector2.new(370,298)
local scale=Instance.new("UIScale",card)
local function fit()
 if shade.AbsoluteSize.Y>0 then scale.Scale=math.min(1,math.max(0.1,(shade.AbsoluteSize.Y-20)/298)) end
end
shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
local rim=Instance.new("UIStroke",card);rim.Thickness=2;rim.Color=Color3.fromRGB(239,195,115)
local title=UI.Text(card,"Santa Claus",UDim2.new(1,-28,0,30),UDim2.fromOffset(14,12),22)
title.Font=Enum.Font.GothamBold;title.TextColor3=rim.Color
local preview=UI.Preview(card,"Pickaxe",config.Pickaxes.Snow.Color,"Snow")
preview.Size=UDim2.fromOffset(126,102);preview.Position=UDim2.new(.5,-63,0,44)
local cocoa=UI.Preview(card,"HotChocolate")
cocoa.Size=UDim2.fromOffset(102,80);cocoa.Position=UDim2.new(.5,-51,0,44);cocoa.Visible=false
local dialogue=UI.Text(card,"",UDim2.new(1,-32,0,88),UDim2.fromOffset(16,148),16)
local status=UI.Text(card,"",UDim2.new(1,-24,0,27),UDim2.fromOffset(12,221),13)
status.TextColor3=Color3.fromRGB(255,198,171)
local claim=UI.Button(card,"Claim present",UDim2.new(.6,-20,0,42),UDim2.new(0,14,1,-52))
claim.BackgroundColor3=Color3.fromRGB(132,42,50)
local close=UI.Button(card,"Close",UDim2.new(.4,-14,0,42),UDim2.new(.6,0,1,-52))
local phase,year,speaker
local function show(value)
 gui.Enabled=value
 player:SetAttribute("LocalSantaActive",value)
end
close.Activated:Connect(function() show(false) end)
claim.Activated:Connect(function()
 if phase~="Ready" and phase~="CocoaOffer" then return end
 status.Text=""
 mining.GameRequest:FireServer(phase=="CocoaOffer" and "AcceptHotChocolate" or "ClaimSantaGift",year)
end)
mining.Feedback.OnClientEvent:Connect(function(message,cue,payload)
 if (cue~="SantaGift" and cue~="MrsClaus") or typeof(payload)~="table" then return end
 if payload.Phase=="Error" then
  if gui.Enabled and cue==speaker and payload.Year==year then status.Text=message end
  return
 end
 if payload.Phase=="Close" then
  if cue==speaker then show(false) end
  return
 end
 if not messages[payload.Phase] then return end
 phase,year,speaker=payload.Phase,payload.Year,cue
 local isMrs=cue=="MrsClaus"
 local offer=phase=="Ready" or phase=="CocoaOffer"
 title.Text=isMrs and "Mrs. Claus" or "Santa Claus"
 claim.Text=isMrs and "Accept" or "Claim present"
 preview.Visible=phase=="Ready"
 cocoa.Visible=phase=="CocoaOffer"
 dialogue.Position=UDim2.fromOffset(16,phase=="CocoaOffer" and 130 or offer and 139 or 95)
 dialogue.Text=messages[phase]
 claim.Visible=offer
 close.Position=offer and UDim2.new(.6,0,1,-52) or UDim2.new(.3,7,1,-52)
 status.Text=""
 show(true)
end)
player.CharacterRemoving:Connect(function() show(false) end)
