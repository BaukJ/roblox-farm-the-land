-- Positions are plain numeric triples so layout constraints can be checked without Studio.
return {
 Version=3,
 Rooms={
  {-80,-4,-70},{-300,-16,-145},{-145,-28,-270},
  {-240,-40,-425},{-15,-52,-300},{180,-65,-465},
  {140,-80,-200},{325,-97,-70},{140,-112,-20},
  {230,-127,190},{0,-145,110},
 },
 -- Only two connections. Both have independent, concealed breakable ends.
 Shortcuts={
  {Id="QuarryLink",ExitId="QuarryLinkExit",FromRoom=1,ToRoom=3,Strength=8},
  {Id="WarehouseLink",ExitId="WarehouseLinkExit",Village={75,0,10},ToRoom=7,Strength=15},
 },
}
