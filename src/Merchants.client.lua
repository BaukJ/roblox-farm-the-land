local Players=game:GetService("Players")
local Marketplace=game:GetService("MarketplaceService")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local remotes=game.ReplicatedStorage.Mining
local Config=require(remotes.CommerceConfig)
local UI=require(remotes.UI)
local compact=require(remotes.NumberFormat).Compact
local gui=Instance.new("ScreenGui");gui.Name="MerchantDialogue";gui.ResetOnSpawn=false;gui.DisplayOrder=65;gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame");panel.Name="Dialogue";panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.55);panel.BackgroundColor3=UI.Colors.Panel;panel.Visible=false;panel.Parent=gui
local limits=Instance.new("UISizeConstraint");limits.MaxSize=Vector2.new(550,330);limits.Parent=panel
local title=UI.Text(panel,"",UDim2.new(1,-64,0,44),UDim2.fromOffset(12,6),20);title.Font=Enum.Font.GothamBold
local scroll=UI.Scroll(panel,UDim2.new(1,-24,1,-140),UDim2.fromOffset(12,54))
local message=UI.Text(scroll,"",UDim2.new(1,-8,0,126),UDim2.fromOffset(4,0),16)
local current;local prices={};local show
local function close()
 if current then remotes.MerchantRequest:FireServer("Close",current.Encounter) end
 current=nil;panel.Visible=false;player:SetAttribute("LocalMerchantActive",false)
end
UI.Button(panel,"×",UDim2.fromOffset(40,40),UDim2.new(1,-46,0,6),close).Name="CloseMerchant"
local buy
buy=UI.Button(panel,"",UDim2.new(1,-24,0,54),UDim2.new(0,12,1,-68),function()
 if current and current.CanBuy then
  current.CanBuy=false;buy.Text="Opening purchase…";remotes.MerchantRequest:FireServer("Buy",current.Encounter)
 end
end);buy.Name="BuyMerchantOffer"
show=function()
 if not current then return end
 local dwarf=current.Kind=="Dwarf";local definition=Config.Products[dwarf and "GoldChest" or "EnergyDrink"]
 title.Text=dwarf and "BORIN • GOLD TRADER" or "PIP • TRAVELLING PEDLAR"
 message.Text=dwarf and "A heavy chest for a hard-working miner!\n\nThis chest gives you $"..compact(current.Amount or 0).." in spendable cash. Only one chest is available on this server visit."
  or "Need a second wind?\n\nOne energy drink restores up to 100 energy, without exceeding your maximum. Each takes one bag space. Equip it in your toolbelt, then press Drink to consume it."
 local info=prices[definition.Id]
 local preview=definition.Id==0 and RunService:IsStudio()
 current.CanBuy=(preview or info and info.IsForSale~=false and typeof(info.PriceInRobux)=="number") and not current.Reserved
 if current.Reserved then buy.Text=current.Buyer and "Your chest is reserved • finish the Roblox purchase" or "Another miner is buying this chest"
 elseif preview then buy.Text="Studio preview • no Robux charged"
 elseif definition.Id==0 then buy.Text="Coming soon • R$ "..definition.Price
 elseif info then buy.Text=info.IsForSale~=false and info.PriceInRobux and "Buy for R$ "..compact(info.PriceInRobux) or "Currently unavailable"
 else buy.Text="Checking Roblox price…" end
 buy.BackgroundColor3=current.CanBuy and UI.Colors.Accent or UI.Colors.Row
 if definition.Id>0 and prices[definition.Id]==nil then
  prices[definition.Id]=false
  task.spawn(function()
   local ok,result=pcall(Marketplace.GetProductInfoAsync,Marketplace,definition.Id,Enum.InfoType.Product)
   prices[definition.Id]=ok and result or {};show()
  end)
 end
end
UI.Responsive(gui,function(small)
 panel.Size=UDim2.new(.94,0,.84,0);message.TextSize=small and 14 or 16;title.TextSize=small and 16 or 20
end)
remotes.MerchantDialogue.OnClientEvent:Connect(function(action,offer)
 if action=="Close" then
  if current and current.Encounter==offer.Encounter then current=nil;panel.Visible=false;player:SetAttribute("LocalMerchantActive",false) end
 elseif action=="Open" or action=="Update" then
  current=offer;panel.Visible=true;player:SetAttribute("LocalMerchantActive",true);show()
 end
end)
-- Feedback can reject a request without changing the current offer.
remotes.Feedback.OnClientEvent:Connect(function() if current then show() end end)
player.CharacterRemoving:Connect(close)
