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
	player:SetAttribute("LocalTutorialActive",false)
end)
view.Title.Text="WELCOME TO FARM THE LAND"
view.Message.Text="Complete the tutorial to get started."
view.BindLayout()
local function update()
	local show=player:GetAttribute("ProfileReady")==true and not dismissed
		and player:GetAttribute("FarmWelcomeSeen")==false and player:GetAttribute("FarmTutorial")==Tutorial.Buy
	if show~=view.Gui.Enabled then
		view.Gui.Enabled=show
		player:SetAttribute("LocalTutorialActive",show)
	end
end
for _,name in {"ProfileReady","FarmWelcomeSeen","FarmTutorial"} do
	player:GetAttributeChangedSignal(name):Connect(update)
end
update()
