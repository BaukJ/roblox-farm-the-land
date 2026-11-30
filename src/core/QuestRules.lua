local Config=require(script.Parent.Config)
local Quests={ChestGems=100}
local kinds={Plant=true,Harvest=true,BuySeed=true,BuyPlot=true,Mine=true,Ore=true,Send=true,Rest=true,Sell=true,Deposit=true,Play=true,Walk=true,Temple=true,Pickaxe=true,Bread=true,Torch=true,Collect=true,Pedlar=true}
local visitTimes={900,1800,3600}
local visitPrizes={[900]=12,[1800]=28,[3600]=64}
local function integer(n,max) return typeof(n)=="number" and n==n and n>=0 and n<=max and n%1==0 end
local function requiredLevel(definition,legacy)
 return legacy and definition.LegacyRequiredLevel or definition.RequiredLevel
end
function Quests.Ores(level,legacy)
 local strength=2
 for _,id in Config.PickaxeOrder do local pick=Config.Pickaxes[id];if requiredLevel(pick,legacy)<=level then strength=math.max(strength,pick.Strength) end end
 local out={}
 for _,id in Config.OreOrder do
  local ore=Config.Ores[id]
  if ore.Strength<=strength and requiredLevel(ore,legacy)<=level then table.insert(out,id) end
 end
 return out
