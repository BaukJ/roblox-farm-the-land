-- Client Play only. Cosmetic local item changes exercise receipt/bread/ore refresh paths.
-- Does not request purchases or change server inventory. Stop discards the fixture.
assert(game:GetService("RunService"):IsStudio())
local player=game.Players.LocalPlayer;assert(player and player:GetAttribute("LocalMenuMode")=="Upgrades","Open item shop first")
local panel=player.PlayerGui.GameInterface.MainPanel
local body=panel:FindFirstChildOfClass("ScrollingFrame")
local oldSize=body.Size
-- Force a short viewport, so this check also exercises scrolling on a large monitor.
body.Size=UDim2.new(1,-24,0,120)
local Run=game:GetService("RunService")
Run.RenderStepped:Wait();Run.RenderStepped:Wait()
local original=body.ShopGrid
body.CanvasPosition=Vector2.new(0,40)
local before=body.CanvasPosition.Y;assert(before>0,"Fixture must scroll")
local bread=player:GetAttribute("Bread");local pending=player:GetAttribute("PendingBread")
player:SetAttribute("Bread",(bread or 0)+1)
player.Inventory.Clay.Value+=1
Run.RenderStepped:Wait();Run.RenderStepped:Wait()
assert(body.ShopGrid==original and math.abs(body.CanvasPosition.Y-before)<1,"Item changes rebuilt/reset the item shop")
player:SetAttribute("PendingBread",2)
Run.RenderStepped:Wait();Run.RenderStepped:Wait()
assert(body.ShopGrid==original and original.Collect_Bread.Visible,"Pickup row must update in place")
player:SetAttribute("PendingBread",1)
Run.RenderStepped:Wait();Run.RenderStepped:Wait()
assert(body.ShopGrid==original and original.Collect_Bread.Visible and math.abs(body.CanvasPosition.Y-before)<1,"Collecting supplies reset scroll")
player:SetAttribute("PendingBread",0)
Run.RenderStepped:Wait();Run.RenderStepped:Wait()
assert(not original.Collect_Bread.Visible,"Empty pickup row must disappear")
player:SetAttribute("Bread",bread);player:SetAttribute("PendingBread",pending);player.Inventory.Clay.Value-=1;body.Size=oldSize
print("PASS item shop retained grid and scroll",before,"after carried item/ore/pending supply changes")
