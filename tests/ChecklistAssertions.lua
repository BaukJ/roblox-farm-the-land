assert(Checklist[9].Pair=="Clay" and Checklist[16].Pair=="Copper")
assert(Checklist[5].Text=="Mine 25 Clay" and Checklist[6].Text=="Sell 25 Clay" and Checklist[6].Count==25
 and Checklist[7].Event=="Run" and Checklist[8].Event=="Bench","Starter objectives are ordered mine, sell, Run, bench")
for _,index in {9,16} do
 local attrs={ProfileReady=true,ChecklistStep=index,ChecklistCount=0,ChecklistSold=0,XP=0}
 local p={leaderstats={Cash={Value=0}}}
 function p:GetAttribute(key)return attrs[key]end
 function p:SetAttribute(key,value)attrs[key]=value end
 local ore=Checklist[index].Pair
 ChecklistService.Record(p,"Mine"..ore,40)
 assert(attrs.ChecklistStep==index and attrs.ChecklistCount==40 and attrs.ChecklistSold==0)
 ChecklistService.Record(p,"Mine"..ore,10)
 ChecklistService.Record(p,"Sell"..ore,29)
 assert(attrs.ChecklistStep==index and attrs.ChecklistCount==40 and attrs.ChecklistSold==29)
 ChecklistService.Record(p,"Sell"..ore,11)
 assert(attrs.ChecklistStep==Checklist[index].Next)
 local cash=p.leaderstats.Cash.Value
 ChecklistService.Record(p,"Sell"..ore,50)
 assert(p.leaderstats.Cash.Value==cash)
end
do
 local attrs={ProfileReady=true,ChecklistStep=6,ChecklistCount=0,ChecklistSold=0,XP=Progression.XPForLevel(3),Run=1,BenchVisits=1}
 local p={leaderstats={Cash={Value=0}}}
 function p:GetAttribute(key)return attrs[key]end
 function p:SetAttribute(key,value)attrs[key]=value end
 ChecklistService.Record(p,"SellClay",25)
 assert(attrs.ChecklistStep==9 and p.leaderstats.Cash.Value==390,"Already-owned Run and a completed bench are skipped after the 25-Clay sale")
end
local recoveryAttrs={ProfileReady=true,ChecklistStep=0,EnergyChecklistStep=0}
local recovering={}
function recovering:GetAttribute(key) return recoveryAttrs[key] end
function recovering:SetAttribute(key,value) recoveryAttrs[key]=value end
ChecklistService.Record(recovering,"BuyBread")
assert(recoveryAttrs.EnergyChecklistStep==0)
recoveryAttrs.EnergyChecklistStep=1
ChecklistService.Record(recovering,"BuyBread")
assert(recoveryAttrs.EnergyChecklistStep==2)
ChecklistService.Record(recovering,"EatBread")
assert(recoveryAttrs.EnergyChecklistStep==2)
ChecklistService.Record(recovering,"EatBreadOnBench")
assert(recoveryAttrs.EnergyChecklistStep==3)
if not Config.Features.Crops then
for _, doubleXP in {false, true} do
 local attrs = {ProfileReady=true, ChecklistStep=1, XP=0, DoubleXPOwned=doubleXP}
 local cash = {Value=5}
 local p = {leaderstats={Cash=cash}}
 function p:GetAttribute(key) return attrs[key] end
 function p:SetAttribute(key,value) attrs[key]=value end

 local ore, tools, bread = {}, 0, 0
 local index = 1
 while Checklist[index] do
  local step = Checklist[index]
  assert(attrs.ChecklistStep == index)
  local event = step.Event
  local mined = event:match("^Mine(.+)")
  local sold = event:match("^Sell(.+)")
  local purchase = Config.Pickaxes[event] or Config.Upgrades[event]
  if purchase then
   assert(Progression.PlayerLevel(p) >= purchase.RequiredLevel)
   cash.Value -= purchase.Price
   if Config.Pickaxes[event] then tools += 1 end
  elseif event == "BuyBread" then
   cash.Value -= Config.Bread.Price
   bread += 1
  elseif event == "EatBread" or event == "EatBreadOnBench" then
   assert(bread == 1)
   bread -= 1
  elseif sold then
   ore[sold] -= step.Count
   assert(ore[sold] >= 0)
   cash.Value += step.Count * Config.Ores[sold].Value
  end
  assert(cash.Value >= 0, "Cannot afford "..step.Text)
  if step.Pair then
   assert(Progression.PlayerLevel(p)>=Config.Ores[step.Pair].RequiredLevel,"Tutorial ore must be unlocked")
   -- Arbitrary 29/11 trips count both objectives without a 25-unit boundary.
   for _,batch in {29,11} do
    for n=1,batch do Progression.AddMiningXP(p,step.Pair);ChecklistService.Record(p,"Mine"..step.Pair) end
    if batch==29 then assert(attrs.ChecklistStep==index and attrs.ChecklistCount==29) end
    cash.Value+=batch*Config.Ores[step.Pair].Value
    ChecklistService.Record(p,"Sell"..step.Pair,batch)
    if batch==29 then assert(attrs.ChecklistStep==index and attrs.ChecklistSold==29) end
   end
  elseif mined then
   for n=1, step.Count do
    ore[mined] = (ore[mined] or 0) + 1
    Progression.AddMiningXP(p, mined)
    ChecklistService.Record(p, event)
    if n < step.Count then
     assert(attrs.ChecklistStep == index and attrs.ChecklistCount == n)
     if step.Level then assert(Progression.PlayerLevel(p) < step.Level) end
    end
   end
  else
   ChecklistService.Record(p, event, step.Count)
  end
  assert(attrs.ChecklistStep == (step.Next or index+1) and attrs.ChecklistCount == 0)
  assert(tools + bread + (ore.Clay or 0) + (ore.Copper or 0) <= Config.Capacity)
  local expected = index < 2 and 1 or index < 5 and 2 or index < 9 and 3 or index < 15 and 4 or 5
  assert(Progression.PlayerLevel(p) == expected, step.Text)
  index = attrs.ChecklistStep
 end
 local total = cash.Value
 ChecklistService.Record(p,"SellCopper",25)
 assert(cash.Value == total)
end
do
 local attrs={ProfileReady=true,ChecklistStep=16,ChecklistCount=46,ChecklistSold=43,XP=Progression.XPForLevel(4)}
 local returning={leaderstats={Cash={Value=0}}}
 function returning:GetAttribute(key) return attrs[key] end
 function returning:SetAttribute(key,value) attrs[key]=value end
 ChecklistService.Resume(returning)
 assert(attrs.ChecklistStep==22 and Progression.PlayerLevel(returning)==5 and returning.leaderstats.Cash.Value==100)
 ChecklistService.Resume(returning)
 assert(returning.leaderstats.Cash.Value==100,"Resuming the shortened checklist cannot pay twice")
end
print("PASS tutorial route cash, bag space, live counts, exact level milestones and duplicate protection with normal and Double XP")
else print("SKIP mining tutorial route cash and level milestones (this game grows crops)") end
