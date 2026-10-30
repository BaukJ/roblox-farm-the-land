local Players=game:GetService("Players")
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Crown=require(game.ReplicatedStorage.Mining.CrownIcon)
local function watch(player)
 local function update()
  local head=player.Character and player.Character:FindFirstChild("Head")
  local board=head and head:FindFirstChild("PlayerLevel")
  if board then
   board.Enabled=player:GetAttribute("ProfileReady")==true
   board.Level.Text="Level "..Progression.PlayerLevel(player)
   local rank=player:GetAttribute("WealthCrown") or 0
   if board:GetAttribute("CrownRank")~=rank then
    board:SetAttribute("CrownRank",rank)
    local old=board.CrownHolder:FindFirstChild("Crown");if old then old:Destroy() end
    board.CrownHolder.Visible=rank>=1 and rank<=3
    if board.CrownHolder.Visible then Crown.Create(board.CrownHolder,rank) end
   end
  end
 end
 local function characterAdded(character)
  local function attach(head)
  if not head or character~=player.Character then return end
  local previous=head:FindFirstChild("PlayerLevel");if previous then previous:Destroy() end
  local board=Instance.new("BillboardGui");board.Name="PlayerLevel";board.Size=UDim2.fromOffset(130,62)
  board.StudsOffsetWorldSpace=Vector3.new(0,3.3,0);board.MaxDistance=60;board.AlwaysOnTop=true;board.Parent=head
  local label=Instance.new("TextLabel");label.Name="Level";label.Size=UDim2.new(1,0,0,26);label.Position=UDim2.fromOffset(0,36);label.BackgroundTransparency=1
  label.Font=Enum.Font.GothamBold;label.TextSize=15;label.TextColor3=Color3.fromRGB(255,224,144);label.TextStrokeTransparency=.25;label.Parent=board
  local holder=Instance.new("Frame");holder.Name="CrownHolder";holder.Size=UDim2.fromOffset(36,34);holder.Position=UDim2.new(.5,-18,0,0);holder.BackgroundTransparency=1;holder.Parent=board
  update()
  end
  -- Avatar appearance loading can replace the initial head after spawning.
  character.ChildAdded:Connect(function(child) if child.Name=="Head" then attach(child) end end)
  attach(character:FindFirstChild("Head"))
 end
 player.CharacterAdded:Connect(characterAdded)
 player:GetAttributeChangedSignal("XP"):Connect(update)
 player:GetAttributeChangedSignal("WealthCrown"):Connect(update)
 player:GetAttributeChangedSignal("ProfileReady"):Connect(update)
 if player.Character then task.spawn(characterAdded,player.Character) end
end
Players.PlayerAdded:Connect(watch)
for _,player in Players:GetPlayers() do watch(player) end
