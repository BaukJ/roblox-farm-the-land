for _,id in {"Run","Endurance","Recovery","BagCapacity","WarehouseCapacity"} do
 assert(Config.Upgrades[id].MaxLevel==10)
 local last=0
 for level=0,9 do
  attrs[id]=level
  local quote=Progression.UpgradeQuote(p,id)
  assert(quote.Cash>last and (level==0 or quote.Cash>last*3),"Prices must grow exponentially")
  if level==9 then assert(quote.Ores.Diamond and quote.Cash>Config.Upgrades[id].Price*10000,"Final level must require endgame ore and cash") end
  last=quote.Cash
 end
end
assert(Config.Upgrades.MiningSpeed.Hidden)
for _,id in Config.UpgradeOrder do assert(id~="MiningSpeed") end
assert(Config.Pickaxes.Wooden.Price==5)
print("PASS exponential upgrade prices, Diamond-gated level ten, hidden mining speed and paid wooden pickaxe")
