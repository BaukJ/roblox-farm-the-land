local Click={}
local Input=game:GetService("UserInputService")
function Click.Resting(player,map)
 local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid");local seat=h and h.SeatPart
 return h and h.Health>0 and seat and seat:IsA("Seat") and seat:GetAttribute("EnergyRestBench")==true and seat:GetAttribute("BenchShopAccess")~=false and seat:IsDescendantOf(map) and seat.Occupant==h
end
local function intersection(ray,frame,size)
 local o=frame:PointToObjectSpace(ray.Origin);local d=frame:VectorToObjectSpace(ray.Direction);local half=size/2;local low,high=0,1000
 for _,axis in {"X","Y","Z"} do
  if math.abs(d[axis])<1e-6 then if math.abs(o[axis])>half[axis] then return end
  else
   local a=(-half[axis]-o[axis])/d[axis];local b=(half[axis]-o[axis])/d[axis]
   low=math.max(low,math.min(a,b));high=math.min(high,math.max(a,b));if low>high then return end
  end
 end
 return low
end
function Click.Target(map,ray)
 local board=map:FindFirstChild("Village leaderboard")
 if board and board:FindFirstChild("Leaderboard heading") then
  local frame,size=board:GetBoundingBox()
  if intersection(ray,frame,size+Vector3.new(2,2,2)) then return "Leaderboard" end
 end
 local best,name=math.huge,nil
 local temple=map:FindFirstChild("MiningTemple")
 if temple then
  local frame,size=temple:GetBoundingBox()
  local t=intersection(ray,frame,size);if t then best=t;name="TempleShop" end
 end
 for _,key in {"PickaxeShop","UpgradeShop","SellShop","WarehouseShop"} do
  local counter=map:FindFirstChild(key)
  if counter then
   local warehouse=key=="WarehouseShop";local frame=warehouse and counter:GetAttribute("WarehouseFrame") or counter.CFrame*CFrame.new(0,-2,8)
   if frame then local t=intersection(ray,frame*CFrame.new(0,10,0),warehouse and Vector3.new(52,38,60) or Vector3.new(42,32,40));if t and t<best then best=t;name=key end end
  end
 end
 return name
end
function Click.Connect(player,callback)
 local function activate(position)
  if not player:GetAttribute("ProfileReady") then return end
  for _,flag in {"LocalShopActive","LocalMerchantActive","LocalTutorialActive","LocalDailyActive","LocalGiftActive","LocalLevelActive","LocalSettingsActive","LocalDebugEnabled"} do if player:GetAttribute(flag) then return end end
  local map=workspace:FindFirstChild("MiningValley");local camera=workspace.CurrentCamera;if not map or not camera then return end
  local key=Click.Target(map,camera:ScreenPointToRay(position.X,position.Y));if not key then return end
  local resting=Click.Resting(player,map)
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  local board=map:FindFirstChild("Village leaderboard");local heading=board and board:FindFirstChild("Leaderboard heading")
  if resting or key=="Leaderboard" and root and heading and (root.Position-heading.Position).Magnitude<30 then callback(key) end
 end
 local mouse=Input.InputBegan:Connect(function(input,processed)if not processed and input.UserInputType==Enum.UserInputType.MouseButton1 then activate(input.Position) end end)
 local touch=Input.TouchTapInWorld:Connect(function(position,processed)if not processed then activate(position) end end)
 return function()mouse:Disconnect();touch:Disconnect()end
end
return Click
