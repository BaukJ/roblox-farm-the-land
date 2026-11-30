-- Add Farm the Land product and pass IDs when the new experience is ready.
return {
 Passes={
  DoubleXP={Id=0}, -- Legacy ownership check for existing buyers.
  SecondPouch={Id=0,GemPrice=1000,Name="Second bag • unlock"},
  DoubleShelves={Id=0,GemPrice=5000,Name="Double warehouse shelves"},
 },
 GemPackOrder={"GemPile","GemBag","GemChest","GemWarehouse"},
 Products={
  GemPile={Id=3737214562,Robux=10,Gems=100,Name="Pile of Gems"},
  GemBag={Id=3737214607,Robux=45,Gems=500,Name="Bag of Gems"},
  GemChest={Id=3737214627,Robux=200,Gems=2500,Name="Chest of Gems"},
  -- Create the 2000 Robux developer product, then put its ID here.
  GemWarehouse={Id=0,Robux=2000,Gems=30000,Name="Warehouse of Gems"},
  Emberfang={Id=0,GemPrice=100,Pickaxe=true},
  Stormreaver={Id=0,GemPrice=200,Pickaxe=true},
  Venomspire={Id=0,GemPrice=350,Pickaxe=true},
  Voidcleaver={Id=0,GemPrice=500,Pickaxe=true},
  Sunshard={Id=0,GemPrice=650,Pickaxe=true},
  Bloodmoon={Id=0,GemPrice=800,Pickaxe=true},
  AuroraCrown={Id=0,GemPrice=1000,Pickaxe=true},
  DoubleFrame={Id=0,GemPrice=1000,Name="Double miner frame"},
  TeleportCrystal={Id=0,GemPrice=200,Name="Village teleport orb",Crystals=1},
  TeleportCrystalPack={Id=0,GemPrice=400,Name="Village teleport orbs ×3",Crystals=3},
  SmallCoinChest={Id=0,GemPrice=500,Name="Small chest of coins"},
  LargeCoinChest={Id=0,GemPrice=2000,Name="Large chest of coins"},
  EnergyDrink={Id=0,GemPrice=500,Name="Energy drink"},
  PedlarTeleportCrystal={Id=0,GemPrice=100,Name="Teleport orb",Crystals=1},
  PedlarEnergyDrink={Id=0,GemPrice=250,Name="Pedlar energy drink"},
  GoldChest={Id=0,GemPrice=1000,Name="Dwarf's gold chest"},
 },
 DrinkUses=4,
 -- Pip visits for the first half of every hour, on the hour.
 Pedlar={Interval=3600,Duration=1800},
 Dwarf={Interval=3600,Duration=300,Speed=6},
 TalkRange=11,LeaveRange=18,
}
