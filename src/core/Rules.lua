local Config=require(script.Parent.Config)
local Rules={}
function Rules.PassagePickaxe(strength)
 return strength and Config.Pickaxes[Config.PickaxeOrder[strength-1]]
end
function Rules.Integer(n,max)
 return typeof(n)=="number" and n==n and n>=0 and n%1==0 and n<=(max or 1e12)
end
-- Fresh cans have four uses; separate partial counts preserve wear on transfers.
function Rules.DrinkWear(total,one,two,three)
 total=Rules.Integer(total,1e9) and total or 0
 local out={}
 for i,n in {one or 0,two or 0,three or 0} do
  out[i]=math.min(total,Rules.Integer(n,1e9) and n or 0);total-=out[i]
 end
 return out
end
function Rules.DrinkRead(player)
 return Rules.DrinkWear(player:GetAttribute("EnergyDrinks"),player:GetAttribute("DrinkOneUse"),player:GetAttribute("DrinkTwoUses"),player:GetAttribute("DrinkThreeUses"))
end
function Rules.DrinkWrite(player,wear)
 for i,key in {"DrinkOneUse","DrinkTwoUses","DrinkThreeUses"} do player:SetAttribute(key,wear[i]) end
end
function Rules.CocoaSips(player)
 if (player:GetAttribute("HotChocolates") or 0)<1 then return 0 end
 return (player:GetAttribute("CocoaOneSip") or 0)>0 and 1 or 2
end
function Rules.DrinkCharges(player)
 if (player:GetAttribute("EnergyDrinks") or 0)<1 then return 0 end
 for i,n in Rules.DrinkRead(player) do if n>0 then return i end end
 return 4
end
function Rules.SpendDrink(player)
 local charges=Rules.DrinkCharges(player);if charges==0 then return false end
 local wear=Rules.DrinkRead(player)
 if charges<4 then wear[charges]-=1 end
 if charges>1 then wear[charges-1]+=1 else player:SetAttribute("EnergyDrinks",player:GetAttribute("EnergyDrinks")-1) end
 Rules.DrinkWrite(player,wear);return true
end
-- Cakes hold three uses; fresh cakes are implicit, partially used cakes keep their remaining uses.
function Rules.CakeWear(total,one,two)
 total=Rules.Integer(total,1e9) and total or 0
 one=math.min(total,Rules.Integer(one,1e9) and one or 0)
 two=math.min(total-one,Rules.Integer(two,1e9) and two or 0)
 return one,two
end
function Rules.CakeCharges(player)
 local total=player:GetAttribute("Cake") or 0
 local one,two=Rules.CakeWear(total,player:GetAttribute("CakeOneUse"),player:GetAttribute("CakeTwoUses"))
 return total<=0 and 0 or one>0 and 1 or two>0 and 2 or 3
end
function Rules.SpendCake(player)
 local total=player:GetAttribute("Cake") or 0
 if total<1 then return false end
 local one,two=Rules.CakeWear(total,player:GetAttribute("CakeOneUse"),player:GetAttribute("CakeTwoUses"))
 if one>0 then one-=1;total-=1 elseif two>0 then two-=1;one+=1 else two+=1 end
 player:SetAttribute("Cake",total);player:SetAttribute("CakeOneUse",one);player:SetAttribute("CakeTwoUses",two)
 return true
end
-- Partly used orbs remain separate from fresh three-charge orbs.
function Rules.OrbWear(total,one,two)
 total=Rules.Integer(total,1e9) and total or 0
 one=math.min(total,Rules.Integer(one,1e9) and one or 0)
 two=math.min(total-one,Rules.Integer(two,1e9) and two or 0)
 return one,two
end
function Rules.OrbCharges(player)
 local total=player:GetAttribute("TeleportCrystals") or 0
 local one,two=Rules.OrbWear(total,player:GetAttribute("TeleportOrbOneCharge"),player:GetAttribute("TeleportOrbTwoCharges"))
 return total<=0 and 0 or one>0 and 1 or two>0 and 2 or 3
end
function Rules.SpendOrb(player)
 local total=player:GetAttribute("TeleportCrystals") or 0
 if total<1 then return false end
 local one,two=Rules.OrbWear(total,player:GetAttribute("TeleportOrbOneCharge"),player:GetAttribute("TeleportOrbTwoCharges"))
 if one>0 then one-=1;total-=1 elseif two>0 then two-=1;one+=1 else two+=1 end
 player:SetAttribute("TeleportOrbOneCharge",one)
 player:SetAttribute("TeleportOrbTwoCharges",two)
 player:SetAttribute("TeleportCrystals",total)
 return true
