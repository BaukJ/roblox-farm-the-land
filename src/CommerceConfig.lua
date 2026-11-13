-- Gem packs are the only Robux prompts. Legacy IDs still accept earlier receipts.
return {
 Passes={
  DoubleXP={Id=2053788192}, -- Legacy ownership check for existing buyers.
  SecondPouch={Id=2053619209,GemPrice=1000,Name="Second bag • unlock"},
  DoubleShelves={Id=2053547528,GemPrice=5000,Name="Double warehouse shelves"},
 },
 GemPackOrder={"GemPile","GemBag","GemChest"},
 Products={
  GemPile={Id=3730762143,Robux=10,Gems=100,Name="Pile of Gems"},
  GemBag={Id=3730762271,Robux=45,Gems=500,Name="Bag of Gems"},
  GemChest={Id=3730762378,Robux=200,Gems=2500,Name="Chest of Gems"},
  Emberfang={Id=0,GemPrice=100,Pickaxe=true},
  Stormreaver={Id=0,GemPrice=200,Pickaxe=true},
  Venomspire={Id=0,GemPrice=350,Pickaxe=true},
  Voidcleaver={Id=0,GemPrice=500,Pickaxe=true},
  Sunshard={Id=0,GemPrice=650,Pickaxe=true},
  Bloodmoon={Id=0,GemPrice=800,Pickaxe=true},
  AuroraCrown={Id=0,GemPrice=1000,Pickaxe=true},
  DoubleFrame={Id=3723402701,GemPrice=1000,Name="Double miner frame"},
  TeleportCrystal={Id=3722507768,GemPrice=200,Name="Village teleport orb",Crystals=1},
  TeleportCrystalPack={Id=3722508373,GemPrice=400,Name="Village teleport orbs ×3",Crystals=3},
  SmallCoinChest={Id=3722366049,GemPrice=500,Name="Small chest of coins"},
  LargeCoinChest={Id=3722366319,GemPrice=2000,Name="Large chest of coins"},
  EnergyDrink={Id=3721702032,GemPrice=500,Name="Energy drink"},
  PedlarEnergyDrink={Id=3722009960,GemPrice=250,Name="Pedlar energy drink"},
  GoldChest={Id=3721906223,GemPrice=1000,Name="Dwarf's gold chest"},
 },
 DrinkUses=4,
 Pedlar={Interval=1200,Duration=300},
 Dwarf={Interval=3600,Duration=300,Speed=6},
 TalkRange=11,LeaveRange=18,
}
