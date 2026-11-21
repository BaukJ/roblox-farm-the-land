-- CLIENT disposable Play: local cosmetic records only. Discard Play afterward.
assert(game:GetService('RunService'):IsStudio() and game:GetService('RunService'):IsClient())
local p=game.Players.LocalPlayer
for _,name in {'Welcome','Daily'} do p.PlayerScripts[name].Enabled=false;local gui=p.PlayerGui:FindFirstChild(name);if gui then gui.Enabled=false end end
for _,key in {'LocalTutorialActive','LocalDailyActive','LocalGiftActive','LocalMerchantActive'} do p:SetAttribute(key,false) end
p:RequestStreamAroundAsync(Vector3.new(-31,3.2,143))
local root=p.Character.HumanoidRootPart;root.Anchored=true;root.CFrame=CFrame.new(-31,3.2,143)
p:SetAttribute('Bread',3)
local contents=game.ReplicatedStorage.Mining:WaitForChild('SharedBinContents')
for i,record in {
 {Kind='Pickaxe',Type='Industrialdiamond',Durability=31},
 {Kind='Torches',Seconds=71},
 {Kind='Miner',Build='H1|E1|B1|F1',HeadDurability=31},
 {Kind='TeleportCrystals',Charges=1},
} do
 local row=Instance.new('Folder');row.Name=tostring(900000+i)
 for k,v in record do row:SetAttribute(k,v) end
 row:SetAttribute('Bin','BinLeft');row:SetAttribute('ExpiresAt',workspace:GetServerTimeNow()+1800);row.Parent=contents
end
task.wait(1)
local panel=p.PlayerGui.GameInterface.MainPanel
local gui=p.PlayerGui.GameInterface;local relative=panel.AbsolutePosition-gui.AbsolutePosition
assert(relative.X>=0 and relative.Y>=0 and relative.X+panel.AbsoluteSize.X<=gui.AbsoluteSize.X+1 and relative.Y+panel.AbsoluteSize.Y<=gui.AbsoluteSize.Y+1,'Bin panel outside safe viewport')
assert(p:GetAttribute('LocalMenuMode')=='SharedBin' and panel.Visible,'Bin menu did not open')
local function waitFor(name)
 local deadline=os.clock()+60
 repeat
  local control=panel:FindFirstChild(name,true)
  if control then return control end
  task.wait()
 until os.clock()>=deadline
 error('Missing bin control: '..name)
end
local stage=waitFor('SharedBinStorage')
local count=0
for _,record in contents:GetChildren() do if record:GetAttribute('Bin')=='BinLeft' then count+=1 end end
assert(stage.BinCount.Text==count..' items currently in bin' and stage.BinCount.TextFits)
assert(stage.PlaceItems.TextFits and stage.TakeItems.TextFits and not stage:FindFirstChild('ItemGrid'))
assert(panel.ShopHeading.TextFits,'Bin heading clipped')
print('Select Take items out of bin')
local grid=waitFor('ItemGrid')
assert(grid['900001'].LevelGate.Visible,'High level pickaxe must be locked')
for _,text in grid:GetDescendants() do
 if text:IsA('TextLabel') and text.Visible and text.Name=='Caption' then assert(text.TextFits,'Bin caption clipped: '..text.Text) end
end
print('Select Back, then Place items in bin')
waitFor('PlaceItems')
grid=waitFor('ItemGrid')
assert(grid:FindFirstChild('Bread') and not grid:FindFirstChild('900001'),'Expected only Bag items')
print('PASS native bin UI: landing count, separate lists, back, level overlay and caption fit',panel.AbsoluteSize)
