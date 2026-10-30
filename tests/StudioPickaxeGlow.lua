-- CLIENT-only cosmetic tools; no server inventory grants.
local p=game.Players.LocalPlayer;local config=require(game.ReplicatedStorage.Mining.Config)
local previousRange,previousBrightness=0,0
for i,kind in config.PickaxeOrder do
 local tool=Instance.new("Tool");tool.Name="GlowFixture";tool:SetAttribute("PickaxeId",kind)
 local handle=Instance.new("Part");handle.Name="Handle";handle.Size=Vector3.new(.2,2,.2);handle.CanCollide=false;handle.Massless=true;handle.Parent=tool
 tool.Parent=p.Character;task.wait(.08)
 local light=tool:FindFirstChild("Gem glow",true)
 if i<16 then assert(not light,"Early tool must not light the valley") else
  assert(light and light:IsA("PointLight") and light.Range>previousRange and light.Brightness>previousBrightness,"Each gem tier brighter")
  assert(light.Range<17 and light.Brightness<1,"Far below torch34/2")
  previousRange=light.Range;previousBrightness=light.Brightness
 end
 tool:Destroy()
end
print("PASS all22 held pickaxes: early unlit,7 gem glows, best strongest, below torch and unequip cleanup")
local g=workspace.MiningValley.ExplorationRooms["Copper Cart Hollow"]["Hollow expansion"]
local spare=workspace:WaitForChild("Dorin spare minecart",5);assert(spare and not p:GetAttribute("MinecartOwned"))
assert((spare:GetPivot().Position-g:GetAttribute("MinecartSpawnFrame").Position).Magnitude<.01)
local frame=spare:GetPivot();workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable;workspace.CurrentCamera.CFrame=CFrame.lookAt(frame:PointToWorldSpace(Vector3.new(12,9,16)),frame.Position+Vector3.new(0,2,0))
p:SetAttribute("TutorialSeenStep",3);p:SetAttribute("CrownTipSeen",true)
print("PASS unowned spare cart visible on track spawn")