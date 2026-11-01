-- Server pickup receipt, shown after other menus finish. It never requests or grants loot.
local player=game.Players.LocalPlayer
local remotes=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(remotes.UI)
local Config=require(remotes.Config)
local Rules=require(remotes.Rules)
local Input=game:GetService("UserInputService")
local gui=Instance.new("ScreenGui");gui.Name="LostBagReceipt";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=85;gui.Parent=player:WaitForChild("PlayerGui")
local shade=Instance.new("Frame");shade.Name="Backdrop";shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.fromRGB(16,12,8);shade.BackgroundTransparency=.32;shade.Visible=false;shade.Active=true;shade.Parent=gui
local card=Instance.new("Frame");card.Name="LootCard";card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5);card.BackgroundColor3=Color3.fromRGB(53,40,30);card.BorderSizePixel=0;card.Parent=shade
Instance.new("UICorner",card).CornerRadius=UDim.new(0,14)
local edge=Instance.new("UIStroke");edge.Color=Color3.fromRGB(190,148,78);edge.Thickness=2;edge.Parent=card
local emblem=UI.Preview(card,"GoldChest");emblem.Size=UDim2.fromOffset(76,74);emblem.Position=UDim2.fromOffset(10,8);emblem.CurrentCamera.FieldOfView=32
local heading=UI.Text(card,"RECOVERED TREASURE",UDim2.new(1,-106,0,25),UDim2.fromOffset(92,12),14);heading.TextColor3=UI.Colors.Gold;heading.Font=Enum.Font.GothamBold;heading.TextXAlignment=Enum.TextXAlignment.Left
local owner=UI.Text(card,"",UDim2.new(1,-106,0,46),UDim2.fromOffset(92,36),20);owner.Name="Owner";owner.Font=Enum.Font.GothamBold;owner.TextXAlignment=Enum.TextXAlignment.Left
local scroll=UI.Scroll(card,UDim2.new(1,-28,1,-154),UDim2.fromOffset(14,92));scroll.Name="LootList";scroll.ScrollBarImageColor3=UI.Colors.Gold
local remainingNote=UI.Text(card,"",UDim2.new(1,-40,0,48),UDim2.new(0,20,1,-108),14);remainingNote.Name="RemainingCount";remainingNote.TextWrapped=true;remainingNote.TextColor3=Color3.fromRGB(239,207,154);remainingNote.Visible=false
local queue={};local active=false
local function close() shade.Visible=false;if active then active=false;player:SetAttribute("LocalGiftActive",false) end end
UI.DismissOutside(card,close)
local done=UI.Button(card,"Pack it away",UDim2.new(1,-28,0,40),UDim2.new(0,14,1,-52),close);done.Name="CloseReceipt";done.BackgroundColor3=Color3.fromRGB(155,113,54)
local function section(title,rows)
 if #rows==0 then return end
 local headingRow=UI.Row(scroll,28);headingRow.BackgroundTransparency=1
 local text=UI.Text(headingRow,title,UDim2.fromScale(1,1),nil,14);text.Font=Enum.Font.GothamBold;text.TextXAlignment=Enum.TextXAlignment.Left;text.TextColor3=Color3.fromRGB(239,207,154)
 for _,entry in rows do
  local row=UI.Row(scroll,60);row.BackgroundColor3=Color3.fromRGB(72,56,41)
  local color=entry.Icon=="Pickaxe" and Config.Pickaxes[entry.Type].Color or entry.Icon=="Ore" and Config.Ores[entry.Type].Color or nil
  local picture=entry.Icon=="Miner" and require(remotes.MinerPreview).Thumbnail(row,Rules.Build(entry.Build)) or UI.Preview(row,entry.Icon,color,entry.Type)
  picture.Size=UDim2.fromOffset(64,54);picture.Position=UDim2.fromOffset(2,3)
  if entry.Icon~="Miner" then picture.CurrentCamera.FieldOfView=35 end
  local label=UI.Text(row,entry.Name.." ×"..entry.Count,UDim2.new(1,-78,1,0),UDim2.fromOffset(72,0),15);label.TextXAlignment=Enum.TextXAlignment.Left
 end
end
local function blocked()
 if not player:GetAttribute("ProfileReady") or player:GetAttribute("Teleporting") then return true end
 local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid");if not h or h.Health<=0 then return true end
 for _,key in {"LocalShopActive","LocalMerchantActive","LocalDailyActive","LocalGiftActive","LocalLevelActive","LocalTutorialActive","LocalSettingsActive","LocalDebugEnabled"} do if player:GetAttribute(key) then return true end end
 return false
end
remotes.Feedback.OnClientEvent:Connect(function(_,cue,payload)
 if cue=="ChestPickup" and typeof(payload)=="table" and payload.Kind=="LostBag" then table.insert(queue,payload) end
end)
local elapsed=0
game:GetService("RunService").Heartbeat:Connect(function(dt)
 elapsed+=dt;if elapsed<.1 then return end;elapsed=0
 if not active and #queue>0 and not blocked() then
  local payload=table.remove(queue,1);UI.Clear(scroll);scroll.CanvasPosition=Vector2.zero
  owner.Text=payload.Owner.."'s lost bag"
  section("You collected",payload.Collected)
  remainingNote.Visible=(payload.RemainingCount or 0)>0
  remainingNote.Text=(payload.RemainingCount or 0).." items left in chest"..(payload.SpaceLimited and " as you don't have enough space." or ". Gain a few levels to collect them.")
  scroll.Size=UDim2.new(1,-28,1,remainingNote.Visible and -210 or -154)
  active=true;player:SetAttribute("LocalGiftActive",true);shade.Visible=true
 end
 if active and not player:GetAttribute("ProfileReady") then close() end
end)
Input.InputBegan:Connect(function(input) if active and input.KeyCode==Enum.KeyCode.Escape then close() end end)
player.CharacterRemoving:Connect(function() close();table.clear(queue) end)
UI.Responsive(gui,function(_,size)card.Size=UDim2.fromOffset(math.min(520,size.X-24),math.min(520,size.Y-28))end)
