-- Server command bar in Play; restores the full profile and position after testing.
local p=game.Players:GetPlayers()[1]; assert(p and p:GetAttribute("ProfileReady"))
local modules=game.ServerScriptService
local Codec=require(modules.ProfileCodec); local Items=require(modules.BagItems)
local Shop=require(modules.ShopService); local Economy=require(modules.Economy)
local Miners=require(modules.MinersService); local Controller=require(modules.MiningController)
local Config=require(game.ReplicatedStorage.Mining.Config)
local snapshot=Codec.Capture(p); local root=p.Character.HumanoidRootPart; local position=root.CFrame
local map=workspace.MiningValley
local ok,err=pcall(function()
 p.leaderstats.Cash.Value=1000000
 for _,ore in ipairs(Config.OreOrder) do p.Inventory[ore].Value=0; p.Warehouse[ore].Value=100 end
 root.CFrame=map.PickaxeShop.CFrame*CFrame.new(0,2,-5)
 Shop.BuyOrEquip(p,"Copper"); local a=p:GetAttribute("EquippedPickaxeItem")
 Shop.BuyOrEquip(p,"Copper"); local b=p:GetAttribute("EquippedPickaxeItem")
 assert(a~=b and p.Pickaxes:FindFirstChild(a) and p.Pickaxes:FindFirstChild(b),"Duplicate tools must be separate items")
 local first=p.Pickaxes[a]; local second=p.Pickaxes[b]
 local durability=first:GetAttribute("Durability")
 Shop.Equip(p,a); root.CFrame=map.ClayWall.CFrame*CFrame.new(0,0,-6)
 Controller.Start(p,map.ClayWall); task.wait(1.1)
 assert(first:GetAttribute("Durability")==durability-2 and second:GetAttribute("Durability")==Config.Pickaxes.Copper.Durability,"Mining damaged the wrong tool or wrong amount")
 assert(p.Inventory.Clay.Value==1,"Mining yield changed")
 local before=first:GetAttribute("Durability")
 Controller.Start(p,map.ClayWall); Controller.Stop(p); task.wait(.8)
 assert(first:GetAttribute("Durability")==before,"Cancelled swing charged durability")
 first:SetAttribute("Durability",1); Controller.Start(p,map.ClayWall); task.wait(1.1)
 assert(not first.Parent and not Items.Equipped(p),"Exhausted tool must break")
 Shop.Equip(p,b)
 Economy.PurchaseMiner(p,"H1|E1|B1"); Economy.PurchaseMiner(p,"H1|E1|B1")
 local list=p.Miners:GetChildren(); assert(#list>=2 and list[1].Name~=list[2].Name)
 local item=list[#list]; local id=item.Name
 local spot=map.MinerSpots.Clay_1; root.CFrame=spot.CFrame*CFrame.new(0,3,0)
 Miners.Swap(p,"Clay_1",id)
 assert(not p.Miners:FindFirstChild(id) and p.Placements.Clay_1:GetAttribute("ItemId")==id,"Placement must preserve unique ID")
 Miners.Swap(p,"Clay_1","")
 assert(p.Miners:FindFirstChild(id) and not p.Placements:FindFirstChild("Clay_1"),"Returned miner lost identity")
 local strongest=Items.Pickaxe(p,Config.PickaxeOrder[#Config.PickaxeOrder]); Shop.Equip(p,strongest.Name)
 local gate=map.Shortcuts.Link1; root.CFrame=gate.CFrame*CFrame.new(0,0,-5)
 for _=1,10 do require(modules.ShortcutsService).Hit(p,gate) end
 assert(p.Shortcuts:GetAttribute("Link1")==true and p.Shortcuts:GetAttribute("Link1Exit")~=true,"Clearing one end must leave the other blocked")
 print("PASS TRANSACTIONS: duplicate purchases, exact completed-hit wear, cancellation, breakage, individual miner placement/return and independent shortcut ends")
end)
Controller.Stop(p)
for _,name in ipairs({"Pickaxes","Miners","Placements"}) do p[name]:ClearAllChildren() end
Codec.Apply(p,snapshot); Shop.Give(p); root.CFrame=position
assert(ok,err)
