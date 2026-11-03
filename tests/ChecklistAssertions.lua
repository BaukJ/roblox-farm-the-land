assert(Checklist[10].Event=="SellClay" and Checklist[10].Next==13)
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
  if mined then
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
  local expected = index < 2 and 1 or index < 5 and 2 or index < 13 and 3 or 4
  assert(Progression.PlayerLevel(p) == expected, step.Text)
  index = attrs.ChecklistStep
 end
 local total = cash.Value
 ChecklistService.Record(p,"SellCopper",25)
 assert(cash.Value == total)
end
print("PASS tutorial route cash, bag space, live counts, exact level milestones and duplicate protection with normal and Double XP")
