-- Client Play only. UI cosmetics; Stop discards fixtures and entry positions.
assert(game:GetService("RunService"):IsStudio())
local player=game.Players.LocalPlayer
local pg=player.PlayerGui
local UI=require(game.ReplicatedStorage.Mining.UI)
local map=workspace.MiningValley
local temple=map.MiningTemple
local frame=temple:GetBoundingBox()
local origin=frame.Position+Vector3.new(0,0,-100)
assert(require(game.ReplicatedStorage.Mining.VillageClick).Target(map,Ray.new(origin,(frame.Position-origin).Unit))=="TempleShop","Temple click bounds")
for _,entry in {{"DailyRewards","OpenDaily","DailyCard"},{"DailyQuests","OpenQuests","QuestCard"}} do
 local gui=pg[entry[1]]
 local button=gui[entry[2]]
 -- Keep test entry clear of the existing Roblox performance overlay.
 button.Position=UDim2.new(.5,0,.78,0)
 local close=gui.Backdrop[entry[3]].Close
 assert(close.Size.X.Offset==48 and close.Size.Y.Offset==48 and close.TextSize==32,"Larger close target/glyph")
end
local gui=Instance.new("ScreenGui");gui.Name="PopupDismissFixture";gui.IgnoreGuiInset=true;gui.DisplayOrder=150;gui.Parent=pg
local card=pg.ForestTrader.Backdrop.TraderCard:Clone();card.Parent=gui
UI.DismissOutside(card,function()gui:Destroy();print("PASS collector outside mouse/touch dismissal")end)
print("PASS temple targeting and daily close sizes; disposable collector fixture ready",pg.DailyRewards.AbsoluteSize)
