-- Run in Studio's Command Bar in EDIT mode after Rojo synchronizes scripts.
assert(not game:GetService('RunService'):IsRunning(),'Stop Play before refreshing Christmas scenery.')
local history=game:GetService('ChangeHistoryService')
history:SetWaypoint('Before Christmas scenery refresh')
local source=game:GetService('ServerScriptService'):WaitForChild('ChristmasWorld')
-- A fresh clone avoids Studio's require cache after source synchronization.
local fresh=source:Clone();fresh.Name='ChristmasEditRefresh';fresh.Parent=source.Parent
local ok,result=pcall(function()
 return require(fresh).Upgrade(workspace:WaitForChild('MiningValley'))
end)
fresh:Destroy()
assert(ok,result)
history:SetWaypoint('Refresh Christmas scenery')
print('Christmas edit scenery refreshed to version',result:GetAttribute('ChristmasVersion'))
