assert(Checklist[10].Event=="SellClay" and Checklist[11].Event=="BuyBread" and Checklist[12].Event=="EatBread")
for _,resume in {12,13} do
 local attrs={ProfileReady=true, ChecklistStep=10, ChecklistCount=7, ChecklistResumeAfterSale=resume}
 local p={}
 function p:GetAttribute(key) return attrs[key] end
 function p:SetAttribute(key,value) attrs[key]=value end
 ChecklistService.Record(p,"SellClay",18)
 assert(attrs.ChecklistStep==resume and attrs.ChecklistCount==0 and attrs.ChecklistResumeAfterSale==nil)
end
for _, doubleXP in {false, true} do
 local attrs = {ProfileReady=true, ChecklistStep=1, XP=0, DoubleXPOwned=doubleXP}
 local cash = {Value=5}
 local p = {leaderstats={Cash=cash}}
 function p:GetAttribute(key) return attrs[key] end
 function p:SetAttribute(key,value) attrs[key]=value end

 local ore, tools, bread = {}, 0, 0
 for index, step in Checklist do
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
  assert(attrs.ChecklistStep == index+1 and attrs.ChecklistCount == 0)
  assert(tools + bread + (ore.Clay or 0) + (ore.Copper or 0) <= Config.Capacity)
  local expected = index < 2 and 1 or index < 5 and 2 or index < 13 and 3 or 4
  assert(Progression.PlayerLevel(p) == expected, step.Text)
 end
 local total = cash.Value
 ChecklistService.Record(p,"SellCopper",25)
 assert(cash.Value == total)
end
print("PASS tutorial route cash, bag space, live counts, exact level milestones and duplicate protection with normal and Double XP")
