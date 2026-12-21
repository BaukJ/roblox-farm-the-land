local function signal()
 local s={Handlers={}}
 function s:Connect(fn) table.insert(self.Handlers,fn);return {Disconnect=function()end} end
 function s:Fire(...) for _,fn in self.Handlers do fn(...) end end
 return s
end
local Vector={}
Vector.__index=function(v,key)
 if key=="Magnitude" then return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z) end
 if key=="Unit" then return v*(1/v.Magnitude) end
 return Vector[key]
end
Vector.__add=function(a,b)return setmetatable({X=a.X+b.X,Y=a.Y+b.Y,Z=a.Z+b.Z},Vector)end
Vector.__sub=function(a,b)return setmetatable({X=a.X-b.X,Y=a.Y-b.Y,Z=a.Z-b.Z},Vector)end
Vector.__mul=function(a,b)return setmetatable({X=a.X*b,Y=a.Y*b,Z=a.Z*b},Vector)end
local Vector3={new=function(x,y,z)return setmetatable({X=x,Y=y,Z=z},Vector)end}
local CFrame={lookAt=function(position)return {Position=position}end}
local Config={TalkRange=11,LeaveRange=18,Pedlar={Interval=1200,Duration=300},Dwarf={Interval=3600,Duration=300,Speed=6}}
local list={};local messages={};local feedback={}
local Players={PlayerRemoving=signal(),GetPlayers=function()return list end}
local remotes={MerchantRequest={OnServerEvent=signal()},MerchantDialogue={FireClient=function(_,p,action,offer)table.insert(messages,{Player=p,Action=action,Offer=offer})end},Feedback={FireClient=function(_,p,text)table.insert(feedback,text)end}}
local game={ReplicatedStorage={Mining=remotes},GetService=function(_,name)
 if name=="Players" then return Players end
 if name=="RunService" then return {Heartbeat=signal()} end
 if name=="HttpService" then return {GenerateGUID=function()return 'encounter-'..tostring(#messages)..'-'..tostring(math.random())end}end
end}
local Offers={ChestGold=function(level)return level*5000 end}
local Progression={PlayerLevel=function(p)return p.Level end}
local Plan={Rooms={{-80,-4,-70},{-300,-16,-145}}}
local Models={Create=function(_,frame)return {Body={Position=frame.Position},Destroy=function(self)self.Destroyed=true end,PivotTo=function(self,frame)self.Frame=frame end}end}
function Models.Countdown(model,remaining) model.Remaining=remaining end
local farmMap
local workspace={FindFirstChild=function() return farmMap end}
local Instance={new=function(kind)
 assert(kind=="ProximityPrompt")
 return {Triggered=signal()}
end}
local typeof=type
local Torches={}
local playerId=0
local function player(level)
 playerId+=1
 local p={Parent=true,UserId=playerId,leaderstats={Cash={Value=10}},Level=level,Attributes={ProfileReady=true},Root={Position=Vector3.new(-80,-4,-70)}}
 p.Character={FindFirstChildOfClass=function()return {Health=100}end,FindFirstChild=function()return p.Root end}
 function p:GetAttribute(k)return self.Attributes[k]end
 function p:SetAttribute(k,v)self.Attributes[k]=v end
 return p
end
local function run(Service)
 local a,b=player(1),player(50);list={a,b}
 local calls=0;local success=true;local compete=false
 local actor
 local commerce={BuyWithGems=function(_,kind,amount)
  calls+=1;assert(kind=='GoldChest' and amount==5000,'Server owns displayed offer')
  if compete then Service.Request(b,'Buy',actor.Id) end
  return success,not success and 'declined' or nil,false
 end}
 local purchases={}
 local farms={BuyPedlarCan=function(p,key,trade)
  table.insert(purchases,{Player=p,Key=key,Trade=trade})
  return true,"Bought"
 end}
 Service.Start(commerce,farms)
 actor=Service.Spawn('Dwarf',10000)
 Service.Step(0,10000);assert(actor.Holders[a] and actor.Holders[b],'Nearby players receive dialogue')
 assert(actor.Model.Remaining==300,"Countdown starts at remaining visit duration")
 Service.Step(0,10061);assert(actor.Model.Remaining==239,"Countdown advances without restarting the visit")
 local before=actor.Position
 Service.Step(1,actor.Expires+1)
 assert(not actor.Model.Destroyed and actor.Position==before,'Open dialogue prevents expiry and movement')
 assert(actor.Model.Remaining==0,'Expired held visit displays departure after visit')
 success=false;Service.Request(a,'Buy',actor.Id)
 assert(calls==1 and not actor.Reserved,'Failed prompt releases chest')
 -- Use a new player to avoid the intentional request cooldown.
 local c=player(1);list={a,b,c};Service.Step(0,10000)
 success=true;compete=true;Service.Request(c,'Buy',actor.Id)
 assert(calls==2 and actor.Model.Destroyed,'Gem purchase sells the shared chest once')
 local nextActor=Service.Spawn('Dwarf',10000);list={a};Service.Step(0,10000)
 Service.Request(a,'Close',nextActor.Id);Service.Step(0,nextActor.Expires+1)
 assert(nextActor.Model.Destroyed,'Last dialogue closed permits expiry')
 local moving=Service.Spawn('Dwarf',10000);list={};Service.Step(1,10000)
 assert(moving.Position~=before and not moving.Model.Destroyed,'Unoccupied dwarf walks the route')
 list={a};moving.Reserved=a;Players.PlayerRemoving:Fire(a)
 assert(moving.Model.Destroyed,'Disconnect retires a reserved chest rather than reselling it')
 local buyer=player(3);local drinkBuyer=player(3)
 buyer.Root.Position=Vector3.new(22,0,94);drinkBuyer.Root.Position=buyer.Root.Position;list={buyer,drinkBuyer}
 local pedlar=Service.Spawn('Pedlar',10000);assert(not Service.Spawn('Pedlar',10000),'Summon does not duplicate an existing merchant')
 Service.Step(0,10000)
 local breadCalls,drinkCalls=0,0
 commerce.RequestBread=function(p,discount)assert(p==buyer and discount==true);breadCalls+=1;return 'Bread' end
 commerce.BuyWithGems=function(p,kind)assert(p==drinkBuyer and kind=='PedlarEnergyDrink');drinkCalls+=1;return true end
 Service.Request(buyer,'BuyBread',pedlar.Id);Service.Request(drinkBuyer,'Buy',pedlar.Id)
 assert(breadCalls==1 and drinkCalls==1,'Pedlar offers route to discounted server purchases');assert(buyer:GetAttribute('PedlarTipTriggered')==true,'Opening pedlar must trigger introduction')
 local torchBuyer=player(3);local distant=player(3);local unready=player(3)
 for _,p in {torchBuyer,distant,unready} do p.Root.Position=pedlar.Position end
 list={torchBuyer,distant,unready};Service.Step(0,10000)
 local torchCalls=0
 Torches.Buy=function(p,discount)assert(p==torchBuyer and discount==true);torchCalls+=1;return 'Torch' end
 Service.Request(player(3),'BuyTorch',pedlar.Id)
 Service.Request(torchBuyer,'BuyTorch','forged-encounter')
 distant.Root.Position=pedlar.Position+Vector3.new(1000,0,0);Service.Request(distant,'BuyTorch',pedlar.Id)
 unready.Attributes.ProfileReady=false;Service.Request(unready,'BuyTorch',pedlar.Id)
 assert(torchCalls==0,'Discount requires a live nearby dialogue and ready profile')
 Service.Request(torchBuyer,'BuyTorch',pedlar.Id);Service.Request(torchBuyer,'BuyTorch',pedlar.Id)
 assert(torchCalls==2,'Rapid torch purchases each route through the pedlar discount')
 local wrong=Service.Spawn('Dwarf',10000);local wrongBuyer=player(3);wrongBuyer.Root.Position=wrong.Position;list={wrongBuyer};Service.Step(0,10000)
 Service.Request(wrongBuyer,'BuyTorch',wrong.Id);assert(torchCalls==2,'Dwarf must never sell discounted torches')
 for _,p in {buyer,drinkBuyer,torchBuyer,distant,unready,wrongBuyer} do Players.PlayerRemoving:Fire(p) end
 list={};Service.Step(0,10400)
 local spot={Position=Vector3.new(0,0,0)}
 farmMap={GetAttribute=function(_,name)return name=="FarmMarket" end,FindFirstChild=function(_,name)return name=="PedlarSpot" and spot or nil end}
 local visit=os.time()
 local pip=Service.Spawn("Pedlar",visit)
 local guest=player(1);guest.Root.Position=spot.Position;list={guest}
 Service.Step(0,10800)
 assert(pip.Prompt and pip.Prompt.ActionText=="Talk" and not pip.Holders[guest])
 guest.Root.Position=Vector3.new(50,0,0)
 pip.Prompt.Triggered:Fire(guest)
 assert(not pip.Holders[guest])
 guest.Root.Position=spot.Position
 pip.Prompt.Triggered:Fire(guest)
 assert(pip.Holders[guest])
 Service.Request(guest,"Close",pip.Id)
 Service.Step(0,10800)
 assert(not pip.Holders[guest])
 pip.Prompt.Triggered:Fire(guest)
 assert(pip.Holders[guest])
 local quote=pip.Trades[guest.UserId]
 assert(quote.Can==pip.Offer.TradeCan and quote.Crop==pip.Offer.Crop and quote.Count==pip.Offer.Count and FarmCatalog.Crops[quote.Crop] and quote.Count>=3)
 assert(table.find(GameConfig.FarmWateringOrder,pip.Offer.TradeCan)<=5,"the traded can is one of the first five")
 Service.Request(guest,"TradeCan",pip.Id,"forged can")
 assert(#purchases==1 and purchases[1].Key==quote.Can and purchases[1].Trade==quote and quote.Claimed)
 Service.Request(guest,"Close",pip.Id)
 local returning=player(1);returning.UserId=guest.UserId;returning.Root.Position=spot.Position
 pip.Prompt.Triggered:Fire(returning)
 Service.Request(returning,"TradeCan",pip.Id)
 assert(#purchases==1 and pip.Trades[guest.UserId]==quote)
 local other=player(1);other.Root.Position=spot.Position
 pip.Prompt.Triggered:Fire(other)
 assert(pip.Trades[other.UserId].Can==quote.Can and pip.Trades[other.UserId].Crop==quote.Crop and pip.Trades[other.UserId].Count==quote.Count,"every player sees the same trade")
 local notOffered=pip.Offer.HalfCan=="WateringCanUses" and "LargeWateringCanUses" or "WateringCanUses"
 Service.Request(other,"BuyCan",pip.Id,notOffered)
 assert(#purchases==1,"only the one half-price can is for sale")
 local customer=player(1);customer.Root.Position=spot.Position
 pip.Prompt.Triggered:Fire(customer)
 local lastOffer=messages[#messages].Offer
 assert(lastOffer.HalfCan==pip.Offer.HalfCan and lastOffer.Trade.Can==pip.Offer.TradeCan)
 Service.Request(customer,"BuyCan",pip.Id,pip.Offer.HalfCan)
 assert(#purchases==2 and not purchases[2].Trade and purchases[2].Key==pip.Offer.HalfCan)
 local hour=math.floor(visit/Config.Pedlar.Interval)
 local again=FarmCatalog.PedlarOffer(hour,GameConfig.FarmWateringOrder)
 assert(again.TradeCan==pip.Offer.TradeCan and again.Crop==pip.Offer.Crop and again.HalfCan==pip.Offer.HalfCan,"the hour decides the offers")
 print('PASS farm Pip requires a nearby Talk prompt and can be reopened')
 print('PASS pedlar torch encounter, holder, distance, profile, cooldown and merchant-kind guards')
 print('PASS pedlar discount routing and duplicate-summon guard')
 print('PASS shared merchant dialogue, stopped movement, expiry holds, purchase reservation races, cancellation and disconnect')
end
