-- Walk near Clay on a fresh Play session, before any re-equip. Run in CLIENT command bar.
task.spawn(function()
 local p=game.Players.LocalPlayer; local root=p.Character.HumanoidRootPart
 local tool=p.Character:FindFirstChildOfClass("Tool"); assert(tool,"Initial pickaxe missing")
 local grip=p.Character:FindFirstChild("RightGrip",true); assert(grip and grip.Part1==tool.Handle)
 local rest=grip.C1; local start=root.CFrame; local remotes=game.ReplicatedStorage.Mining
 task.wait(.3)
 local began=false; local moved=false; local restored=false
 local connection=remotes.MiningCycle.OnClientEvent:Connect(function(action,deadline,duration)
  if action~="Start" then return end
  began=true
  task.delay(duration*.4,function() moved=(grip.C1.Position-rest.Position).Magnitude>.001 or math.abs(select(1,(rest:Inverse()*grip.C1):ToOrientation()))>.1 end)
 end)
 remotes.MiningRequest:FireServer("Start",workspace.MiningValley.ClayWall)
 task.wait(1)
 remotes.MiningRequest:FireServer("Stop")
 task.wait(.15); connection:Disconnect()
 restored=(grip.C1.Position-rest.Position).Magnitude<.001 and math.abs(select(1,(rest:Inverse()*grip.C1):ToOrientation()))<.001
 root.CFrame=start
 assert(began and moved and restored,"First-equip animation: began="..tostring(began).." moved="..tostring(moved).." restored="..tostring(restored))
 assert(tool==p.Character:FindFirstChildOfClass("Tool"),"Test must use original equip")
 print("PASS first-equipped pickaxe animates during server cycle and returns to rest without re-equipping")
end)


