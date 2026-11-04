-- EDIT only: isolated native tools and desktop/touch-sized cards. No real profile changes.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local module=game.ServerScriptService.DrinkTools:Clone();module.Parent=game.ServerScriptService
local service=require(module)
local fixture=Instance.new("Folder");fixture.Name="WrenchBeltFixture";fixture.Parent=workspace
local rig=Instance.new("Model");rig.Parent=fixture
local human=Instance.new("Humanoid");human.Parent=rig
local backpack=Instance.new("Backpack");backpack.Parent=fixture
local attrs={ProfileReady=true,SpannerUses=19}
local p={Character=rig}
function p:GetAttribute(key) return attrs[key] end
function p:FindFirstChildOfClass(kind) return kind=="Backpack" and backpack end
service.Sync(p)
local tool=backpack:FindFirstChildOfClass("Tool")
assert(tool and tool:GetAttribute("SpannerTool") and tool.RequiresHandle and not tool.CanBeDropped)
assert(#tool:GetChildren()==3 and tool.Handle.Size.Y>1)
for _,part in tool:GetChildren() do
 if part:IsA("BasePart") then assert(part.Massless and not part.CanCollide and not part.CanTouch and not part.CanQuery) end
end
attrs.SpannerUses=18;service.Sync(p)
assert(tool.Parent==backpack and tool.Name:find("18",1,true),"Wear must retain the native Tool")
attrs.SpannerUses=0;service.Sync(p)
assert(not backpack:FindFirstChildOfClass("Tool"),"Exhausted wrench Tool remains")
fixture:Destroy();module:Destroy()
local mining=game.ReplicatedStorage.Mining
local uiModule=mining.UI:Clone();uiModule.Parent=mining;local UI=require(uiModule);uiModule:Destroy()
local gui=Instance.new("ScreenGui");gui.Name="WrenchBeltReview";gui.IgnoreGuiInset=true;gui.Parent=game.CoreGui
for row,width in {82,70} do
 for col,entry in {{"Clay ×40","Ore",Color3.fromRGB(178,104,72)},{"Wrench ×2","Spanner"}} do
  local card=UI.ItemTile(gui,"Card"..row..col,entry[1],entry[2],entry[3])
  card.Size=UDim2.fromOffset(width,row==1 and 76 or 68);card.Position=UDim2.fromOffset(30+(col-1)*100,30+(row-1)*100)
  card.Caption.TextSize=11;card.Caption.Size=UDim2.new(1,-6,.58,0);card.Caption.Position=UDim2.new(0,3,.42,0)
  if col==2 then UI.Durability(card,.8) end
 end
end
task.wait(.2)
for _,card in gui:GetChildren() do assert(card.Caption.TextFits,"Shortcut caption clips") end
print("PASS NATIVE WRENCH: creation, wear identity, exhaustion, noncollision and desktop/touch card text fit")
-- Destroy CoreGui.WrenchBeltReview after visually reviewing the four cards.