end
-- A type stack keeps total remaining wear; its active tool is the only partial one.
function Rules.PickaxeStack(player,kind)
 local d=Config.Pickaxes[kind];if not d then return end
 local folder=player:FindFirstChild("Pickaxes");local total,top=0,nil
 if folder then for _,item in folder:GetChildren() do
  if item:GetAttribute("Kind")==kind then
   local wear=math.clamp(item:GetAttribute("Durability") or 0,0,d.Durability)
   if wear>0 then
    total+=wear
    if not top or wear<top:GetAttribute("Durability") or wear==top:GetAttribute("Durability") and item.Name<top.Name then top=item end
   end
  end
 end end
 local count=math.ceil(total/d.Durability)
 return {Kind=kind,Total=total,Count=count,Max=d.Durability,Remaining=count>0 and total-(count-1)*d.Durability or 0,Top=top}
end
function Rules.PickaxeKey(player,key)
 if typeof(key)~="string" then return key end
 local id=key:match("^Pickaxe:(.+)$")
 local folder=player:FindFirstChild("Pickaxes");local item=id and folder and folder:FindFirstChild(id)
 if item and Config.Pickaxes[item:GetAttribute("Kind")] then return "PickaxeStack:"..item:GetAttribute("Kind") end
 return key
end
function Rules.PickaxeSpace(player,kind,durability)
 local stack=Rules.PickaxeStack(player,kind);if not stack then return math.huge end
 return math.ceil((stack.Total+math.clamp(durability or stack.Max,0,stack.Max))/stack.Max)-stack.Count
end
function Rules.Yield(strength,ore)
 local definition=Config.Ores[ore]
 if not definition or strength<definition.Strength then return 0 end
 local P,O=strength/5,definition.Tier
 local D=P-O
 local progress=math.max(0,P-3)/19
 local threshold=1.2+1.3*progress
 local multiplier=1.3+1.2*progress
 return 1+math.floor(multiplier*math.max(0,D-threshold)^0.58)
end
function Rules.Count(folder)
 local total=0
 if folder then for _,v in ipairs(folder:GetChildren()) do if v:IsA("IntValue") then total+=v.Value end end end
 return total
