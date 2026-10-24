local BagModel=require(game.ReplicatedStorage.Mining.BagModel)
local Config=require(game.ReplicatedStorage.Mining.Config)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Bags={}
function Bags.Update(player)
 local character=player.Character; if not character then return end
 local torso=character:FindFirstChild("LowerTorso") or character:FindFirstChild("Torso")
 if not torso then return end
 local old=character:FindFirstChild("HipBags"); if old then old:Destroy() end
 local folder=Instance.new("Folder"); folder.Name="HipBags"; folder.Parent=character
 local function attach(name,side,level)
  local bag=BagModel.Create(level); bag.Name=name; bag.Parent=folder
  bag:SetAttribute("Capacity",Config.Capacity+15*level)
  local offset=Vector3.new(side*(torso.Size.X/2+.36+level*.018),-torso.Size.Y*.38,0)
  bag:PivotTo(torso.CFrame*CFrame.new(offset))
  for _,p in ipairs(bag:GetDescendants()) do if p:IsA("BasePart") then
   p.Anchored=false
   local weld=Instance.new("WeldConstraint"); weld.Part0=torso; weld.Part1=p; weld.Parent=p
  end end
 end
 attach("RightBag",1,math.clamp(player:GetAttribute("BagCapacity") or 0,0,10))
 local level=Progression.SecondBagStage(player)
 if level>=0 then attach("LeftBag",-1,math.clamp(level,0,10)) end
end
function Bags.Bind(player)
 player:GetAttributeChangedSignal("BagCapacity"):Connect(function() Bags.Update(player) end)
 player:GetAttributeChangedSignal("SecondBagLevel"):Connect(function() Bags.Update(player) end)
 player:GetAttributeChangedSignal("SecondPouchOwned"):Connect(function() Bags.Update(player) end)
 player:GetAttributeChangedSignal("SecondPouchRank"):Connect(function() Bags.Update(player) end)
 player.CharacterAppearanceLoaded:Connect(function() Bags.Update(player) end)
end
return Bags
