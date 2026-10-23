-- Client command bar during Play: audit every place sign and all room entrances.
local p=game.Players.LocalPlayer;local map=workspace.MiningValley
local total=0
for _,board in game:GetService("CollectionService"):GetTagged("PlaceSign") do
 if board:IsDescendantOf(map) then
  local faces={}
  for _,gui in board:GetChildren() do
   if gui:IsA("SurfaceGui") then faces[gui.Face]=gui:FindFirstChild("Caption").Text end
  end
  assert(faces[Enum.NormalId.Front]==board:GetAttribute("FrontText"),board.Name.." front")
  assert(faces[Enum.NormalId.Back]==board:GetAttribute("BackText"),board.Name.." back")
  total+=1
 end
end
local rooms=0
for _,room in map.ExplorationRooms:GetChildren() do
 local board=room:FindFirstChild("Area marker");assert(board and board:GetAttribute("Directional"))
 local delta=board.Position-room:GetAttribute("Center")
 assert(math.abs(Vector2.new(delta.X,delta.Z).Magnitude-(room:GetAttribute("Index")==1 and 61 or 45))<.01,"Room sign is not at entry")
 assert(board:GetAttribute("FrontText")~=board:GetAttribute("BackText"));rooms+=1
end
assert(rooms==11)
local bar=p.PlayerGui.EnergyHUD.EnergyBar;local toast=p.PlayerGui.GameInterface.Toast
assert(toast.AbsolutePosition.Y>=bar.AbsolutePosition.Y+bar.AbsoluteSize.Y,"Feedback overlaps energy")
assert(map.MinersShop.CFrame.LookVector.X<-.3 and map.MinersShop.CFrame.LookVector.X>-.4,"Workshop angle")
print("PASS",total,"double-sided signs, 11 entrance positions, feedback clearance and workshop angle")
