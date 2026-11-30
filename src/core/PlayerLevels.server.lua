local Players=game:GetService("Players")
local Config=require(game.ReplicatedStorage.Mining.Config)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Crown=require(script.Parent.CrownModel)
local function watch(player)
 local function update()
  local head=player.Character and player.Character:FindFirstChild("Head")
  local board=head and head:FindFirstChild("PlayerLevel")
  if board then
   board.Enabled=player:GetAttribute("ProfileReady")==true
   if Config.Features.RebirthRanks then
    local rebirths=player:GetAttribute("Rebirths") or 0
    board.Level.Text=rebirths..(rebirths==1 and " Rebirth" or " Rebirths")
   else
    board.Level.Text="Level "..Progression.PlayerLevel(player)
   end
   local rank=player:GetAttribute("ProfileReady")==true and (player:GetAttribute("WealthCrown") or 0) or 0
   local old=head:FindFirstChild("WealthCrown3D")
   if old and old:GetAttribute("Rank")~=rank then old:Destroy();old=nil end
   if not old and rank>=1 and rank<=3 then Crown.Create(head,rank) end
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
  update()
  end
  -- Avatar appearance loading can replace the initial head after spawning.
  character.ChildAdded:Connect(function(child) if child.Name=="Head" then attach(child) end end)
  attach(character:FindFirstChild("Head"))
 end
 player.CharacterAdded:Connect(characterAdded)
 player:GetAttributeChangedSignal(Config.Features.RebirthRanks and "Rebirths" or "XP"):Connect(update)
 player:GetAttributeChangedSignal("WealthCrown"):Connect(update)
 player:GetAttributeChangedSignal("ProfileReady"):Connect(update)
 if player.Character then task.spawn(characterAdded,player.Character) end
end
Players.PlayerAdded:Connect(watch)
for _,player in Players:GetPlayers() do watch(player) end
