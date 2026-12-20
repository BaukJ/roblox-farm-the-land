local r=require("@lune/roblox")
local fs=require("@lune/fs")
local placePath=require("@lune/process").args[1] or "FarmTheLand.rbxlx"
local place=r.deserializePlace(fs.readFile(placePath))
local map=place:GetService("Workspace").MiningValley
local santa=place:GetService("ServerStorage"):FindFirstChild("Santa and sleigh")
assert(santa and santa:FindFirstChild("Santa Claus") and santa:FindFirstChild("Sleigh team"),"local builds include the seasonal Santa template")
local extent=map:GetAttribute("WorldExtent") or map.Meadow.Size.X/2
local groundTop=map.Meadow.CFrame.Position.Y+map.Meadow.Size.Y/2
for _,ground in map:GetChildren() do
	if ground.Name=="Meadow" or ground.Name=="Pasture" then
		assert(ground:GetAttribute("FarmCoinFloor"),"Open grass supports village coin drops")
	end
end
for _,part in map.Farms:GetDescendants() do
	assert(not part:GetAttribute("FarmCoinFloor"),"Farm tiles and paths cannot receive village coin drops")
end
assert(extent>=384,"the ground and boundary include the five-tile margin and moved windmills")
assert(#map.WorldBoundary:GetChildren()==4)
for _,name in {"North","South","East","West"} do
	local wall=map.WorldBoundary[name]
	local horizontal=name=="North" or name=="South"
	local position=wall.CFrame.Position
	local normal=horizontal and position.Z or position.X
	local thickness=horizontal and wall.Size.Z or wall.Size.X
	local length=horizontal and wall.Size.X or wall.Size.Z
	assert(wall.Anchored and wall.CanCollide and not wall.CanTouch and wall.Transparency==1 and not wall.CastShadow)
	assert(math.abs(normal)-thickness/2==extent and length>=2*(extent+thickness))
	assert(position.Y-wall.Size.Y/2<groundTop and position.Y+wall.Size.Y/2>groundTop+40)
end
local plots=require("../src/FarmPlots")
local route=require("../src/TutorialRoute")
local market=require("../src/FarmMarket")
local spawnPreview=map:Clone()
market.Extend(spawnPreview,plots,r)
local boxes=spawnPreview["Market flower boxes"]
assert(#boxes:GetChildren()==4,"four boxes frame the benches")
for _,box in boxes:GetChildren() do
	local stems=0
	for _,piece in box:GetChildren() do
		assert(piece:IsA("BasePart") and piece.Anchored and not piece.CanCollide and not piece.CanQuery and not piece.CanTouch)
		if piece.Name=="Stem" then stems+=1 end
	end
	assert(stems==3)
end
market.AddFlowerBoxes(spawnPreview,r)
assert(spawnPreview["Market flower boxes"]==boxes,"flower boxes are repeat safe")
local spawnLandmarks=spawnPreview["Farm Landmarks"]
local spawnIds={}
for slot=1,8 do
	local silo=spawnLandmarks["Corn Silo "..slot]
	local spawn
	for _,item in silo:GetDescendants() do
		if item:IsA("Attachment") and item:GetAttribute("SpawnPointId") then spawn=item break end
	end
	assert(spawn and spawn.Name=="ItemSpawnPoint" and spawn:GetAttribute("SpawnPointId")=="FarmSilo"..slot)
	assert(spawn.Parent:IsA("BasePart") and math.abs(spawn.Position.Y-spawn.Parent.Size.Y/2)<.01)
	assert(math.abs(spawn.Parent.Size.X-16)<.1 and math.abs(spawn.Parent.Size.Z-16)<.1,"spawn area covers the silo floor")
	assert(not spawnIds[spawn:GetAttribute("SpawnPointId")])
	spawnIds[spawn:GetAttribute("SpawnPointId")]=true
end
spawnPreview:Destroy()
print("PASS: FarmMarket.Extend installs unique spawn attachments on all eight silos")
assert(map:GetAttribute("FarmMarket") and not map:FindFirstChild("ExplorationRooms"))
assert(#map.Farms:GetChildren()==8 and map:FindFirstChild("Crops"))
for _,farm in map.Farms:GetChildren() do
	local sign=farm["Entrance sign"]
	for _,face in sign:GetChildren() do assert(face.Caption.Text=="") end
	local waiting=farm["Awaiting farmer"]
	assert(waiting.Sign.Sign.Caption.Text=="Awaiting farmer" and #waiting:GetChildren()==2)
	local center=farm["Plot "..plots.Index["1:0"]].PlotSurface.CFrame.Position
	local stake=waiting.Stake.CFrame.Position
	assert(math.abs(center.X-stake.X)<.001 and math.abs(center.Z-stake.Z)<.001)
	assert(math.abs(sign.Size.X-20.1)<.001 and math.abs(sign.Size.Y-2.625)<.001)
	local posts={}
	for _,part in farm:GetChildren() do
		if part.Name=="Entrance post" then table.insert(posts,part) end
	end
	assert(#posts==2 and math.abs(posts[1].Size.Y-10.5)<.001)
	assert(math.abs((posts[1].CFrame.Position-posts[2].CFrame.Position).Magnitude-18.15)<.001)
	assert(math.abs(farm["Entry landing"].Size.X-17.1)<.001)
	assert(math.abs(farm["Entry landing"].Size.Z-plots.LandingDepth)<.001)
	local farmFrame=farm:GetAttribute("FarmFrame")
	local landing=farm["Entry landing"]
	local landingLocal=farmFrame:PointToObjectSpace(landing.CFrame.Position)
	assert(math.abs(landingLocal.Z+farm["Entry landing"].Size.Z/2-plots.EntryZ-plots.EntryJoinOverlap)<.001)
	local farmRadius=math.sqrt(farmFrame.Position.X^2+farmFrame.Position.Z^2)
	assert(math.abs(farmRadius-50.1)<.02,"farms move outward with the larger octagon")
	local pathStart=farmFrame:PointToWorldSpace(r.Vector3.new(0,0,landingLocal.Z-landing.Size.Z/2))
	assert(math.abs(math.sqrt(pathStart.X^2+pathStart.Z^2)-48.3)<.02,"full-length path meets the octagon edge")
	for id,tile in plots.Tiles do
		local part=farm["Plot "..id]
		assert(part:GetAttribute("PlotId")==id)
		local surface=part.PlotSurface
		assert(surface:GetAttribute("PlotId")==id and surface.CanCollide and part.CanCollide)
		assert(math.abs(surface.CFrame.Position.Y+surface.Size.Y/2-tile.Height)<.001)
		assert(surface.Size.X<part.Size.X and surface.Size.Z<part.Size.Z)
		assert(math.abs(part.CFrame.Position.Y+part.Size.Y/2-(tile.Height-.18))<.001)
		assert(part:GetAttribute("FarmOwned")==false and part:GetAttribute("FarmSurface")=="Grass")
		assert(not part:FindFirstChild("Furrow") and part.Material==r.Enum.Material.Grass)
		local corners=0
		for _,top in part:GetChildren() do
			if top.Name=="Rounded corner" then
				corners+=1
				assert(top.Shape==r.Enum.PartType.Cylinder and top:GetAttribute("PlotTop") and top.Color==surface.Color)
			end
		end
		assert(corners==4)
		assert(surface.Material==r.Enum.Material.Grass)
	end
end
for _,id in {"BinLeft","BinRight"} do
	local bin=map.SharedBins[id]
	assert(math.abs(bin.Size.Y-2.904)<.002)
	for _,counter in {"PickaxeShop","TempleShop","SellShop","FarmItemsShop"} do
		assert((bin.CFrame.Position-map[counter].CFrame.Position).Magnitude>17)
	end
end
local frame,scale=require("../src/FarmMarket").LeaderboardPlacement(r)
assert(frame.Position.X==0 and math.abs(frame.Position.Z+24.5)<.001 and scale==.58)
local benchSeats={{},{}}
for _,seat in map:GetChildren() do
	if seat:IsA("Seat") and seat:GetAttribute("EnergyRestBench") then
		assert(seat.CanTouch and not seat.Disabled)
		table.insert(benchSeats[seat.CFrame.Position.X<0 and 1 or 2],seat)
	end
end
for _,seats in benchSeats do
	assert(#seats==2 and math.abs((seats[1].CFrame.Position-seats[2].CFrame.Position).Magnitude-4.5)<.001)
	local toward=frame.Position-(seats[1].CFrame.Position+seats[2].CFrame.Position)/2
	for _,seat in seats do
		assert(seat.CFrame.LookVector:Dot(r.Vector3.new(toward.X,0,toward.Z).Unit)>.999)
	end
end
local signs={}
for _,descendant in map:GetDescendants() do
	if descendant:IsA("TextLabel") and descendant.Name=="Caption" then signs[descendant.Text]=true end
end
assert(signs.Buy and not signs.Shop and signs.Upgrades and signs.Sell and signs.Farmers and signs.Items and not signs.Temple)
assert(map.CampSpawn and map.PickaxeShop and map.TempleShop and map.FarmItemsShop and map.SellShop and map.PedlarSpot)
for _,stall in {map.SharedBins.BinLeft,map.SharedBins.BinRight} do
	local prompt=stall.InteractHere.OpenFarmStall
	assert(prompt:IsA("ProximityPrompt") and prompt.ActionText=="Open" and prompt.MaxActivationDistance==6)
end
assert(not map.FarmersShop:FindFirstChildWhichIsA("ProximityPrompt",true) and not map.FarmersShop.CanCollide)
local farmersPad=map.FarmersShopPad
assert(farmersPad.Color==r.Color3.fromHex("8B5A2B") and farmersPad.Size.X==6)
assert(math.abs(farmersPad.CFrame.X-map.FarmersShop.CFrame.X)<.01)
assert(farmersPad.CFrame.X>map.FarmerExit.CFrame.X+3)
assert(map.FarmerHome and map.FarmerExit and map.FarmerStairs and map.FarmerHub)
local farmers=map["Octagonal Market"].Farmers
local door=farmers.Doorway
assert(door.CanCollide and door.Size.X<4)
assert(farmers["Booking Farmer"].Head and farmers["Booking counter"])
local floor=map["Village square"]
local floorY=floor.CFrame.Position.Y+floor.Size.Y/2
for _,style in {{"PickaxeShop","66F57D","Buy"},{"SellShop","C18A56","Sell"},
	{"TempleShop","AA79CF","Upgrades"},{"FarmItemsShop","56B1BE","Items"}} do
	local stall=map[style[1]]
	local pad=map[style[1].."Pad"]
	assert(route.ShopPad(map,style[1])==pad)
	assert(route.ObjectiveTarget(map,style[1])==pad.CFrame.Position)
	assert(not stall:FindFirstChildWhichIsA("ProximityPrompt",true))
	assert(pad.Size.X==map["Octagonal Market"][style[3]].Counter.Size.X and pad.Size.Z==4.5 and math.abs(pad.Transparency-.93)<.002 and not pad.CanCollide and pad.Material==r.Enum.Material.Neon)
	assert(pad.Color==r.Color3.fromHex(style[2]))
	local offset=stall.CFrame:PointToObjectSpace(pad.CFrame.Position)
	assert(math.abs(offset.Z+pad.Size.Z/2-.55)<.002 and math.abs(pad.CFrame.Position.Y-floorY-.05)<.002)
end
local stalls=map["Octagonal Market"]
local rotation=r.CFrame.Angles(0,math.pi,0)
assert(stalls.Upgrades.Counter.Size.X==9.5 and stalls.Items.Counter.Size.X==9.5 and stalls.Buy.Counter.Size.X==11)
for _,label in {"Counter","Countertop","Shop sign","Stone back"} do
	assert((rotation:PointToWorldSpace(stalls.Upgrades[label].CFrame.Position)-stalls.Items[label].CFrame.Position).Magnitude<.002)
	assert(stalls.Upgrades[label].Size==stalls.Items[label].Size)
end
for _,entry in {{"Upgrades",map.TempleShopPad},{"Items",map.FarmItemsShopPad}} do
	local model,pad=stalls[entry[1]],entry[2]
	local backFace=model["Stone back"].CFrame:PointToWorldSpace(r.Vector3.new(0,0,-model["Stone back"].Size.Z/2))
	local shades={}
	for _,part in model:GetChildren() do
		if part.Name=="Awning" then
			shades[tostring(part.Color)]=true
			local rearEdge=part.CFrame:PointToWorldSpace(r.Vector3.new(0,0,part.Size.Z/2))
			assert((rearEdge-backFace):Dot(-part.CFrame.LookVector)>=-.002,entry[1].." roof ends before its back wall")
		end
	end
	assert(shades[tostring(pad.Color)])
	for _,x in {-1,1} do for _,z in {-1,1} do
		local corner=pad.CFrame:PointToWorldSpace(pad.Size/2*r.Vector3.new(x,0,z))
		assert(math.abs(corner.X)<36 and math.abs(corner.X)+math.abs(corner.Z)<50.65 and math.abs(corner.X)>8)
	end end
end
assert((rotation:PointToWorldSpace(map.TempleShopPad.CFrame.Position)-map.FarmItemsShopPad.CFrame.Position).Magnitude<.002)
local spawn=map.CampSpawn
local stairLip=floor.CFrame.Position.Z-floor.Size.Z/2
assert(spawn.CFrame.Position.X==0 and math.abs(spawn.CFrame.Position.Z-stairLip-4)<.002)
assert(spawn.CFrame.Position.Z-spawn.Size.Z/2>stairLip and spawn.CFrame.LookVector.Z<-.99)
local northFloor=map["Village square north"]
local rim=farmers["Retaining wall"]
local northEdge=northFloor.CFrame.Position.Z-northFloor.Size.Z/2
assert(math.abs(northFloor.CFrame.Position.Z+northFloor.Size.Z/2-(rim.CFrame.Position.Z-rim.Size.Z/2))<.002)
local upperStair=farmers["Farmers stair 1"]
local plazaFront=floor.CFrame.Position.Z-floor.Size.Z/2
local stairFront=upperStair.CFrame.Position.Z+upperStair.Size.Z/2
assert(math.abs(plazaFront-stairFront+.35)<.002,"the upper landing overlaps the last stair tread")
assert(math.abs(plazaFront-(rim.CFrame.Position.Z+rim.Size.Z/2)+.35)<.002,"the plaza floor overlaps the stair opening")
for _,part in map["Octagonal Market"]:GetChildren() do
	if part.Name=="Octagonal paving" and part.CFrame.Position.Z<0 then
		assert(part.CFrame.Position.Z+part.Size.Z/2<=northEdge+.002,"Paving covers the Farmers pit")
	end
end
assert(math.abs(map.PickaxeShop.CFrame.Position.Z-20.9)<.002 and math.abs(map.SellShop.CFrame.Position.Z-20.9)<.002)
for _,farm in map.Farms:GetChildren() do
	local frame=farm:GetAttribute("FarmFrame")
	local board=farm["Entrance sign"]
	local signPoint=frame:PointToObjectSpace(board.CFrame.Position)
	assert(math.abs(signPoint.Z-plots.PathStartZ)<.002 and math.abs(signPoint.Y-(plots.GroundY+7.5*1.5))<.002,"entrance sign sits at the start of the path")
	local gateStart=frame:PointToWorldSpace(r.Vector3.new(0,0,signPoint.Z))
	assert(math.abs(math.sqrt(gateStart.X^2+gateStart.Z^2)-48.3)<.02,"entrance gate sits beside the octagon where the grass starts")
	local prompts=0
	for _,post in farm:GetChildren() do
		if post.Name=="Entrance post" then
			local prompt=post:FindFirstChild("ConfigureFarmEntrance",true)
			assert(prompt and prompt.ActionText=="Configure","both entrance posts offer configuration")
			assert(prompt.Parent:IsA("Attachment") and prompt.Parent.Position.Y==2.5-post.Size.Y/2,"entrance prompt stays near the ground as the gate grows")
			prompts+=1
		end
	end
	assert(prompts==2,"each farm has two configurable entrance sides")
end
assert(math.abs(farmers.Roof.CFrame.Position.Y+farmers.Roof.Size.Y/2-floorY)<.001)
local room=farmers["Booking room"]
assert(room["Back wall"].CFrame.Position.Z<farmers["Booking Farmer"].Head.CFrame.Position.Z-4)
local corners=map["Octagonal Market"]["Grass corners"]
local outerStepExtent=0
for _,part in map["Octagonal Market"]:GetChildren() do
	if part.Name=="Market step 4" then
		outerStepExtent=math.max(outerStepExtent,math.abs(part.CFrame.Position.X)+part.Size.X/2)
	end
end
assert(math.abs(outerStepExtent-48.4)<.05,"central octagon and steps are 10% larger")
local grassEdges=0
for _,ground in map:GetChildren() do
	if ground:IsA("BasePart") and (ground.Name=="Meadow" or ground.Name=="Pasture") then
		local edge
		local position=ground.CFrame.Position
		if math.abs(position.X)>math.abs(position.Z) then
			edge=math.abs(position.X)-ground.Size.X/2
		else
			edge=math.abs(position.Z)-ground.Size.Z/2
		end
		assert(math.abs(edge-48.4)<.02,"pasture grass begins at the octagon edge")
		grassEdges+=1
	end
end
assert(grassEdges==4,"four grass borders meet the octagon evenly")
for _,x in {-47,47} do
	for _,z in {-47,47} do
		local covered=false
		for _,turf in corners:GetChildren() do
			local center=turf.CFrame.Position
			if turf.CanCollide and math.abs(x-center.X)<=turf.Size.X/2 and math.abs(z-center.Z)<=turf.Size.Z/2 then
				covered=math.abs(center.Y+turf.Size.Y/2+.12)<.002
				break
			end
		end
		assert(covered,"Missing grass at an octagon corner")
	end
end
for step=1,8 do
	local stair=farmers["Farmers stair "..step]
	assert(stair.CanCollide and math.abs(stair.CFrame.Position.Y+stair.Size.Y/2-(floorY-step*5.525/8))<.001)
end
print("PASS: eight green vacant farms, awaiting signs, smaller bins and Farmers doorway")

local landmarks=map["Farm Landmarks"]
assert(#landmarks:GetChildren()==12,"four windmills and one silo per farm")
local windmillNames={"Windmill","Windmill Corner 2","Windmill Corner 3","Windmill Corner 4"}
for _,name in windmillNames do
	local windmill=landmarks[name]
	assert(windmill,"missing corner windmill "..name)
	local position=windmill:FindFirstChildWhichIsA("BasePart",true).CFrame.Position
	local axis=r.Vector3.new(position.X,0,position.Z).Unit
	local hillMax=-math.huge
	for _,farm in map.Farms:GetChildren() do
		for _,tile in farm:GetChildren() do
			if tile:IsA("BasePart") and string.sub(tile.Name,1,5)=="Plot " then
				local cf,size=tile.CFrame,tile.Size
				for _,sx in {-1,1} do for _,sy in {-1,1} do for _,sz in {-1,1} do
					local corner=cf.Position+cf.XVector*(sx*size.X/2)+cf.YVector*(sy*size.Y/2)+cf.ZVector*(sz*size.Z/2)
					hillMax=math.max(hillMax,corner:Dot(axis))
				end end end
			end
		end
	end
	local millMin=math.huge
	for _,part in windmill:GetDescendants() do
		if part:IsA("BasePart") then
			local cf,size=part.CFrame,part.Size
			for _,sx in {-1,1} do for _,sy in {-1,1} do for _,sz in {-1,1} do
				local corner=cf.Position+cf.XVector*(sx*size.X/2)+cf.YVector*(sy*size.Y/2)+cf.ZVector*(sz*size.Z/2)
				millMin=math.min(millMin,corner:Dot(axis))
				assert(math.abs(corner.X)<=extent-7.99 and math.abs(corner.Z)<=extent-7.99,"windmill stays eight studs inside the expanded ground and boundary")
			end end end
		end
	end
				assert(millMin-hillMax>=31.99,"windmill clears the outer plot edge by at least 32 studs")
end

for slot=1,8 do
	local silo=assert(landmarks:FindFirstChild("Corn Silo "..slot),"missing silo for farm "..slot)
	local minX,minY,minZ=math.huge,math.huge,math.huge
	local maxX,maxY,maxZ=-math.huge,-math.huge,-math.huge
	local first=silo:FindFirstChildWhichIsA("BasePart",true)
	for _,part in silo:GetDescendants() do
		if part:IsA("BasePart") then
			local cf,size=part.CFrame,part.Size
			for _,sx in {-1,1} do for _,sy in {-1,1} do for _,sz in {-1,1} do
				local p=cf.Position+cf.XVector*(sx*size.X/2)+cf.YVector*(sy*size.Y/2)+cf.ZVector*(sz*size.Z/2)
				minX,minY,minZ=math.min(minX,p.X),math.min(minY,p.Y),math.min(minZ,p.Z)
				maxX,maxY,maxZ=math.max(maxX,p.X),math.max(maxY,p.Y),math.max(maxZ,p.Z)
			end end end
		end
	end
	local center=r.Vector3.new((minX+maxX)/2,(minY+maxY)/2,(minZ+maxZ)/2)
	local farmFrame=r.CFrame.Angles(0,(slot-1)*math.pi/4,0)*r.CFrame.new(0,0,50.1)
	local expected=farmFrame*r.Vector3.new(62-plots.Size,center.Y,plots.EntryZ+2.5*plots.Size)
	assert((center-expected).Magnitude<.02,"silo sits farther left, clear of ledge three")
	local targetYaw=math.atan2(center.X,center.Z)+math.rad(360-150)
	local expectedLook=r.CFrame.Angles(0,targetYaw,0).LookVector
	assert(first.CFrame.LookVector:Dot(expectedLook)>.999,"silo uses the 150-degree anticlockwise bearing from the inward-facing direction")
	for _,part in silo:GetDescendants() do
		if part:IsA("BasePart") then
			assert(part.Anchored and not part.CanTouch,"silo parts are anchored scenery")
		end
	end
	assert(minY>=-.01,"silo rests on the pasture floor")
end
for _,name in windmillNames do
	local rotor=landmarks[name].Fan.Rotor
	assert(rotor:HasTag("FarmWindmillRotor") and rotor.PrimaryPart==rotor.Spinner)
	assert(rotor.ModelStreamingMode==r.Enum.ModelStreamingMode.Atomic and #rotor:GetChildren()==5)
	assert((rotor:GetAttribute("RestPivot").Position-rotor.Spinner.CFrame.Position).Magnitude<.01)
	for _,part in rotor:GetDescendants() do
		if part:IsA("BasePart") then assert(not part.CanCollide and not part.CanQuery) end
	end
end
print("PASS: four corner windmills and eight silos moved farther left of ledge three, use the 150-degree anticlockwise bearing")

-- A place baked before the twelfth ledge keeps its old ground, wall and plots; Extend brings it up to date.
do
	local stale=r.deserializePlace(fs.readFile("FarmTheLand.rbxlx")):GetService("Workspace").MiningValley
	for _,farm in stale.Farms:GetChildren() do
		for rank=plots.Count-80,plots.Count do farm["Plot "..plots.UnlockOrder[rank]]:Destroy() end
	end
	for _,item in stale:GetChildren() do if item.Name=="Meadow extension" then item:Destroy() end end
	stale:SetAttribute("WorldExtent",nil)
	stale.Meadow.Size=r.Vector3.new(600,stale.Meadow.Size.Y,stale.Meadow.Size.Z)
	stale.WorldBoundary:Destroy()
	market.AddBoundary(stale,r)
	assert(stale.WorldBoundary.East.CFrame.Position.X<320 and stale.WorldBoundary.East.CFrame.Position.X>280)
	local movedId=plots.UnlockOrder[300]
	local wrong=stale.Farms["Farm 1"]["Plot "..movedId]
	local right=wrong.CFrame.Position
	wrong.CFrame=wrong.CFrame+r.Vector3.new(0,5,0)
	market.Extend(stale,plots,r)
	for _,farm in stale.Farms:GetChildren() do
		for id in plots.Tiles do assert(farm:FindFirstChild("Plot "..id),"stale farm gains plot "..id) end
	end
	assert((stale.Farms["Farm 1"]["Plot "..movedId].CFrame.Position-right).Magnitude<.01,"a plot at an old height is rebuilt")
	local wall=stale.WorldBoundary.South
	local extendedExtent=stale:GetAttribute("WorldExtent")
	assert(extendedExtent and extendedExtent>=384)
	assert(math.abs(math.abs(wall.CFrame.Position.Z)-wall.Size.Z/2-extendedExtent)<.001)
	local landing=stale.Farms["Farm 1"]["Entry landing"]
	local staleFrame=stale.Farms["Farm 1"]:GetAttribute("FarmFrame")
	local landingLocal=staleFrame:PointToObjectSpace(landing.CFrame.Position)
	assert(math.abs(landingLocal.Z+landing.Size.Z/2-plots.EntryZ-plots.EntryJoinOverlap)<.001,"stale farm landing overlaps the first plot row")
	local pathStart=staleFrame:PointToWorldSpace(r.Vector3.new(0,0,landingLocal.Z-landing.Size.Z/2))
	assert(math.abs(math.sqrt(pathStart.X^2+pathStart.Z^2)-48.3)<.02,"stale farm paths also meet the octagon edge")
	local staleGrassEdges=0
	for _,ground in stale:GetChildren() do
		if ground:IsA("BasePart") and (ground.Name=="Meadow" or ground.Name=="Pasture") then
			local position=ground.CFrame.Position
			local edge=math.max(math.abs(position.X)-ground.Size.X/2,math.abs(position.Z)-ground.Size.Z/2)
			assert(math.abs(edge-48.4)<.02,"stale grass no longer overlaps the enlarged octagon")
			staleGrassEdges+=1
		end
	end
	assert(staleGrassEdges==4,"older farm maps update all four grass edges")
	local grounded=0
	for _,item in stale:GetChildren() do if item.Name=="Meadow extension" then grounded+=1 end end
	assert(grounded==4)
	local landmarkPositions={}
	for _,name in {"Windmill","Windmill Corner 2","Windmill Corner 3","Windmill Corner 4","Corn Silo 1","Corn Silo 8"} do
		local first=assert(stale["Farm Landmarks"][name]:FindFirstChildWhichIsA("BasePart",true),"missing landmark part: "..name)
		landmarkPositions[name]=first.CFrame.Position
	end
	market.Extend(stale,plots,r)
	assert(#stale["Farm Landmarks"]:GetChildren()==12,"old landmark groups normalize to four mills and eight silos")
	local spawnIds={}
	for slot=1,8 do
		local silo=stale["Farm Landmarks"]["Corn Silo "..slot]
		local spawn
		for _,item in silo:GetDescendants() do
			if item:IsA("Attachment") and item:GetAttribute("SpawnPointId") then spawn=item break end
		end
		assert(spawn and spawn.Name=="ItemSpawnPoint" and spawn:GetAttribute("SpawnPointId")=="FarmSilo"..slot)
		assert(spawn.Parent:IsA("BasePart") and math.abs(spawn.Position.Y-spawn.Parent.Size.Y/2)<.01)
		assert(not spawnIds[spawn:GetAttribute("SpawnPointId")])
		spawnIds[spawn:GetAttribute("SpawnPointId")]=true
	end
	for name,position in landmarkPositions do
		assert((stale["Farm Landmarks"][name]:FindFirstChildWhichIsA("BasePart",true).CFrame.Position-position).Magnitude<.01,"landmark refresh is idempotent: "..name)
	end
	local again=0
	for _,item in stale:GetChildren() do if item.Name=="Meadow extension" then again+=1 end end
	assert(again==4,"Extend is idempotent")
	print("PASS: a world baked before the twelfth ledge is extended with ground, wall and plots")
end

-- Each farm records its grid frame, and a point over a plot maps back to that plot (used on top of rocks).
for _,farm in map.Farms:GetChildren() do
	local frame=farm:GetAttribute("FarmFrame")
	assert(typeof(frame)=="CFrame","farm grid frame")
	for _,rank in {1,40,200,plots.Count} do
		local id=plots.UnlockOrder[rank]
		local tile=plots.Tiles[id]
		local part=farm["Plot "..id]
		local at=frame:PointToObjectSpace(part.CFrame.Position+r.Vector3.new(0,6,0))
		local x=math.round(at.X/plots.Size)
		local row=math.floor((at.Z-plots.EntryZ)/plots.Size)+1
		assert(x==tile.X and row==tile.Row,"grid frame maps plot "..id)
	end
end
print("PASS: farm grid frames turn a position into its plot")
