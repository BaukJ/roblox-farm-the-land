-- Converts the three Studio models into anchored scenery and a symmetric layout.
local function build(windmill,silos,api)
	local I,CF=api.Instance,api.CFrame
	local landmarks=I.new("Model")
	landmarks.Name="Farm Landmarks"
	local turn=CF.Angles(0,math.pi,0)

	local function copy(original,name,wind)
		local model=original:Clone()
		model.Name=name
		for _,item in model:GetDescendants() do
			if item:IsA("BasePart") then
				item.Anchored=true
				item.CanTouch=false
			elseif not (item:IsA("Model") or item:IsA("DataModelMesh")) then
				item:Destroy()
			end
		end
		if wind then
			local fan=model.Fan
			local rotor=I.new("Model")
			rotor.Name="Rotor"
			rotor:AddTag("FarmWindmillRotor")
			rotor.ModelStreamingMode=api.Enum.ModelStreamingMode.Atomic
			rotor.Parent=fan
			for _,item in fan:GetChildren() do
				if item.Name=="Paddle" or item.Name=="Spinner" then item.Parent=rotor end
			end
			rotor.PrimaryPart=rotor.Spinner
			for _,item in rotor:GetDescendants() do
				if not item:IsA("BasePart") then continue end
				item.CanCollide=false
				item.CanQuery=false
			end
		end
		local opposite=model:Clone()
		opposite.Name=name.." Opposite"
		for _,part in opposite:GetDescendants() do
			if part:IsA("BasePart") then part.CFrame=turn*part.CFrame end
		end
		if wind then
			for _,mill in {model,opposite} do
				local rotor=mill.Fan.Rotor
				local spinner=rotor.PrimaryPart
				rotor:SetAttribute("RestPivot",spinner.CFrame*spinner.PivotOffset)
			end
		end
		model.Parent=landmarks
		opposite.Parent=landmarks
	end

	copy(windmill,"Windmill",true)
	for index,silo in silos do copy(silo,"Corn Silo "..index,false) end
	return landmarks
end

return build