end
function Rules.BagUsed(player)
 local picks=player:FindFirstChild("Pickaxes"); local miners=player:FindFirstChild("Miners")
 local recoverySupplies=Config.Features.Consumables and ((player:GetAttribute("EnergyDrinks") or 0)+(player:GetAttribute("Bread") or 0)+(player:GetAttribute("HotChocolates") or 0)) or 0
 if Config.Features.Cake then recoverySupplies+=player:GetAttribute("Cake") or 0 end
 if Config.Features.EnergyFudge then recoverySupplies+=player:GetAttribute("EnergyFudge") or 0 end
 local cans=0
 if Config.Features.Crops then
  for key,can in Config.FarmWateringCans do cans+=math.ceil((player:GetAttribute(key) or 0)/can.Uses) end
  for key,tool in Config.FarmClearingTools do cans+=math.ceil((player:GetAttribute(key) or 0)/tool.Uses) end
  cans+=player:GetAttribute("SuperBoosts") or 0
 end
 return cans+(player:GetAttribute("SpiderLegs") or 0)+Rules.Count(player:FindFirstChild("FarmBag"))+Rules.Count(player:FindFirstChild("Inventory"))+(picks and #picks:GetChildren() or 0)+(miners and #miners:GetChildren() or 0)+(player:GetAttribute("Torches") or 0)+recoverySupplies+(player:GetAttribute("Snowballs") or 0)+(player:GetAttribute("TeleportCrystals") or 0)+math.ceil((player:GetAttribute("SpannerUses") or 0)/Config.Spanner.Uses)
end
function Rules.Build(key)
 if typeof(key)~="string" or #key>40 then return end
 local h,e,b,f=key:match("^(H%d+)|(E%d+)|(B%d+)|(F%d+)$")
 if not h then h,e,b=key:match("^(H%d+)|(E%d+)|(B%d+)$"); f="F1" end
 if not h or not Config.Heads[h] or not Config.Engines[e] or not Config.Baskets[b] or not Config.Frames[f] then return end
 return {Head=h,Engine=e,Basket=b,Frame=f,Key=key}
end
function Rules.HeadCount(build) return Config.Frames[build.Frame].Heads or 1 end
function Rules.PartPayments(build)
 return {Head=Config.Heads[build.Head].Price*Rules.HeadCount(build),Engine=Config.Engines[build.Engine].Price,Basket=Config.Baskets[build.Basket].Price,Frame=Config.Frames[build.Frame].Price}
end
-- Prices follow the item through saves, swaps and shared death chests. Legacy basic frames were free.
function Rules.Payments(item,legacy)
 local build=Rules.Build(item:GetAttribute("Build"));if not build then return {} end
 local out=Rules.PartPayments(build)
 for kind,value in out do
  local paid=item:GetAttribute("Paid"..kind)
  if Rules.Integer(paid,1e12) then out[kind]=paid elseif legacy and kind=="Frame" then out[kind]=0 end
 end
 return out
end
function Rules.Resale(item)
 local total=0;for _,paid in Rules.Payments(item,true) do total+=paid end
 return math.floor(total/10)
end
local function addPart(quote,build,kind,definitions)
 local d=definitions[build[kind]];local n=kind=="Head" and Rules.HeadCount(build) or 1
 quote.Cash+=d.Price*n
 for ore,count in d.Costs do quote.Ores[ore]=(quote.Ores[ore] or 0)+count*n end
 if kind=="Frame" and build.Frame=="F2" then quote.DoubleFrames=1 end
end
function Rules.Quote(key)
 local build=Rules.Build(key);if not build then return end
 local quote={Cash=0,Ores={},RequiredLevel=Config.MinersLevel}
 for kind,definitions in {Head=Config.Heads,Engine=Config.Engines,Basket=Config.Baskets,Frame=Config.Frames} do
  quote.RequiredLevel=math.max(quote.RequiredLevel,definitions[build[kind]].RequiredLevel or 1)
  addPart(quote,build,kind,definitions)
 end
 return quote
end
function Rules.EditQuote(oldKey,newKey)
 local old,new=Rules.Build(oldKey),Rules.Build(newKey);if not old or not new then return end
 local quote={Cash=0,Ores={},RequiredLevel=Config.MinersLevel};local changed=false
 for kind,definitions in {Head=Config.Heads,Engine=Config.Engines,Basket=Config.Baskets,Frame=Config.Frames} do
  quote.RequiredLevel=math.max(quote.RequiredLevel,definitions[new[kind]].RequiredLevel or 1)
  -- Changing frames replaces the complete matched drill assembly, including both heads.
  if old[kind]~=new[kind] or kind=="Head" and old.Frame~=new.Frame then
   changed=true;addPart(quote,new,kind,definitions)
  end
 end
 return quote,changed
end
-- Largest whole durability gain whose rounded-up ore bill fits available supplies.
function Rules.Repair(headId,remaining,available,heads)
 local head=Config.Heads[headId];if not head then return end
 local max=head.Durability;remaining=math.clamp(math.floor(remaining),0,max)
 local function costs(gain)
  local bill={};for ore,n in pairs(head.Costs) do bill[ore]=math.ceil(n*gain/(2*max)-1e-9)*(heads or 1) end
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
-- Full spare torches are implicit; each partial torch keeps its own seconds.
-- Never pool partials: that would refill one torch or change bag occupancy.
function Rules.TorchStock(count,wear)
 count=Rules.Integer(count,1e9) and count or 0
 local partial={}
 if type(wear)=="string" then
  for token in string.gmatch(wear,"[^,]+") do
   local n=tonumber(token)
   if n and n==n and n>0 and n<Config.Torch.HeldSeconds and #partial<count then table.insert(partial,n) end
  end
 end
 table.sort(partial)
 return count,partial
end
function Rules.TorchRead(player,now)
 local count,partial=Rules.TorchStock(player:GetAttribute("Torches"),player:GetAttribute("TorchWear"))
 local remaining=partial[1] or Config.Torch.HeldSeconds
 local deadline=player:GetAttribute("TorchBurnUntil")
 if count>0 and type(deadline)=="number" then
  remaining=math.min(remaining,math.max(0,deadline-(now or workspace:GetServerTimeNow())))
  if #partial>0 then table.remove(partial,1) end
  if remaining>0 then table.insert(partial,1,remaining) else count-=1 end
 end
 return count,partial,count>0 and (partial[1] or Config.Torch.HeldSeconds) or 0
end
function Rules.TorchWrite(player,count,partial)
 table.sort(partial)
 local encoded={};for _,n in partial do table.insert(encoded,tostring(n)) end
 player:SetAttribute("TorchBurnUntil",nil)
 player:SetAttribute("TorchWear",table.concat(encoded,","))
 player:SetAttribute("Torches",count)
end
function Rules.TorchFraction(player)
 local _,_,remaining=Rules.TorchRead(player)
 return remaining/Config.Torch.HeldSeconds
end
return Rules
