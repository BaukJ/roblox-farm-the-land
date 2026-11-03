local Click={}
local Input=game:GetService("UserInputService")
function Click.Resting(player,map)
 local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid");local seat=h and h.SeatPart
 return h and h.Health>0 and seat and seat:IsA("Seat") and seat:GetAttribute("EnergyRestBench")==true and seat:GetAttribute("BenchShopAccess")~=false and seat:IsDescendantOf(map) and seat.Occupant==h
end
local function inside(point,frame,size)
 local offset=frame:PointToObjectSpace(point)
 local half=size/2
 return math.abs(offset.X)<=half.X and math.abs(offset.Y)<=half.Y and math.abs(offset.Z)<=half.Z
end
function Click.Target(map,ray,character)
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 local excluded=character and {character} or {}
 local hit
 repeat
  params.FilterDescendantsInstances=excluded
  hit=workspace:Raycast(ray.Origin,ray.Direction*1000,params)
  if not hit then return end
  local part=hit.Instance
  if part:IsA("Terrain") or part.Transparency<1 and part.LocalTransparencyModifier<1 then break end
  table.insert(excluded,part)
 until false
 local board=map:FindFirstChild("Village leaderboard")
 if board and hit.Instance:IsDescendantOf(board) then return "Leaderboard" end
 local temple=map:FindFirstChild("MiningTemple")
 if temple and hit.Instance:IsDescendantOf(temple) then return "TempleShop" end
 if not hit.Instance:IsDescendantOf(map) then return end
 -- Shop scenery is stored as individual parts directly under the village.
 for _,key in {"PickaxeShop","UpgradeShop","SellShop","WarehouseShop"} do
  local counter=map:FindFirstChild(key)
  if counter then
   local warehouse=key=="WarehouseShop"
   local frame=warehouse and counter:GetAttribute("WarehouseFrame") or counter.CFrame*CFrame.new(0,-2,8)
   local size=warehouse and Vector3.new(44,31,47) or Vector3.new(29,23,25)
   if frame and inside(hit.Position,frame*CFrame.new(0,size.Y/2-2.75,0),size) then return key end
  end
 end
end
function Click.Connect(player,callback)
 local function activate(position)
  if not player:GetAttribute("ProfileReady") then return end
  for _,flag in {"LocalShopActive","LocalMerchantActive","LocalTutorialActive","LocalDailyActive","LocalGiftActive","LocalLevelActive","LocalSettingsActive","LocalDebugEnabled"} do if player:GetAttribute(flag) then return end end
  local map=workspace:FindFirstChild("MiningValley");local camera=workspace.CurrentCamera;if not map or not camera then return end
  -- World mouse and touch positions already include the top-bar inset.
  local ray=camera:ViewportPointToRay(position.X,position.Y)
  local key=Click.Target(map,ray,player.Character);if not key then return end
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
