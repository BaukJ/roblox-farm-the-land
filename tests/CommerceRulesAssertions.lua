local attrs={}
local player={GetAttribute=function(_,k)return attrs[k]end}
local previous=0
for level=1,Config.MaxPlayerLevel do
 local reward=Offers.ChestGold(level)
 local small=Offers.ShopChestGold(level,"SmallCoinChest");local large=Offers.ShopChestGold(level,"LargeCoinChest")
 assert(small>=1250 and small%1==0 and large>=small*4,"Shop chest level scaling and minimum ratio")
 for _,amount in {reward,small,large} do
  local step=10^math.max(0,math.floor(math.log10(amount))-2)
  assert(amount%step==0,"Actual chest awards have at most three significant figures")
 end
 assert(reward>=5000 and reward>=previous and reward%1==0,'Gold remains substantial and grows with level')
 for _,id in Config.PickaxeOrder do
  local pick=Config.Pickaxes[id]
  if pick.RequiredLevel<=level then
   local investment=pick.Price;for ore,n in pairs(pick.Costs) do investment+=Config.Ores[ore].Value*n end
   assert(reward>=investment*10,'Chest covers ten complete level-appropriate tool investments')
  end
 end
 previous=reward
end
assert(Progression.SecondBagCapacity(player)==0)
attrs.SecondPouchOwned=true
for rank=0,10 do
 attrs.BagCapacity=rank;attrs.WarehouseCapacity=rank
 assert(Progression.SecondBagCapacity(player)==Config.Capacity,'Main bag ranks cannot grant free second-pouch ranks')
 attrs.DoubleShelvesOwned=false;local standard=Progression.WarehouseCapacity(player)
 attrs.DoubleShelvesOwned=true;assert(Progression.WarehouseCapacity(player)==standard*2,'Double shelves multiply every warehouse rank')
end
for rank=0,20 do attrs.WarehouseCapacity=rank;attrs.DoubleShelvesOwned=false;assert(Progression.WarehouseCapacity(player)==100+100*rank);attrs.DoubleShelvesOwned=true;assert(Progression.WarehouseCapacity(player)==(100+100*rank)*2) end
attrs.SecondPouchRank=3;assert(Progression.SecondBagCapacity(player)==Config.Capacity+45)
local quote=Progression.SecondPouchQuote(player)
local bagDef=Config.Upgrades.BagCapacity
assert(quote.GemPrice==(bagDef.GemRankPrices and bagDef.GemRankPrices[4] or bagDef.GemRankStep and bagDef.GemRankBasePrice+bagDef.GemRankStep*3 or math.floor((bagDef.GemRankBasePrice or bagDef.Price)*bagDef.PriceGrowth^3+.5)) and quote.Cash==nil and quote.Ores==nil,'Independent pouch uses matching numeric prices in Gems')
attrs.BagCapacity=0;attrs.SecondBagLevel=7
assert(Progression.SecondBagStage(player)==7,'Previously paid pouch stages are never reduced')
print('PASS all 200 paid-gold rewards, independent Gem pouch upgrades, legacy paid stages and doubled warehouse upgrades')
print("Gold chest examples",Offers.ChestGold(1),Offers.ChestGold(25),Offers.ChestGold(50),Offers.ChestGold(Config.MaxPlayerLevel))
