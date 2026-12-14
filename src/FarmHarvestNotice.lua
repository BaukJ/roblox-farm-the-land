local Notice={Window=1.1}

function Notice.Add(state,cropId,amount,now)
	if type(state)~="table" or cropId==nil or type(amount)~="number" or amount<=0 or type(now)~="number" then return nil end
	local count=state.CropId==cropId and now<state.ExpiresAt and state.Count or 0
	state.CropId=cropId
	state.Count=count+amount
	state.ExpiresAt=now+Notice.Window
	return state.Count
end

return Notice
