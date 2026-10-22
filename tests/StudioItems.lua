-- Server command bar in Play. Uses a separate fixture for migration and save tests.
local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Items=require(game.ServerScriptService.BagItems)
local Codec=require(game.ServerScriptService.ProfileCodec)
local function fixture()
 local p=Instance.new("Folder")
 for _,name in ipairs({"Inventory","Warehouse","Miners","Pickaxes","Placements","Shortcuts","OwnedPickaxes","leaderstats"}) do
  local folder=Instance.new("Folder"); folder.Name=name; folder.Parent=p
 end
 local cash=Instance.new("IntValue"); cash.Name="Cash"; cash.Parent=p.leaderstats
 for _,ore in ipairs(Config.InventoryOreOrder) do for _,folder in ipairs({p.Inventory,p.Warehouse}) do local v=Instance.new("IntValue");v.Name=ore;v.Parent=folder end end
 return p
end
local legacy={Version=1,Cash=123,Owned={Copper=true},Equipped="Copper",Inventory={Clay=5},Miners={["H1|E1|B1"]=3},Shortcuts={Link1=true}}
local p=fixture(); assert(Codec.Apply(p,legacy))
assert(#p.Pickaxes:GetChildren()==2 and #p.Miners:GetChildren()==3,"Legacy items not preserved")
assert(Rules.BagUsed(p)==10,"Tools and miners each use one slot")
assert(p.Shortcuts:GetAttribute("Link1")==true and p.Shortcuts:GetAttribute("Link1Exit")~=true,"Shortcut ends must stay independent")
local pick=Items.Best(p,"Copper"); pick:SetAttribute("Durability",117)
local duplicate=Items.Pickaxe(p,"Copper",83)
assert(pick.Name~=duplicate.Name and #p.Pickaxes:GetChildren()==3)
assert(Items.Best(p,"Copper")==pick)
local saved=Codec.Capture(p); local restored=fixture(); assert(Codec.Apply(restored,saved))
assert(#restored.Miners:GetChildren()==3 and #restored.Pickaxes:GetChildren()==3)
assert(restored.Pickaxes[pick.Name]:GetAttribute("Durability")==117)
assert(restored.Pickaxes[duplicate.Name]:GetAttribute("Durability")==83)
assert(restored:GetAttribute("EquippedPickaxeItem")==p:GetAttribute("EquippedPickaxeItem"))
p:Destroy(); restored:Destroy()
local player=game.Players:GetPlayers()[1]; assert(player and player:GetAttribute("ProfileReady"))
local item=Items.Equipped(player); assert(item,"Starter tool must be equipped on spawn")
local before=item:GetAttribute("Durability")
Items.Wear(player,Config.Ores.Clay.Strength)
assert(item:GetAttribute("Durability")==before-2,"Clay must cost exactly two durability")
item:SetAttribute("Durability",0); assert(not Items.CanHit(player,2),"Exhausted tool must reject hits")
item:SetAttribute("Durability",1); assert(Items.CanHit(player,2),"Final point must allow a last swing")
item:SetAttribute("Durability",before)
local map=workspace.MiningValley; assert(#map.Shortcuts:GetChildren()==18)
for i=1,4 do
 local a,b=map.Shortcuts["Link"..i],map.Shortcuts["Link"..i.."Exit"]
 assert((a.Position-b.Position).Magnitude>30,"Shortcut ends overlap")
end
print("PASS ITEMS: legacy migration, unique picks/miners, slot counts, durability save roundtrip, equipped tool, wear, exhausted/final-point tools and eight shortcut walls")
