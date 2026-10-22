-- Client command bar during Play; checks first-room progression and Studio UI.
task.spawn(function()
 local p=game.Players.LocalPlayer;local map=workspace.MiningValley;local room=map.ExplorationRooms['Willow Clay Quarry'];local center=room:GetAttribute('Center')
 assert(room:GetAttribute('Radius')>60,'Starter room was not enlarged')
 local types={}
 for _,wall in ipairs(map:GetChildren()) do if wall:IsA('BasePart') and wall:GetAttribute('OreType') and (wall.Position-center).Magnitude<75 then types[wall:GetAttribute('OreType')]=true end end
 assert(types.Clay and types.Copper and types.Coal,'Starter resources inaccessible')
 assert(map.Shortcuts.Road1:GetAttribute('RequiredStrength')==5,'First blocker must follow starter materials')
 local gui=p.PlayerGui:WaitForChild('StudioDebug');assert(not gui.Enabled)
 p:SetAttribute('LocalDebugEnabled',true);task.wait(.05);assert(gui.Enabled and gui.Controls.Energy and gui.Controls.Money and gui.Controls.Pickaxe)
 p:SetAttribute('LocalDebugEnabled',false);task.wait(.05);assert(not gui.Enabled)
 print('PASS enlarged starter room, Clay/Copper/Coal before first blocker, Studio debug panel visibility and three buttons')
end)
