-- CLIENT cosmetic preview. Never click Buy: only display test wallet/ore counts locally.
assert(game:GetService("RunService"):IsStudio())
local p=game.Players.LocalPlayer
local g=workspace.MiningValley.ExplorationRooms["Copper Cart Hollow"]["Hollow expansion"];local frame=g.Dorin:GetAttribute("DorinFrame")
local camera=workspace.CurrentCamera
_G.CartUI={Mode="Locked"}
local record=Instance.new("Folder");record.Name="MinecartUIFixture";record:SetAttribute("OwnerName","Your minecart");record:SetAttribute("Count",0);record:SetAttribute("Ore","Bauxite")
local body=Instance.new("Part");body.Name="Body";body.Anchored=true;body.Transparency=1;body.CanCollide=false;body.CanQuery=false;body.CanTouch=false
body.CFrame=g:GetAttribute("MinecartSpawnFrame");body.Parent=record;record.Parent=workspace.Minecarts
_G.CartUI.Connection=game:GetService("RunService").RenderStepped:Connect(function()
 p:SetAttribute("TutorialSeenStep",3);p:SetAttribute("CrownTipSeen",true);p:SetAttribute("EnergyTipSeen",true);p:SetAttribute("DailyTipSeen",true)
 local owned=_G.CartUI.Mode=="Owned" or _G.CartUI.Mode=="Tutorial"
 p:SetAttribute("MinecartOwned",owned)
 if _G.CartUI.Mode=="Tutorial" then p:SetAttribute("MinecartTipTriggered",true);p:SetAttribute("MinecartTipSeen",false) else p:SetAttribute("MinecartTipSeen",true) end
 p.Inventory.Bauxite.Value=_G.CartUI.Mode=="Ready" and 20 or 12;p.leaderstats.Cash.Value=_G.CartUI.Mode=="Ready" and 5000 or 4000
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if root then root.CFrame=frame*CFrame.new(0,3,-8)*CFrame.Angles(0,math.pi,0);root.AssemblyLinearVelocity=Vector3.zero end
 camera.CameraType=Enum.CameraType.Scriptable;camera.CFrame=CFrame.lookAt(frame:PointToWorldSpace(Vector3.new(11,8,-18)),frame.Position+Vector3.new(0,2,0))
end)
function _G.CartUI.Check()
 local gui=p.PlayerGui.Dorin;local card=gui.Backdrop.DorinCard
 for _,v in card:GetDescendants() do if v:IsA("TextLabel") or v:IsA("TextButton") then assert(v.TextFits,v.Name.." clips") end end
 if _G.CartUI.Mode=="Locked" then assert(not card.BuyMinecart.Active and card.BuyMinecart.Text:find("12/20",1,true) and card.BuyMinecart.Text:find("4000/5000",1,true)) end
 if _G.CartUI.Mode=="Ready" then assert(card.BuyMinecart.Active and card.BuyMinecart.Text:find("20/20",1,true) and card.BuyMinecart.Text:find("5000/5000",1,true)) end
 local welcome=p.PlayerGui.Welcome
 if _G.CartUI.Mode=="Tutorial" then
  assert(welcome.Enabled)
  for _,v in welcome:GetDescendants() do if v:IsA("TextLabel") or v:IsA("TextButton") then assert(v.TextFits,v.Name.." tutorial clips") end end
 end
 local energy=p.PlayerGui.EnergyHUD.EnergyBar.EnergyText
 assert(energy.Text:find("/ 100 + 50",1,true) and energy.TextFits)
 print("PASS cart UI",_G.CartUI.Mode,"dialogue/costs/affordability/tutorial and crown energy")
end
function _G.CartUI.Load(count)record:SetAttribute("Count",count)end
task.wait(.4);_G.CartUI.Check()