end
function Quests.Generate(userId,day,level,options)
 options=options or {}
 level=math.clamp(math.floor(level),1,Config.MaxPlayerLevel)
 local seed=((userId%2147483646)+day*7919)%2147483646+1
 local function random(a,b) seed=seed*48271%2147483647;return a+seed%(b-a+1) end
 if Config.Features.Crops then
  local state={Day=day,Level=1,Chest=false,Rows={},Farm=true}
  for _,item in {
   {"Plant",random(6,10)},{"Plant",random(20,32)},{"Harvest",random(6,10)},
   {"Harvest",random(16,24)},{"Sell",random(12,24)},{"BuyPlot",random(2,4)},
   {"BuySeed",random(5,10)},{"Walk",random(400,900)},{"Rest",1},{"Play",900},
  } do
   table.insert(state.Rows,{Kind=item[1],Ore="-",Target=item[2],Reward=math.max(15,item[1]=="Play" and 175 or item[2]*2),Progress=0,Claimed=false})
  end
  return state
 end
 local ores=Quests.Ores(level);local best=Config.Ores[ores[#ores]].Value;local base=math.max(10,math.ceil(best*5))
 local state={Day=day,Level=level,Chest=false,Rows={}};local candidates={}
 local function add(kind,target,ore)
  local value=ore and Config.Ores[ore] and Config.Ores[ore].Value or best
  local factor=kind=="Send" and 2 or kind=="Ore" and .6 or kind=="Mine" and .35 or .2
  local reward=kind=="Rest" and base*3 or kind=="Play" and base*visitPrizes[target] or math.ceil(base+target*value*factor)
  if kind=="Walk" then reward=math.ceil(base+target*.05)
  elseif kind=="Pickaxe" then reward=math.ceil(base+Config.Pickaxes[ore].Price*.05)
  elseif kind=="Temple" then reward=math.ceil(base*3+(options.TemplePrice or 0)*.05)
  elseif kind=="Bread" then reward=target*(base*2+math.ceil(Config.Bread.Price*.5))
  elseif kind=="Pedlar" then reward=base*3
  elseif kind=="Torch" then reward=base*4+math.ceil(Config.Torch.Price*.1) end
  table.insert(candidates,{Kind=kind,Ore=ore or "-",Target=target,Reward=reward,Progress=0,Claimed=false})
 end
 -- One candidate per type before filling any low-level gaps with larger ore goals.
 add("Mine",random(10,30));add("Ore",random(12,35),ores[random(1,#ores)])
 add("Send",random(5,20),ores[random(1,#ores)])
 add("Rest",1);add("Sell",random(10,25));add("Deposit",random(15,35));add("Play",visitTimes[random(1,#visitTimes)])
 local picks={};for _,id in Config.PickaxeOrder do if Config.Pickaxes[id].RequiredLevel<=level then table.insert(picks,id) end end
 add("Pickaxe",1,picks[random(1,#picks)])
 if options.CanTemple and level>=2 then add("Temple",1) end
 if level>=Config.Bread.RequiredLevel then add("Bread",random(1,5));add("Pedlar",1) end
 if table.find(ores,"Coal") then add("Torch",1) end
 if level>=Config.MinersLevel and options.HasMiner then add("Collect",random(10,30)) end
 -- Walking appears every day; the other nine rotate through eligible activities.
 local steps=random(100,400)
 state.Rows[1]={Kind="Walk",Ore="-",Target=steps*4,Reward=math.ceil(base+steps*.05),Progress=0,Claimed=false}
 for i=#candidates,2,-1 do local j=random(1,i);candidates[i],candidates[j]=candidates[j],candidates[i] end
 for i=1,math.min(9,#candidates) do table.insert(state.Rows,candidates[i]) end
 while #state.Rows<10 do
  local previous=#candidates;add("Mine",random(45,75));table.insert(state.Rows,candidates[previous+1])
 end
 for i=#state.Rows,2,-1 do local j=random(1,i);state.Rows[i],state.Rows[j]=state.Rows[j],state.Rows[i] end
 return state
end
function Quests.Encode(state)
 local rows={}
 for _,q in state.Rows do table.insert(rows,table.concat({q.Kind,q.Ore,q.Target,q.Reward,q.Progress,q.Claimed and 1 or 0},",")) end
 local encoded=table.concat({state.Day,state.Level,state.Chest and 1 or 0,table.concat(rows,";")},"|")
 return state.Legacy and encoded or encoded..(state.Farm and "|Farm" or "|2")
end
function Quests.Decode(encoded)
 if typeof(encoded)~="string" or #encoded>4096 then return end
 local fields=string.split(encoded,"|")
 local legacy=#fields==4
 local farm=fields[5]=="Farm"
 if farm~=(Config.Features.Crops==true) then return end
 if not legacy and (#fields~=5 or fields[5]~="2" and not farm) then return end
 local day,level=tonumber(fields[1]),tonumber(fields[2])
 if not integer(day,1e7) or not integer(level,legacy and 100 or Config.MaxPlayerLevel) or level<1 or (fields[3]~="0" and fields[3]~="1") then return end
 local allowed={};for _,ore in Quests.Ores(level,legacy) do allowed[ore]=true end
 local state={Day=day,Level=level,Chest=fields[3]=="1",Rows={},Legacy=legacy,Farm=farm}
 for _,row in string.split(fields[4],";") do
  local f=string.split(row,",");local target,reward,progress=tonumber(f[3]),tonumber(f[4]),tonumber(f[5])
  if #f~=6 or not kinds[f[1]] or not integer(target,10000) or target<1 or not integer(reward,1e12) or reward<1 or not integer(progress,target) or (f[6]~="0" and f[6]~="1") then return end
  if f[1]=="Ore" or f[1]=="Send" then if not allowed[f[2]] then return end
  elseif f[1]=="Pickaxe" then local pick=Config.Pickaxes[f[2]];if not pick or requiredLevel(pick,legacy)>level then return end
  elseif f[2]~="-" then return end
  if (f[1]=="Rest" or f[1]=="Temple" or f[1]=="Pickaxe" or f[1]=="Torch" or f[1]=="Pedlar") and target~=1 then return end
  if f[1]=="BuyPlot" and not farm then return end
  if f[1]=="Bread" and target>5 then return end
  if (f[1]=="Bread" or f[1]=="Pedlar") and level<Config.Bread.RequiredLevel or f[1]=="Torch" and not allowed.Coal or f[1]=="Collect" and level<Config.MinersLevel or f[1]=="Temple" and level<2 then return end
  table.insert(state.Rows,{Kind=f[1],Ore=f[2],Target=target,Reward=reward,Progress=progress,Claimed=f[6]=="1"})
 end
 if #state.Rows~=10 then return end
 if state.Chest and Quests.Claimed(state)~=10 then return end
 return state
end
function Quests.RewardGems(quest)
 -- Stored reward scores also cover journals generated before gem payouts.
 return math.clamp(1+math.floor(2*math.log(quest.Reward/10,2)),1,25)
end
function Quests.Claimed(state)
 local n=0;for _,q in state.Rows do if q.Claimed then n+=1 end end;return n
end
function Quests.Progress(q,warehouse)
 if q.Kind=="Send" then return math.min(q.Target,warehouse and warehouse[q.Ore] and warehouse[q.Ore].Value or 0) end
 return q.Progress
end
function Quests.Advance(state,kind,ore,amount)
 local changed=false
 for _,q in state.Rows do
  if not q.Claimed and (q.Kind==kind and (kind~="Pickaxe" or q.Ore==ore) or kind=="Mine" and q.Kind=="Ore" and q.Ore==ore) then
   local nextProgress=math.min(q.Target,q.Progress+amount)
   if nextProgress~=q.Progress then q.Progress=nextProgress;changed=true end
  end
 end
 return changed
end
-- Synchronous so a paid receipt saves this progress with the item and receipt marker.
function Quests.PedlarPurchase(player,now)
 if not player:GetAttribute("ProfileReady") then return end
 local state=Quests.Decode(player:GetAttribute("DailyQuests"))
 if state and state.Day==math.floor((now or os.time())/86400) and Quests.Advance(state,"Pedlar",nil,1) then
  player:SetAttribute("DailyQuests",Quests.Encode(state))
 end
end
function Quests.Description(q)
 if q.Kind=="Plant" then return "Plant "..q.Target.." crops" end
 if q.Kind=="Harvest" then return "Harvest "..q.Target.." times" end
 if q.Kind=="BuyPlot" then return "Purchase "..q.Target..(q.Target==1 and " tile" or " tiles") end
 if q.Kind=="BuySeed" then return "Buy "..q.Target.." seeds, bushes or saplings" end
 if Config.Features.Crops and q.Kind=="Sell" then return "Sell "..q.Target.." crops" end
 if Config.Features.Crops and q.Kind=="Play" then return "Spend "..math.floor(q.Target/60).." minutes on the farm" end
 if q.Kind=="Walk" then return "Walk "..q.Target.." steps" end
 if q.Kind=="Temple" then return "Buy an upgrade at the temple" end
 if q.Kind=="Pickaxe" then return "Buy a new "..Config.Pickaxes[q.Ore].Name.." pickaxe" end
 if q.Kind=="Bread" then return "Eat "..q.Target..(q.Target==1 and " loaf" or " loaves").." of bread" end
 if q.Kind=="Pedlar" then return "Buy anything from the pedlar" end
 if q.Kind=="Torch" then return "Place a torch" end
 if q.Kind=="Collect" then return "Collect "..q.Target.." ores from your miners" end
 if q.Kind=="Rest" then return not Config.Features.Energy and "Sit on a bench" or "Rest on a bench until your energy is full" end
 if q.Kind=="Play" then return q.Target==3600 and "Spend 1 hour in the valley" or "Spend "..math.floor(q.Target/60).." minutes in the valley" end
 if q.Kind=="Send" then return "Send "..q.Target.." "..q.Ore.." from your warehouse" end
 if q.Kind=="Ore" then return "Mine "..q.Target.." "..q.Ore end
 if q.Kind=="Sell" then return "Sell "..q.Target.." ores" end
 if q.Kind=="Deposit" then return "Deposit "..q.Target.." ores in your warehouse" end
 return "Mine "..q.Target.." ores"
end
return Quests
