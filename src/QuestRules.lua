local Config=require(script.Parent.Config)
local Quests={}
local kinds={Mine=true,Ore=true,Send=true,Rest=true,Sell=true,Deposit=true,Play=true}
local function integer(n,max) return typeof(n)=="number" and n==n and n>=0 and n<=max and n%1==0 end
function Quests.Ores(level)
 local strength=2
 for _,pick in Config.Pickaxes do if pick.RequiredLevel<=level then strength=math.max(strength,pick.Strength) end end
 local out={};for _,id in Config.OreOrder do if Config.Ores[id].Strength<=strength then table.insert(out,id) end end
 return out
end
function Quests.Generate(userId,day,level)
 level=math.clamp(math.floor(level),1,100)
 local seed=((userId%2147483646)+day*7919)%2147483646+1
 local function random(a,b) seed=seed*48271%2147483647;return a+seed%(b-a+1) end
 local ores=Quests.Ores(level);local best=Config.Ores[ores[#ores]].Value;local base=math.max(10,math.ceil(best*5))
 local state={Day=day,Level=level,Chest=false,Rows={}}
 local function add(kind,target,ore)
  local value=ore and Config.Ores[ore].Value or best
  local factor=kind=="Send" and 2 or kind=="Ore" and .6 or kind=="Mine" and .35 or .2
  local reward=kind=="Rest" and base*3 or kind=="Play" and base*4 or math.ceil(base+target*value*factor)
  table.insert(state.Rows,{Kind=kind,Ore=ore or "-",Target=target,Reward=reward,Progress=0,Claimed=false})
 end
 add("Mine",random(10,20));add("Mine",random(40,70))
 add("Ore",random(12,25),ores[random(1,#ores)]);add("Ore",random(30,50),ores[random(1,#ores)])
 add("Send",random(5,10),ores[random(1,#ores)]);add("Send",random(12,20),ores[random(1,#ores)])
 add("Rest",1);add("Sell",random(10,25));add("Deposit",random(15,35));add("Play",random(5,10)*60)
 -- Mix the list while keeping two distinct sizes of mining and delivery goals.
 for i=#state.Rows,2,-1 do local j=random(1,i);state.Rows[i],state.Rows[j]=state.Rows[j],state.Rows[i] end
 return state
end
function Quests.Encode(state)
 local rows={}
 for _,q in state.Rows do table.insert(rows,table.concat({q.Kind,q.Ore,q.Target,q.Reward,q.Progress,q.Claimed and 1 or 0},",")) end
 return table.concat({state.Day,state.Level,state.Chest and 1 or 0,table.concat(rows,";")},"|")
end
function Quests.Decode(encoded)
 if typeof(encoded)~="string" or #encoded>4096 then return end
 local fields=string.split(encoded,"|");if #fields~=4 then return end
 local day,level=tonumber(fields[1]),tonumber(fields[2])
 if not integer(day,1e7) or not integer(level,100) or level<1 or (fields[3]~="0" and fields[3]~="1") then return end
 local allowed={};for _,ore in Quests.Ores(level) do allowed[ore]=true end
 local state={Day=day,Level=level,Chest=fields[3]=="1",Rows={}}
 for _,row in string.split(fields[4],";") do
  local f=string.split(row,",");local target,reward,progress=tonumber(f[3]),tonumber(f[4]),tonumber(f[5])
  if #f~=6 or not kinds[f[1]] or not integer(target,10000) or target<1 or not integer(reward,1e12) or reward<1 or not integer(progress,target) or (f[6]~="0" and f[6]~="1") then return end
  if (f[1]=="Ore" or f[1]=="Send") and not allowed[f[2]] or f[1]~="Ore" and f[1]~="Send" and f[2]~="-" then return end
  if f[1]=="Rest" and target~=1 then return end
  table.insert(state.Rows,{Kind=f[1],Ore=f[2],Target=target,Reward=reward,Progress=progress,Claimed=f[6]=="1"})
 end
 if #state.Rows~=10 then return end
 if state.Chest and Quests.Claimed(state)~=10 then return end
 return state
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
  if not q.Claimed and (q.Kind==kind or kind=="Mine" and q.Kind=="Ore" and q.Ore==ore) then
   local nextProgress=math.min(q.Target,q.Progress+amount)
   if nextProgress~=q.Progress then q.Progress=nextProgress;changed=true end
  end
 end
 return changed
end
function Quests.Description(q)
 if q.Kind=="Rest" then return "Rest on a bench until your energy is full" end
 if q.Kind=="Play" then return "Spend "..math.floor(q.Target/60).." minutes in the valley" end
 if q.Kind=="Send" then return "Send "..q.Target.." "..q.Ore.." from your warehouse" end
 if q.Kind=="Ore" then return "Mine "..q.Target.." "..q.Ore end
 if q.Kind=="Sell" then return "Sell "..q.Target.." ores" end
 if q.Kind=="Deposit" then return "Deposit "..q.Target.." ores in your warehouse" end
 return "Mine "..q.Target.." ores"
end
return Quests
