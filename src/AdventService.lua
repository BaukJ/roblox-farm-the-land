local Advent=require(game.ReplicatedStorage.Mining.AdventRules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Seasons=require(script.Parent.SeasonalService)
local Profiles=require(script.Parent.ProfileStore)
local Items=require(script.Parent.BagItems)
local Clock=require(game.ReplicatedStorage.Mining.EventClock)
local Service={};local busy={};local bound={}
local function eligible(player,day,present,now)
 if not player.Parent or player:GetAttribute('ProfileReady')~=true or player:GetAttribute('Teleporting') then return nil,'Please wait a moment before opening a present.' end
 if not Seasons.Open('Christmas') then return nil,'The Christmas event is closed.' end
 local year,today=Advent.Today(now)
 if not year or today~=day then return nil,'Open this present on '..day..' December.' end
 if Advent.Claimed(player:GetAttribute('AdventYear'),player:GetAttribute('AdventClaims'),year,day) then return nil,'You have already opened this present.' end
 local map=workspace.MiningValley:FindFirstChild('Christmas valley')
 local c=player.Character;local h=c and c:FindFirstChildOfClass('Humanoid');local root=c and c:FindFirstChild('HumanoidRootPart')
 if not map or not present or present:GetAttribute('AdventDay')~=day or not present:IsDescendantOf(map) or not root or not h or h.Health<=0 or root.Anchored or h.Sit or (root.Position-present.Position).Magnitude>12 then return nil,'Move closer to the present.' end
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={workspace.MiningValley};params.RespectCanCollide=true
 if workspace:Raycast(root.Position,present.Position-root.Position,params) then return nil,'Move around the tree to reach the present.' end
 local reward=Advent.Reward(Progression.PlayerLevel(player),day)
 if reward.Coins and (player:GetAttribute('GoldCredit') or 0)+reward.Coins>1e15 then return nil,'Make room for more coins before opening this present.' end
 if reward.Spaces>0 and Rules.BagUsed(player)+reward.Spaces>Progression.Capacity(player) then return nil,'Make room in your bag for this present.' end
 return reward,nil,year
end
function Service.Claim(player,day,present,clock)
 if typeof(day)~='number' or day%1~=0 or day<1 or day>25 or busy[player] then return end
 local now=clock or Clock.Now
 local reward,message=eligible(player,day,present,now());if not reward then return message end
 busy[player]=true;local awarded=false
 Profiles.GrantReward(player,function()
  local year;reward,message,year=eligible(player,day,present,now());if not reward then return false end
  if reward.Pickaxe then Items.Pickaxe(player,reward.Pickaxe);player.OwnedPickaxes:SetAttribute(reward.Pickaxe,true)
  elseif reward.Attribute then player:SetAttribute(reward.Attribute,(player:GetAttribute(reward.Attribute) or 0)+reward.Amount)
  elseif reward.XP then player:SetAttribute('XP',math.min(1e12,(player:GetAttribute('XP') or 0)+reward.XP));player:SetAttribute('Level',Progression.PlayerLevel(player))
  elseif reward.Coins then player:SetAttribute('GoldCredit',(player:GetAttribute('GoldCredit') or 0)+reward.Coins);require(script.Parent.CommerceService).RedeemGold(player) end
  local mask=Advent.Mark(player:GetAttribute('AdventYear'),player:GetAttribute('AdventClaims') or 0,year,day)
  player:SetAttribute('AdventYear',year);player:SetAttribute('AdventClaims',mask);awarded=true
  return true
 end)
 busy[player]=nil
 if awarded then
  if reward.Pickaxe then require(script.Parent.ShopService).Give(player) end
  require(script.Parent.DrinkTools).Sync(player)
  return 'Your present: '..reward.Text..'.',{Day=day,Text=reward.Text,Kind=reward.Kind}
 end
 return message or 'Try opening this present again in a moment.'
end
function Service.Bind(map)
 for _,present in map:GetDescendants() do
  local day=present:IsA('BasePart') and present:GetAttribute('AdventDay')
  local prompt=day and present:FindFirstChildOfClass('ProximityPrompt')
  if prompt and not bound[prompt] then
   bound[prompt]=true;prompt.Enabled=true;prompt.Triggered:Connect(function(player)
    local text,reward=Service.Claim(player,day,present)
    if text and player.Parent then game.ReplicatedStorage.Mining.Feedback:FireClient(player,text,reward and 'AdventGift' or nil,reward) end
   end)
  end
 end
end
return Service
