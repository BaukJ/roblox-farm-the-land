-- Actual BagItems + Rules, using the shared inventory fixture above.
local merged=testPlayer(4)
Items.Pickaxe(merged,"Wooden",100,"top")
merged:SetAttribute("EquippedPickaxeItem","top");merged:SetAttribute("EquippedPickaxe","Wooden")
merged:SetAttribute("ToolbeltSlots","Pickaxe:top,Pickaxe:incoming,,,,,,,,")
merged:SetAttribute("ToolbeltSuppressed","Pickaxe:incoming")
Items.Pickaxe(merged,"Wooden",100,"incoming")
local stack=Rules.PickaxeStack(merged,"Wooden")
assert(stack.Count==1 and stack.Total==200 and stack.Remaining==200)
assert(merged.Pickaxes:FindFirstChild("top") and not merged.Pickaxes:FindFirstChild("incoming"),"Keep equipped ID when combining")
assert(merged:GetAttribute("ToolbeltSlots"):find("PickaxeStack:Wooden") and merged:GetAttribute("ToolbeltSuppressed")=="PickaxeStack:Wooden","Migrate references before IDs disappear")
Items.Pickaxe(merged,"Wooden",Config.Pickaxes.Wooden.Durability,"fresh")
stack=Rules.PickaxeStack(merged,"Wooden");assert(stack.Count==2 and stack.Total==600 and stack.Remaining==200)
local humanoidTool=node("Tool");humanoidTool:SetAttribute("ItemId","top")
merged.Character={FindFirstChildOfClass=function()return humanoidTool end}
assert(not Items.Wear(merged,5));assert(Rules.PickaxeStack(merged,"Wooden").Total==595)
assert(Items.Wear(merged,198),"Crossing the active tool boundary marks a break")
stack=Rules.PickaxeStack(merged,"Wooden");assert(stack.Count==1 and stack.Total==397 and stack.Remaining==397)
assert(merged.Pickaxes:FindFirstChild("top"),"Next stack item uses the held persistent tool seamlessly")
assert(Items.Wear(merged,500));assert(Rules.PickaxeStack(merged,"Wooden").Count==0 and not merged:GetAttribute("EquippedPickaxeItem"))
-- A worn pickup may merge into a full bag, but may not spill into an extra slot.
local full=testPlayer(1);for _,v in full.Inventory:GetChildren() do full.Inventory[v.Name]=v end
full.Inventory.Clay.Value=29;Items.Pickaxe(full,"Wooden",100,"first")
local loot={Ores={},Pickaxes={{Kind="Wooden",Durability=200,Id="second"}},Miners={}}
assert(Chests.Transfer(full,loot)==1 and Rules.BagUsed(full)==30 and Rules.PickaxeStack(full,"Wooden").Total==300)
loot.Pickaxes={{Kind="Wooden",Durability=200,Id="third"}}
assert(Chests.Transfer(full,loot)==0 and #loot.Pickaxes==1 and Rules.PickaxeStack(full,"Wooden").Total==300,"Do not exceed bag capacity to combine")
-- Incoming transfers preserve total durability under many partial combinations.
for seed=1,30 do
 local q=testPlayer(1);local expected=0
 for i=1,12 do local n=(seed*37+i*61)%400+1;expected+=n;Items.Pickaxe(q,"Wooden",n,"p"..i) end
 local s=Rules.PickaxeStack(q,"Wooden");assert(s.Total==expected and s.Count==math.ceil(expected/400))
 local partial=0;for _,item in q.Pickaxes:GetChildren() do if item:GetAttribute("Durability")<400 then partial+=1 end end
 assert(partial<=1 and #q.Pickaxes:GetChildren()==s.Count)
 Items.NormalizePickaxes(q);assert(Rules.PickaxeStack(q,"Wooden").Total==expected,"Normalization must be idempotent")
end
print("PASS pickaxe pooling: exact wear, one partial, equipped ID/shortcut migration, boundary rollover, full-bag merge and no capacity overflow")

local lines=Chests.Describe({Ores={Clay=3},Pickaxes={{Kind="Wooden",Durability=100,Id="private-a"},{Kind="Wooden",Durability=100,Id="private-b"}},Miners={},Bread=2})
assert(#lines==3 and lines[1].Name=="Wooden pickaxe" and lines[1].Count==1 and lines[2].Count==2 and lines[3].Count==3)
for _,line in lines do assert(not line.Id and not line.ItemId,"Public loot receipt must not expose persistent IDs") end
print("PASS exact grouped loot descriptions without persistent IDs")
