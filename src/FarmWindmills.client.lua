-- Cosmetic rotation for each streamed windmill rotor.
local CollectionService=game:GetService("CollectionService")
local RunService=game:GetService("RunService")
local tag="FarmWindmillRotor"
local rotors={}

local function track(rotor)
	local rest=rotor:GetAttribute("RestPivot")
	if rotor:IsA("Model") and typeof(rest)=="CFrame" then rotors[rotor]=rest end
end

CollectionService:GetInstanceAddedSignal(tag):Connect(track)
CollectionService:GetInstanceRemovedSignal(tag):Connect(function(rotor) rotors[rotor]=nil end)
for _,rotor in CollectionService:GetTagged(tag) do track(rotor) end

local elapsed=0
RunService.PreRender:Connect(function(dt)
	elapsed+=dt
	if elapsed<1/30 then return end
	elapsed%=1/30
	local spin=CFrame.Angles(workspace:GetServerTimeNow()*.65%(2*math.pi),0,0)
	for rotor,rest in rotors do rotor:PivotTo(rest*spin) end
end)
