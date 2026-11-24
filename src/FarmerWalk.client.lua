local CollectionService=game:GetService("CollectionService")
local RunService=game:GetService("RunService")
local Shared=game.ReplicatedStorage:WaitForChild("Mining")
local Model=require(Shared.FarmerModel)
local Catalog=require(Shared.FarmerCatalog)
local farmers={}

local function add(marker)
	if farmers[marker] or not marker:IsA("BasePart") then return end
	local offer=Catalog.ById[marker:GetAttribute("FarmerType")]
	if not offer then return end
	local rig=Model.Create(offer)
	local frame=marker.CFrame
	rig.Model:PivotTo(frame)
	rig.Model.Parent=workspace
	farmers[marker]={Rig=rig,Frame=frame,Goal=frame,Phase=0,Gait=0,Speed=offer.Speed,Idle=0}
end

local function remove(marker)
	local farmer=farmers[marker]
	if not farmer then return end
	farmer.Rig.Model:Destroy()
	farmers[marker]=nil
end

CollectionService:GetInstanceAddedSignal(Model.Tag):Connect(add)
CollectionService:GetInstanceRemovedSignal(Model.Tag):Connect(remove)
for _,marker in CollectionService:GetTagged(Model.Tag) do add(marker) end

RunService.PreRender:Connect(function(dt)
	for marker,farmer in farmers do
		local goal=marker.CFrame
		if (goal.Position-farmer.Goal.Position).Magnitude>.001 then
			farmer.Idle=0
		else
			farmer.Idle+=dt
		end
		farmer.Goal=goal
		local frame=farmer.Frame:Lerp(goal,1-math.exp(-18*dt))
		farmer.Frame=frame
		local carrying=marker:GetAttribute("Carrying")==true
		local speed=farmer.Speed*(carrying and .5 or 1)
		local moving=farmer.Idle<.15 and (frame.Position-goal.Position).Magnitude>.018
		farmer.Gait+=((moving and 1 or 0)-farmer.Gait)*(1-math.exp(-14*dt))
		farmer.Phase=(farmer.Phase+math.pi*2*math.clamp(1.05+speed*.052,1.2,2.35)*dt)%(2*math.pi)
		Model.Carry(farmer.Rig,carrying)
		Model.Pose(farmer.Rig,frame,farmer.Phase,farmer.Gait,carrying)
	end
end)
