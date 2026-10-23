local function ore(p,id,n)
 local v=node("IntValue");v.Name=id;v.Value=n;v.Parent=p.Inventory
end
local function testPlayer(level)
 local p=node("Player")
 for _,id in {"Inventory","Pickaxes","Miners"} do p[id]=node("Folder");p[id].Name=id;p[id].Parent=p end
 for _,id in Config.InventoryOreOrder do ore(p,id,0) end
 p:SetAttribute("XP",Progression.XPForLevel(level));return p
end
local p=testPlayer(1);p.Inventory:FindFirstChild("Clay").Value=28
-- IntValues are also available by their Roblox child-name lookup.
for _,v in p.Inventory:GetChildren() do p.Inventory[v.Name]=v end
Items.Pickaxe(p,"Wooden",101,"kept")
local bag={Ores={Clay=4,Copper=6},Pickaxes={{Kind="Copper",Durability=512,Id="copper"},{Kind="Wooden",Durability=123,Id="wood"}},Miners={{Build="H1|E1|B1|F1",HeadDurability=73,Id="miner"}}}
assert(Chests.Transfer(p,bag)==1 and Rules.BagUsed(p)==30)
assert(p.Pickaxes:FindFirstChild("wood"):GetAttribute("Durability")==123)
assert(#bag.Pickaxes==1 and bag.Ores.Clay==4 and bag.Ores.Copper==6 and #bag.Miners==1)
assert(Chests.Transfer(p,bag)==0,"Full bag duplicated loot")
local other=testPlayer(4);for _,v in other.Inventory:GetChildren() do other.Inventory[v.Name]=v end
assert(Chests.Transfer(other,bag)==11 and #bag.Pickaxes==0 and #bag.Miners==1)
assert(other.Pickaxes:FindFirstChild("copper"):GetAttribute("Durability")==512 and other.Inventory.Copper.Value==6)
local veteran=testPlayer(Config.MinersLevel);for _,v in veteran.Inventory:GetChildren() do veteran.Inventory[v.Name]=v end
assert(Chests.Transfer(veteran,bag)==1 and Chests.Empty(bag))
assert(veteran.Miners:FindFirstChild("miner"):GetAttribute("HeadDurability")==73)
assert(Chests.Transfer(veteran,bag)==0 and Chests.Transfer(other,bag)==0,"Shared loot awarded twice")
print("PASS shared chest partial loot, capacity, item/ore level gates, preserved wear and first-come transfers")
