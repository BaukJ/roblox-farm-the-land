-- CLIENT cosmetic attributes only; discard Play afterwards. No server purchases or grants.
local p=game.Players.LocalPlayer;local bar=p.PlayerGui:WaitForChild('EnergyHUD'):WaitForChild('EnergyBar')
local cases={{false,0,0,1,'×1'},{false,0,1,10,'×10'},{false,0,1,2,'×2'},{true,1,1,10,'×30'},{true,2,1,2,'×5.2'},{false,3,0,1,'×1.1'},{true,3,1,10,'×22'}}
for _,case in cases do
 p:SetAttribute('BreadUntil',case[1] and os.time()+59 or 0);p:SetAttribute('WealthCrown',case[2]);p:SetAttribute('Resting',case[3]==1);p:SetAttribute('RestRecoveryMultiplier',case[4]);p:SetAttribute('Endurance',45);p:SetAttribute('Energy',1234);task.wait(.15)
 assert(bar.RecoveryMultiplier.Text==case[5],bar.RecoveryMultiplier.Text)
 assert(bar.ActiveBread.Visible==case[1] and bar.ActiveBench.Visible==(case[3]==1) and bar.EnergyCrown.Visible==(case[2]>0),'Boost visibility')
 if case[3]==1 then assert(bar.ActiveBench:GetAttribute('BenchType')==(case[4]==2 and 'Stone' or 'Wooden')) end
 local ordered={};for _,v in {bar.ActiveBread,bar.ActiveBench,bar.EnergyCrown} do if v.Visible then table.insert(ordered,v) end end;table.insert(ordered,bar.EnergyText);table.insert(ordered,bar.RecoveryMultiplier)
 local edge=bar.AbsolutePosition.X
 for _,v in ordered do assert(v.AbsolutePosition.X>=edge-1 and v.AbsolutePosition.X+v.AbsoluteSize.X<=bar.AbsolutePosition.X+bar.AbsoluteSize.X+1,'Overlapping/outside HUD '..v.Name);edge=v.AbsolutePosition.X+v.AbsoluteSize.X end
 assert(bar.EnergyText.TextFits and bar.RecoveryMultiplier.TextFits,'Energy/multiplier text clips')
 assert(math.abs(bar.AbsolutePosition.X+bar.AbsoluteSize.X-(bar.RecoveryMultiplier.AbsolutePosition.X+bar.RecoveryMultiplier.AbsoluteSize.X)-4)<1,'Multiplier not right anchored')
end
print('PASS recovery HUD:7 boost combinations,2 bench icons,3 crowns, bread timer, energy/multiplier text fit and no overlap; bar',bar.AbsoluteSize)
