-- CLIENT cosmetic attributes/nearby trader only. Never click a purchase in this fixture.
local p=game.Players.LocalPlayer;local root=p.Character.HumanoidRootPart;local village=workspace.MiningValley;local forest=village:FindFirstChild('Halloween forest') or village;forest.ForestTrader.CFrame=root.CFrame*CFrame.new(0,0,-4)
p:SetAttribute('SpiderLegs',30)
local gui=p.PlayerGui.ForestTrader;gui.Enabled=true
for _,name in {'EnergyHUD','Toolbelt'} do local g=p.PlayerGui:FindFirstChild(name);if g then g.Enabled=true end end
workspace.CurrentCamera.CameraType=Enum.CameraType.Custom
local card=gui.Backdrop.TraderCard
for i=1,10 do if gui.Backdrop.Visible then break end;task.wait(.15) end
assert(gui.Backdrop.Visible,'Trader opens on approach');task.wait(.2)
for _,v in card:GetDescendants() do if v:IsA('TextLabel') or v:IsA('TextButton') then assert(v.TextFits,'Trader text clipped: '..v.Name) end end
local view=workspace.CurrentCamera.ViewportSize;local a,b=card.AbsolutePosition,card.AbsoluteSize
local origin,size=gui.Backdrop.AbsolutePosition,gui.Backdrop.AbsoluteSize
assert(a.X>=origin.X-1 and a.Y>=origin.Y-1 and a.X+b.X<=origin.X+size.X+1 and a.Y+b.Y<=origin.Y+size.Y+1,'Trader card outside GUI viewport')
assert(card.Torch.Active and card.Torch.Text:find('30/10'),'Torch offer with live count')
assert(card.Orb.Active and card.Orb.Text:find('30/30'),'Affordable orb with live leg count')
p:SetAttribute('SpiderLegs',0);task.wait(.2);assert(not card.Orb.Active and not card.SellOne.Active and not card.Torch.Active,'Insufficient legs disable trade buttons')
print('PASS forest trader UI',view,'text fits, bounds, leg counts and affordability')
