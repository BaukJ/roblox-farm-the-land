-- Client during StudioAdminReset's server pause. Read-only checks and a Studio-only test acknowledgement.
assert(game:GetService('RunService'):IsStudio() and game:GetService('RunService'):IsClient())
local p=game.Players.LocalPlayer;local review=game.ReplicatedStorage.Mining:WaitForChild('StudioAdminResetReview',15);assert(review)
local deadline=os.clock()+20
while not review:GetAttribute('Ready') and os.clock()<deadline do task.wait(.1) end
task.wait(.5)
local ok,err=pcall(function()
 assert(review:GetAttribute('Ready') and p:GetAttribute('ProfileReady'))
 assert(p:GetAttribute('TutorialStep')==0 and p:GetAttribute('TutorialSeenStep')==-1)
 assert((p.Character.HumanoidRootPart.Position-Vector3.new(0,4,110)).Magnitude<6)
 assert(p.PlayerGui:FindFirstChild('GameInterface') and p.PlayerGui:FindFirstChild('Toolbelt'),'Bag UI missing')
 assert(p.Character:FindFirstChild('HipBags') and p.Character.HipBags:FindFirstChild('RightBag'),'Starter hip bag missing')
 local gui=p.PlayerGui:FindFirstChild('Welcome');assert(gui and gui.Enabled,'Welcome not visible')
 local found=false
 for _,v in gui.Backdrop.WelcomeCard:GetChildren() do if v:IsA('TextLabel') and v.Text=='WELCOME TO MINING VALLEY' then found=true end end
 assert(found,'Another contextual message covered the reset welcome')
 assert(not p:GetAttribute('LocalShopActive') and not p:GetAttribute('LocalDailyActive') and not p:GetAttribute('LocalSettingsActive'),'Stale menu blocked welcome')
end)
review:FireServer(ok,err or 'Client reset checks passed')
assert(ok,err)
print('PASS actual client immediately after reset: village spawn, welcome visible, bag UI/hip bag retained and menus closed')
