-- CLIENT command bar in Studio Play: cosmetic artwork gallery only; no grants or profile edits.
assert(game:GetService("RunService"):IsStudio())
local p=game.Players.LocalPlayer;assert(p,"Client preview only")
local mining=game.ReplicatedStorage.Mining;local C=require(mining.Config);local Preview=require(mining.MinerPreview);local UI=require(mining.UI)
local old=p.PlayerGui:FindFirstChild("MinerArtReview");if old then old:Destroy() end
local gui=Instance.new("ScreenGui");gui.Name="MinerArtReview";gui.IgnoreGuiInset=true;gui.DisplayOrder=200;gui.Parent=p.PlayerGui
local scroll=UI.Scroll(gui,UDim2.new(1,-24,1,-24),UDim2.fromOffset(12,12));scroll.BackgroundTransparency=0;scroll.BackgroundColor3=UI.Colors.Panel
local base={Head="H22",Engine="E10",Basket="B10",Frame="F2"}
local models={}
for _,entry in {{"Head",C.HeadOrder},{"Engine",C.EngineOrder},{"Basket",C.BasketOrder},{"Frame",C.FrameOrder}} do
 for _,id in entry[2] do
  local build=table.clone(base);build[entry[1]]=id
  local row=UI.Row(scroll,160);UI.Text(row,entry[1].." • "..id,UDim2.fromOffset(120,40))
  local holder=Instance.new("Frame");holder.Size=UDim2.new(1,-140,1,-8);holder.Position=UDim2.fromOffset(130,4);holder.BackgroundTransparency=1;holder.Parent=row
  local view=Preview.Thumbnail(holder,build,entry[1]);table.insert(models,view)
 end
end
local stage=UI.Row(scroll,310);Preview.Create(stage,base,function(kind)print("MINER HOTSPOT",kind)end)
task.wait(.3)
for _,view in models do
 local geometry=view.Miner.Geometry;assert(#geometry:GetChildren()>0)
 local size=view.AbsoluteSize;local tan=math.tan(math.rad(view.CurrentCamera.FieldOfView/2));local aspect=size.X/size.Y
 for _,part in geometry:GetChildren() do
  assert(part.Anchored and not part.CanCollide and not part.CanTouch)
  for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
   local corner=part.CFrame:PointToWorldSpace(part.Size*Vector3.new(x,y,z)/2)
   local v=view.CurrentCamera.CFrame:PointToObjectSpace(corner)
   assert(v.Z<0 and math.abs(v.X/-v.Z)<=tan*aspect and math.abs(v.Y/-v.Z)<=tan,"Part thumbnail clipped")
  end end end
 end
end
print("PASS NATIVE MINER ART: 44 actual component pictures and fitted bounds. Inspect gallery and repeat on phone; remove MinerArtReview afterwards.")
