local Checklist = {
 {Text="Buy a wooden pickaxe", Event="Wooden", XP=10, Ceiling=2},
 {Text="Mine 10 Clay", Event="MineClay", Count=10, Level=2},
 {Text="Sell 10 Clay", Event="SellClay", Count=10, Coins=50},
 {Text="Buy Continuous Mining", Event="ContinuousMining", Upgrade=true, XP=20, Ceiling=3},
 {Text="Mine 25 Clay", Event="MineClay", Count=25, Level=3, Coins=90},
 {Text="Buy the Run upgrade", Event="Run", Upgrade=true, Coins=390},
 {Text="Sit on a bench", Event="Bench", XP=20, Ceiling=4},
 {Text="Sell 25 Clay", Event="SellClay", Count=25},
 {Text="Mine 50 Clay", Event="MineClay", Count=50, Pair="Clay", Level=4, Next=15},
 [15]={Text="Buy a copper pickaxe", Event="Copper", XP=20, Ceiling=5},
 [16]={Text="Mine 50 Copper", Event="MineCopper", Count=50, Pair="Copper", Coins=100, Next=22},
 Energy={
  {Text="Buy bread", Event="BuyBread"},
  {Text="Sit on a bench and eat bread", Event="EatBreadOnBench", NeedsBread=true},
  {Text="Rest on a bench to restore 100 energy"},
 },
}
return Checklist
