-- Studio-only fixture for measuring marker replication and client farmer LOD.
-- It never changes a farm profile or grants economic rewards.
local RunService=game:GetService("RunService")
if not RunService:IsStudio() then return end

local Players=game:GetService("Players")
local CollectionService=game:GetService("CollectionService")
local HttpService=game:GetService("HttpService")
local Shared=game.ReplicatedStorage:WaitForChild("Mining")
local Catalog=require(Shared.FarmerCatalog)
local Journey=require(Shared.FarmerJourney)
local Config=require(Shared.FarmerPerformance)
local MaxPopulation=5000
local map=workspace:WaitForChild("MiningValley")
local fixture
local generation=0

local function removeFixture()
	generation+=1
	if fixture then fixture:Destroy();fixture=nil end
	workspace:SetAttribute("FarmerBenchmarkCreated",0)
	workspace:SetAttribute("FarmerBenchmarkServerSeconds",0)
end

local function markerPosition(origin,index,distributed)
	if distributed then
		local row=math.floor((index-1)/40)
		local column=(index-1)%40
		return origin+Vector3.new((column-20)*18,2+(row%4)*.1,(row-2)*18)
	end
	local angle=index*2.39996322973
	local radius=8+math.sqrt(index%2048)*2
	return origin+Vector3.new(math.cos(angle)*radius,2,math.sin(angle)*radius)
end

local function createFixture(population)
	removeFixture()
	if population<=0 then return end
	local started=os.clock()
	generation+=1
	local thisGeneration=generation
	fixture=Instance.new("Folder")
	fixture.Name="__FarmerBenchmark"
	fixture.Parent=map
	local originPart=map:FindFirstChild("FarmerHub") or map:FindFirstChild("CampSpawn")
	local origin=originPart and originPart.Position or Vector3.zero
	local distributed=workspace:GetAttribute("FarmerBenchmarkMode")=="Distributed"
	local mode=workspace:GetAttribute("FarmerBenchmarkMode")
	local moving=mode=="Travelling" or mode=="Mixed" or mode=="Selling"
	local owner=Players:GetPlayers()[1]
	local ownerId=owner and owner.UserId or 0
	local ids={}
	for _,offer in Catalog.Order do table.insert(ids,offer.Id) end
	local now=workspace:GetServerTimeNow()
	for first=1,population,250 do
		if generation~=thisGeneration then return end
		local batch=Instance.new("Folder")
		batch.Name="Batch"..first
		batch.Parent=fixture
		for index=first,math.min(population,first+249) do
			local marker=Instance.new("Part")
			marker.Name="BenchmarkFarmer"..index
			marker.Size=Vector3.one*.2
			marker.Anchored=true
			marker.CanCollide=false
			marker.CanQuery=false
			marker.CanTouch=false
			marker.Transparency=1
			local position=markerPosition(origin,index,distributed)
			marker.CFrame=CFrame.new(position)
			marker:SetAttribute("FarmOwner",ownerId)
			local offer=Catalog.ById[ids[(index-1)%#ids+1]]
			marker:SetAttribute("FarmerType",offer.Id)
			local mixedActive=mode~="Mixed" or index%2==0
			if moving and mixedActive then
				local finish=position+Vector3.new(24,0,12)
				local route=Journey.Build({{position.X,position.Y,position.Z},{finish.X,finish.Y,finish.Z}})
				local carrying=mode=="Selling" or mode=="Mixed" and index%2==0
				marker:SetAttribute("Journey",HttpService:JSONEncode(Journey.Encode(route,index,now,offer.Speed*(carrying and .5 or 1),carrying,carrying and "Sell" or "Plot")))
				marker:SetAttribute("Carrying",carrying)
			end
			marker.Parent=batch
			CollectionService:AddTag(marker,"FarmWorker")
		end
		task.wait()
	end
	workspace:SetAttribute("FarmerBenchmarkCreated",population)
	workspace:SetAttribute("FarmerBenchmarkServerSeconds",os.clock()-started)
	workspace:SetAttribute("FarmerBenchmarkMemoryKB",gcinfo())
end

local function refresh()
	if not Config.Benchmark.Enabled and workspace:GetAttribute("FarmerBenchmarkEnable")~=true then
		removeFixture()
		return
	end
	local requested=workspace:GetAttribute("FarmerBenchmarkPopulation")
	if type(requested)~="number" then requested=0 end
	requested=math.clamp(math.floor(requested),0,MaxPopulation)
	task.spawn(createFixture,requested)
end

workspace:GetAttributeChangedSignal("FarmerBenchmarkPopulation"):Connect(refresh)
workspace:GetAttributeChangedSignal("FarmerBenchmarkMode"):Connect(refresh)
workspace:GetAttributeChangedSignal("FarmerBenchmarkEnable"):Connect(refresh)
script.Destroying:Connect(removeFixture)
refresh()
