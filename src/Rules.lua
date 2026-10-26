local Config=require(script.Parent.Config)
local Rules={}
function Rules.Integer(n,max)
 return typeof(n)=="number" and n==n and n>=0 and n%1==0 and n<=(max or 1e12)
end
function Rules.Yield(strength,ore)
 local definition=Config.Ores[ore]
 return definition and math.max(0,math.floor(strength/definition.Strength)) or 0
end
function Rules.Count(folder)
 local total=0
 if folder then for _,v in ipairs(folder:GetChildren()) do if v:IsA("IntValue") then total+=v.Value end end end
 return total
end
function Rules.BagUsed(player)
 local picks=player:FindFirstChild("Pickaxes"); local miners=player:FindFirstChild("Miners")
 return Rules.Count(player:FindFirstChild("Inventory"))+(picks and #picks:GetChildren() or 0)+(miners and #miners:GetChildren() or 0)+(player:GetAttribute("EnergyDrinks") or 0)+(player:GetAttribute("Bread") or 0)+(player:GetAttribute("TeleportCrystals") or 0)
end
function Rules.Build(key)
 if typeof(key)~="string" or #key>40 then return end
 local h,e,b,f=key:match("^(H%d+)|(E%d+)|(B%d+)|(F%d+)$")
 if not h then h,e,b=key:match("^(H%d+)|(E%d+)|(B%d+)$"); f="F1" end
 if not h or not Config.Heads[h] or not Config.Engines[e] or not Config.Baskets[b] or not Config.Frames[f] then return end
 return {Head=h,Engine=e,Basket=b,Frame=f,Key=key}
end
function Rules.Quote(key)
 local build=Rules.Build(key)
 if not build then return end
 local quote={Cash=0,Ores={},RequiredLevel=Config.MinersLevel}
 for _,component in ipairs({Config.Heads[build.Head],Config.Engines[build.Engine],Config.Baskets[build.Basket],Config.Frames[build.Frame]}) do
  quote.RequiredLevel=math.max(quote.RequiredLevel,component.RequiredLevel or 1)
  quote.Cash+=component.Price
  for ore,n in pairs(component.Costs) do quote.Ores[ore]=(quote.Ores[ore] or 0)+n end
 end
 return quote
end
function Rules.EditQuote(oldKey,newKey)
 local old,new=Rules.Build(oldKey),Rules.Build(newKey);if not old or not new then return end
 local quote={Cash=0,Ores={},RequiredLevel=Config.MinersLevel};local changed=false
 for kind,definitions in pairs({Head=Config.Heads,Engine=Config.Engines,Basket=Config.Baskets,Frame=Config.Frames}) do
  quote.RequiredLevel=math.max(quote.RequiredLevel,definitions[new[kind]].RequiredLevel or 1)
  if old[kind]~=new[kind] then
   changed=true;local definition=definitions[new[kind]];quote.Cash+=definition.Price
   for ore,n in pairs(definition.Costs) do quote.Ores[ore]=(quote.Ores[ore] or 0)+n end
  end
 end
 return quote,changed
end
-- Largest whole durability gain whose rounded-up ore bill fits available supplies.
function Rules.Repair(headId,remaining,available)
 local head=Config.Heads[headId];if not head then return end
 local max=head.Durability;remaining=math.clamp(math.floor(remaining),0,max)
 local function costs(gain)
  local bill={};for ore,n in pairs(head.Costs) do bill[ore]=math.ceil(n*gain/(2*max)-1e-9) end
  return bill
 end
 local low,high=0,max-remaining
 while low<high do
  local mid=math.ceil((low+high)/2);local fits=true
  for ore,n in pairs(costs(mid)) do if (available[ore] or 0)<n then fits=false;break end end
  if fits then low=mid else high=mid-1 end
 end
 return {Gain=low,Costs=costs(low),Max=max,Remaining=remaining}
end
return Rules
