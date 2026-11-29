-- Pure shared event rules. Spider legs are bag items, never ores or mining XP.
local Rules={LegStrength=4,LegValue=5,OrbCost=30,TorchCost=10,CorpseSeconds=300}
function Rules.Hit(legs,damage,strength,free)
 if legs<=0 or free<1 or strength<=0 then return 0,legs,damage end
 local work=math.min(damage+strength,math.min(legs,math.floor(free))*Rules.LegStrength)
 local collected=math.floor(work/Rules.LegStrength)
 return collected,legs-collected,legs-collected>0 and work%Rules.LegStrength or 0
end
function Rules.Trade(action,legs)
 if action=='SellOne' then return legs>=1 and 1 or 0,5,0 end
 if action=='SellAll' then return legs,legs*5,0 end
 if action=='Torch' then return legs>=Rules.TorchCost and Rules.TorchCost or 0,0,0,1 end
 if action=='Orb' then return legs>=30 and 30 or 0,0,1 end
 return 0,0,0
end
return Rules
