-- Client Play only; read-only UI bounds and temporary local music preference checks.
-- After switching emulator, close Settings briefly so the disabled toolbar refreshes its bounds, then reopen.
assert(game:GetService("RunService"):IsStudio())
local player=game.Players.LocalPlayer
local gui=player.PlayerGui:WaitForChild("MiningSettings")
local cog=gui.SettingsCog
local bar=player.PlayerGui.Toolbelt.Bar
assert(cog.Visible and cog.AbsoluteSize.X==36 and cog.AbsoluteSize.Y==36,"Permanent small cog")
assert(bar.AbsolutePosition.X+bar.AbsoluteSize.X<=cog.AbsolutePosition.X-8,"Toolbar overlaps settings")
assert(cog.AbsolutePosition.Y+cog.AbsoluteSize.Y<=gui.AbsolutePosition.Y+gui.AbsoluteSize.Y,"Cog below screen")
local panel=gui.SettingsPanel
assert(panel.BackgroundMusicRow.MusicSlider.AbsoluteSize.X>150,"Music slider too narrow")
for _,label in panel:GetDescendants() do
 if label:IsA("TextLabel") and label.Visible and label.Parent.Visible then assert(label.TextFits,"Settings text overflow: "..label.Text) end
end
local bus=game:GetService("SoundService"):WaitForChild("ValleyMusic")
local original=player:GetAttribute("LocalMusicSlider")
local ok,err=pcall(function()
 for _,case in {{50,1.2},{0,0},{100,2.4}} do
  player:SetAttribute("LocalMusicSlider",case[1]);task.wait()
  assert(math.abs(bus.Volume-case[2])<.001,"Music endpoint/default gain")
 end
end)
player:SetAttribute("LocalMusicSlider",original)
assert(ok,err)
print("PASS settings: permanent small cog, toolbar clearance, text fit, default/left/right music gain",workspace.CurrentCamera.ViewportSize)
