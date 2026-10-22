-- Run in the Server command bar during Play. Leaves sample inventory at the sell shop for UI checks.
local p=game.Players:GetPlayers()[1]
local shop=require(game.ServerScriptService.ShopService)
local config=require(game.ReplicatedStorage.Mining.Config)
local root=p.Character.HumanoidRootPart
assert(config.ShopRange==7)
for _,name in ipairs({"PickaxeShop","UpgradeShop","SellShop"}) do
 local counter=workspace.MiningValley[name]
 root.CFrame=CFrame.new(counter.Position.X,3,counter.Position.Z-12)
 assert(not shop.Near(p,name),"Shop opens at old distance")
 root.CFrame=CFrame.new(counter.Position.X,3,counter.Position.Z-8)
 assert(shop.Near(p,name),"Shop not accessible closer to counter")
end
p.Inventory.Clay.Value=10; p.Inventory.Copper.Value=5; p.Inventory.Coal.Value=2
p.leaderstats.Cash.Value=0
local invalid={false,"all",{Clay=-1},{Clay=0.5},{Clay=0/0},{Clay=math.huge},{Gold=1},{Clay=11},{Clay=1,Copper=6}}
for _,basket in ipairs(invalid) do
 shop.Sell(p,basket)
 assert(p.Inventory.Clay.Value==10 and p.Inventory.Copper.Value==5 and p.Inventory.Coal.Value==2 and p.leaderstats.Cash.Value==0,"Invalid basket changed inventory or cash")
end
shop.Sell(p,{Clay=0,Copper=0,Coal=0})
assert(p.leaderstats.Cash.Value==0 and p.Inventory.Clay.Value==10,"Empty basket changed state")
assert(shop.Sell(p,{Clay=3,Copper=2,Coal=1})=="Sold ore for $30")
assert(p.Inventory.Clay.Value==7 and p.Inventory.Copper.Value==3 and p.Inventory.Coal.Value==1 and p.leaderstats.Cash.Value==30,"Partial sale failed")
shop.Sell(p,{Clay=10,Copper=1})
assert(p.Inventory.Clay.Value==7 and p.Inventory.Copper.Value==3 and p.leaderstats.Cash.Value==30,"Stale sale must be atomic")
root.CFrame=CFrame.new(-48,3,120)
shop.Sell(p,{Clay=1})
assert(p.Inventory.Clay.Value==7 and p.leaderstats.Cash.Value==30,"Distant sale accepted")
root.CFrame=CFrame.new(-48,3,132)
shop.Sell(p,{Clay=7,Copper=3,Coal=1})
assert(p.Inventory.Clay.Value==0 and p.Inventory.Copper.Value==0 and p.Inventory.Coal.Value==0 and p.leaderstats.Cash.Value==74,"Sell remaining basket failed")
shop.Sell(p,{Clay=7,Copper=3,Coal=1})
assert(p.leaderstats.Cash.Value==74,"Duplicate sale paid twice")
p.Inventory.Clay.Value=10; p.Inventory.Copper.Value=5; p.Inventory.Coal.Value=2
p.leaderstats.Cash.Value=0
print("SELL TESTS PASSED: 7-stud range, partial sales, prices, empty/invalid/stale baskets, atomicity, proximity and duplicate requests")
