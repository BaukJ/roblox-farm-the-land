-- Run on Client in Studio Play; temporary artwork gallery, no inventory/progression changes.
assert(game:GetService("RunService"):IsStudio())
local player=game.Players.LocalPlayer;assert(player,"Client Play only")
local mining=game.ReplicatedStorage.Mining
local Config=require(mining.Config);local Model=require(mining.PickaxeModel);local UI=require(mining.UI)
local seen={};local previous;local maximum=0
for _,id in Config.PickaxeOrder do
 local style=Model.Style(id);assert(not seen[style.Form],"Each pickaxe needs a unique silhouette");seen[style.Form]=true
 if previous then assert(math.sqrt((style.Head.R-previous.R)^2+(style.Head.G-previous.G)^2+(style.Head.B-previous.B)^2)>.2,"Adjacent palettes too similar") end
 previous=style.Head
 local model=Model.Create(id);local parts=0
 for _,p in model:GetDescendants() do
  assert(not p:IsA("LuaSourceContainer") and not p:IsA("Light") and not p:IsA("ParticleEmitter"))
  if p:IsA("BasePart") then parts+=1;assert(p.Anchored and p.Massless and not p.CanCollide and not p.CanTouch and not p.CanQuery);assert(p.Size.X>0 and p.Size.Y>0 and p.Size.Z>0) end
 end
 maximum=math.max(maximum,parts);assert(parts<=32,"Keep equipped art inexpensive");model:Destroy()
end
print("PASS22 distinct pickaxe silhouettes/palettes; static non-colliding geometry; maximum parts",maximum)
local old=player.PlayerGui:FindFirstChild("PickaxeArtReview");if old then old:Destroy() end
local gui=Instance.new("ScreenGui");gui.Name="PickaxeArtReview";gui.IgnoreGuiInset=true;gui.DisplayOrder=200;gui.Parent=player.PlayerGui
local panel=Instance.new("Frame");panel.Size=UDim2.new(1,-24,1,-24);panel.Position=UDim2.fromOffset(12,12);panel.BackgroundColor3=Color3.fromRGB(18,27,39);panel.Parent=gui
local grid=Instance.new("UIGridLayout");grid.CellSize=UDim2.new(1/6,-8,1/4,-8);grid.CellPadding=UDim2.fromOffset(8,8);grid.SortOrder=Enum.SortOrder.LayoutOrder;grid.Parent=panel
for i,id in Config.PickaxeOrder do
 local row=Instance.new("Frame");row.LayoutOrder=i;row.BackgroundColor3=Color3.fromRGB(34,45,59);row.Parent=panel
 local picture=UI.Preview(row,"Pickaxe",nil,id);picture.Size=UDim2.new(1,0,1,-20);picture.Position=UDim2.new();picture.CurrentCamera.FieldOfView=32
 local label=UI.Text(row,tostring(Config.Pickaxes[id].RequiredLevel).." • "..Config.Pickaxes[id].Name,UDim2.new(1,-4,0,20),UDim2.new(0,2,1,-20),10);label.TextWrapped=true
end

game:GetService("RunService").RenderStepped:Wait();game:GetService("RunService").RenderStepped:Wait()
for _,row in panel:GetChildren() do if row:IsA("Frame") then
 local view=row:FindFirstChildOfClass("ViewportFrame");local camera=view.CurrentCamera
 local bounds,size=view.PickaxeAppearance:GetBoundingBox()
 local vertical=math.tan(math.rad(camera.FieldOfView/2));local horizontal=vertical*view.AbsoluteSize.X/view.AbsoluteSize.Y
 for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
  local p=camera.CFrame:PointToObjectSpace(bounds:PointToWorldSpace(size*Vector3.new(x,y,z)/2))
  assert(p.Z<0 and math.abs(p.X)<=-p.Z*horizontal and math.abs(p.Y)<=-p.Z*vertical,"Pickaxe thumbnail clips its model")
 end end end
end end
print("PASS every complete pickaxe model fits its thumbnail")
