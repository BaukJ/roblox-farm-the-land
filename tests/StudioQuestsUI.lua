-- CLIENT cosmetic preview only. Open/close the journal; do not click reward claims.
-- _G.QuestPreview.Set('Chest') previews the unlocked chest. Stop discards everything.
assert(game:GetService('RunService'):IsStudio())
local p=game.Players.LocalPlayer
local rules=require(game.ReplicatedStorage.Mining.QuestRules)
local encoded
_G.QuestPreview={}
function _G.QuestPreview.Set(mode)
 local state=rules.Generate(42,math.floor(os.time()/86400),8)
 table.sort(state.Rows,function(a,b)
  local function order(q)return q.Kind=='Send' and 0 or q.Kind=='Rest' and 1 or 2 end
  return order(a)<order(b)
 end)
 for i,q in state.Rows do
  if mode=='Chest' or mode=='Claimed' then q.Claimed=true;q.Progress=q.Target
  elseif i>=4 and i<=6 then q.Progress=q.Target end
 end
 state.Chest=mode=='Claimed';encoded=rules.Encode(state)
 if mode=='Types' then
  state.Level=100
  state.Rows[1]={Kind='Pickaxe',Ore='Polycrystallinediamond',Target=1,Reward=2500,Progress=0,Claimed=false}
  state.Rows[2]={Kind='Temple',Ore='-',Target=1,Reward=500,Progress=0,Claimed=false}
  state.Rows[3]={Kind='Walk',Ore='-',Target=300,Reward=120,Progress=150,Claimed=false}
  state.Rows[4]={Kind='Collect',Ore='-',Target=25,Reward=300,Progress=4,Claimed=false}
  state.Rows[5]={Kind='Torch',Ore='-',Target=1,Reward=200,Progress=0,Claimed=false}
  state.Rows[6]={Kind='Bread',Ore='-',Target=1,Reward=80,Progress=0,Claimed=false}
  encoded=rules.Encode(state);assert(rules.Decode(encoded))
 end
 if mode=='Visits' then
  state.Level=100
  local definitions={{'Play',900,120,0},{'Play',1800,280,900},{'Play',3600,640,1800},{'Bread',5,150,2},{'Pedlar',1,100,0},{'Bread',1,30,0}}
  for i,d in definitions do state.Rows[i]={Kind=d[1],Ore='-',Target=d[2],Reward=d[3],Progress=d[4],Claimed=false} end
  encoded=rules.Encode(state);assert(rules.Decode(encoded))
 end
end
_G.QuestPreview.Set('Ready')
_G.QuestPreview.Connection=game:GetService('RunService').RenderStepped:Connect(function()
 p:SetAttribute('DailyQuests',encoded)
 p:SetAttribute('TutorialSeenStep',3);p:SetAttribute('DailyTipSeen',true);p:SetAttribute('EnergyTipSeen',true)
end)
function _G.QuestPreview.Check()
 local gui=p.PlayerGui.DailyQuests;local card=gui.Backdrop.QuestCard
 for _,v in card:GetDescendants() do if v:IsA('TextLabel') or v:IsA('TextButton') then assert(v.TextFits,v:GetFullName()..' clips') end end
 local origin=gui.AbsolutePosition
 assert(card.AbsolutePosition.X>=origin.X and card.AbsolutePosition.Y>=origin.Y)
 assert(card.AbsolutePosition.X+card.AbsoluteSize.X<=origin.X+gui.AbsoluteSize.X+1 and card.AbsolutePosition.Y+card.AbsoluteSize.Y<=origin.Y+gui.AbsoluteSize.Y+1)
 local layout=require(game.ReplicatedStorage.Mining.UI).HUDLayout(gui.AbsoluteSize)
 local energyX=origin.X+gui.AbsoluteSize.X*layout.EnergyPosition.X.Scale+layout.EnergyPosition.X.Offset
 assert(gui.OpenQuests.AbsolutePosition.X+gui.OpenQuests.AbsoluteSize.X<energyX)
 assert(not p.PlayerGui.DailyRewards.Backdrop.Visible,'Daily gift must not overlap quests')
 print('PASS quest UI text, panel bounds, energy separation and modal isolation')
end
print('Quest cosmetic preview ready; no real inventory, gold, XP or claims changed')
