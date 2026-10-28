-- Temporary client-only prop; never creates a saved pickaxe or requests an award.
assert(game:GetService("RunService"):IsStudio())
local player=game.Players.LocalPlayer;assert(player and player.Character)
local character=player.Character;local humanoid=character:FindFirstChildOfClass("Humanoid")
assert(humanoid and not character:FindFirstChildOfClass("Tool"),"Start with no equipped tool")
local Run=game:GetService("RunService")
local tool=Instance.new("Tool");tool.Name="CosmeticPickaxeRendererTest";tool.CanBeDropped=false
-- Config IDs retain their original capitalization.
tool:SetAttribute("PickaxeId",require(game.ReplicatedStorage.Mining.Config).PickaxeOrder[22])
local handle=Instance.new("Part");handle.Name="Handle";handle.Size=Vector3.new(.35,3,.35);handle.CanCollide=false;handle.Massless=true;handle.Parent=tool
local head=Instance.new("Part");head.Name="PickHead";head.Size=Vector3.new(.45,.4,2.6);head.CFrame=handle.CFrame*CFrame.new(0,1.25,0);head.CanCollide=false;head.Massless=true;head.Parent=tool
local weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=head;weld.Parent=head
tool.Parent=player.Backpack;humanoid:EquipTool(tool)
for _=1,3 do Run.RenderStepped:Wait() end
local art=tool:FindFirstChild("PickaxeAppearance")
assert(art and #art:GetChildren()==26 and handle.Transparency==1 and head.Transparency==1,"Equipped model/template hiding failed")
for _,p in art:GetChildren() do
 assert(p:IsA("BasePart") and not p.Anchored and p.Massless and not p.CanCollide and not p.CanTouch and not p.CanQuery)
 assert(p:FindFirstChildOfClass("WeldConstraint").Part0==handle,"Cosmetic part must follow the real grip")
end
assert(handle.CFrame:PointToObjectSpace(art.Shaft.Position).Magnitude<.01,"Appearance moved away from the native handle")
humanoid:UnequipTools();for _=1,3 do Run.RenderStepped:Wait() end
assert(not tool:FindFirstChild("PickaxeAppearance") and handle.Transparency==0 and head.Transparency==0,"Unequip must remove detailed art and restore template")
humanoid:EquipTool(tool);for _=1,3 do Run.RenderStepped:Wait() end
local count=0;for _,child in tool:GetChildren() do if child.Name=="PickaxeAppearance" then count+=1 end end
assert(count==1,"Re-equipping must not duplicate geometry")
humanoid:UnequipTools();tool:Destroy()
print("PASS26-part equipped epic pickaxe, native grip, template hiding, unequip cleanup and re-equip")
