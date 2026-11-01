-- Client Play only: native shared artwork/cards, no purchase callbacks or grants.
assert(game:GetService("RunService"):IsStudio())
local player=game.Players.LocalPlayer;assert(player,"Client Play only")
local UI=require(game.ReplicatedStorage.Mining.UI)
local Config=require(game.ReplicatedStorage.Mining.CommerceConfig)
local old=player.PlayerGui:FindFirstChild("OrbPictureReview");if old then old:Destroy()end
local gui=Instance.new("ScreenGui");gui.Name="OrbPictureReview";gui.IgnoreGuiInset=true;gui.DisplayOrder=220;gui.Parent=player.PlayerGui
local panel=Instance.new("Frame");panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5);panel.BackgroundColor3=UI.Colors.Panel;panel.Parent=gui
local pictures,cards={},{}
for i,kind in {"TeleportCrystal","TeleportCrystalPack"} do
 local view=UI.Preview(panel,kind);view.Name=kind;table.insert(pictures,view)
 local card,name,cost=UI.ShopTile(panel,"Buy"..kind,kind)
 name.Text=Config.Products[kind].Name;cost.Text="\u{E002} "..Config.Products[kind].Price
 table.insert(cards,card);table.insert(pictures,card:FindFirstChildOfClass("ViewportFrame"))
end
UI.Responsive(gui,function(_,viewport)
 local width=math.min(620,viewport.X-24);panel.Size=UDim2.fromOffset(width,290)
 for i,card in cards do
  card.Size=UDim2.new(.5,-18,0,100);card.Position=UDim2.new((i-1)*.5,12,0,176)
  local view=panel[i==1 and "TeleportCrystal" or "TeleportCrystalPack"]
  view.Size=UDim2.new(.5,-24,0,152);view.Position=UDim2.new((i-1)*.5,12,0,12)
 end
end)
task.wait(.2)
for _,view in pictures do
 local count=0
 for _,child in view:GetChildren() do if child:IsA("Model") then count+=1 end end
 assert(count==view:GetAttribute("OrbCount") and (count==1 or count==3),"One/three actual orb models")
 local camera=view.CurrentCamera
 local vertical=math.tan(math.rad(camera.FieldOfView/2));local horizontal=vertical*view.AbsoluteSize.X/view.AbsoluteSize.Y
 for _,part in view:GetDescendants() do if part:IsA("BasePart") then
  assert(part.Anchored and not part.CanCollide and not part.CanQuery)
  for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
   local p=camera.CFrame:PointToObjectSpace(part.CFrame:PointToWorldSpace(part.Size*Vector3.new(x,y,z)/2))
   assert(p.Z<0 and math.abs(p.X)<=-p.Z*horizontal and math.abs(p.Y)<=-p.Z*vertical,"Orb art clipped")
  end end end
 end end
end
for _,card in cards do for _,label in card:GetChildren() do if label:IsA("TextLabel") then assert(label.TextFits,label.Text)end end end
print("PASS orb pictures: one/three models, unclipped gallery/shop cameras, concise labels and native card text fit",gui.AbsoluteSize)
