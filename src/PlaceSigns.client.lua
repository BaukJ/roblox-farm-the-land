-- Fade each player's nearby place labels without changing other players' view.
local Tags=game:GetService("CollectionService")
local player=game.Players.LocalPlayer
local signs={}
local function add(board)
 if not board:IsA("BasePart") or signs[board] or board:GetAttribute("FadeOnApproach")~=true then return end
 local texts={}
 local function capture(v) if v:IsA("TextLabel") then texts[v]={Text=v.TextTransparency,Stroke=v.TextStrokeTransparency} end end
 for _,v in board:GetDescendants() do capture(v) end
 signs[board]={Alpha=0,Local=board.LocalTransparencyModifier,Texts=texts,Connection=board.DescendantAdded:Connect(capture)}
end
for _,board in Tags:GetTagged("PlaceSign") do add(board) end
Tags:GetInstanceAddedSignal("PlaceSign"):Connect(add)
Tags:GetInstanceRemovedSignal("PlaceSign"):Connect(function(board)
 local state=signs[board];if not state then return end
 if board.Parent then board.LocalTransparencyModifier=state.Local end
 for label,original in pairs(state.Texts) do if label.Parent then label.TextTransparency=original.Text;label.TextStrokeTransparency=original.Stroke end end
 state.Connection:Disconnect();signs[board]=nil
end)
game:GetService("RunService").RenderStepped:Connect(function(dt)
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 for board,state in pairs(signs) do
  if not board.Parent then state.Connection:Disconnect();signs[board]=nil;continue end
  -- Distance to the board's footprint also handles wide signs over paths.
  local target=0
  local progress=player:FindFirstChild("Shortcuts")
  local cleared=board.Name=="PassSign" and progress and progress:GetAttribute(board.Parent.Name)==true
  if cleared then target=1 elseif root then
   local p=board.CFrame:PointToObjectSpace(root.Position);local half=board.Size/2
   local distance=Vector2.new(math.max(0,math.abs(p.X)-half.X),math.max(0,math.abs(p.Z)-half.Z)).Magnitude
   target=math.clamp((22-distance)/14,0,1)
  end
  state.Alpha+=(target-state.Alpha)*math.min(1,dt*16)
  if math.abs(state.Alpha-target)<.005 then state.Alpha=target end
  local alpha=state.Alpha
  board.LocalTransparencyModifier=state.Local+(1-state.Local)*alpha
  for label,original in pairs(state.Texts) do
   if label.Parent then label.TextTransparency=original.Text+(1-original.Text)*alpha;label.TextStrokeTransparency=original.Stroke+(1-original.Stroke)*alpha end
  end
 end
end)
