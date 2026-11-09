local fs=require('@lune/fs');local r=require('@lune/roblox');local Builder=require('../src/EventEntranceStatus')
local game=r.deserializePlace(fs.readFile('MiningValley-Shop.rbxlx'));local map=game:GetService('Workspace').MiningValley
local root=map['Event entrance status'];assert(Builder.Upgrade(map,r)==root)
local gate=map['Seasonal event path']['Halloween gate']
for _,mode in {'Works','Halloween','Christmas','Open','Works','Open','Halloween','Open','Christmas','Works'} do
 Builder.Apply(root,mode,gate);assert(root:GetAttribute('StatusMode')==mode)
 assert(not root:FindFirstChild('Passage stop'))
 for _,name in {'Works','Halloween','Christmas'} do for _,v in root[name]:GetDescendants() do if v:IsA('BasePart') then
  assert(v.CanCollide==(name==mode),'Incorrect barrier collision: '..name..' '..v.Name)
  assert(v.Transparency==(name==mode and v:GetAttribute('ShownTransparency') or 1),'Incorrect barrier visibility')
 end end end
 for _,v in gate:GetDescendants() do if v:IsA('BasePart') and v:GetAttribute('OpenLeafTransparency')~=nil then assert(v.Transparency==(mode=='Halloween' and 1 or v:GetAttribute('OpenLeafTransparency')));assert(v.CanCollide==(v.Transparency<1)) end end
end
local panel=root['Notice board']['Writing panel'];local gui=panel.EventNotice
assert(gui.Title:FindFirstChildOfClass('UITextSizeConstraint').MaxTextSize>gui.Countdown:FindFirstChildOfClass('UITextSizeConstraint').MaxTextSize)
local frame=root:GetAttribute('EntranceFrame')
assert(frame:VectorToObjectSpace(panel.CFrame.LookVector).X<-.4,'Board must face inward toward path')
assert(gui.Countdown.TextColor3.R>.95 and gui.Countdown.TextStrokeColor3.R<.2 and gui.Countdown.TextStrokeTransparency<=.2,'Small lettering needs strong cream/dark contrast')
assert(gui.Countdown:FindFirstChildOfClass('UITextSizeConstraint').MaxTextSize>=54,'Small lettering must remain readable')
assert(game:GetService('StarterPlayer').StarterPlayerScripts.EventNotice)
print('PASS baked works/closed gates/snow bank/open transitions, server collision restoration, notice hierarchy, and repeat-safe visible barriers')
