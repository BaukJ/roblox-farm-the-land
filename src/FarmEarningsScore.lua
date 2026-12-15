local Scores={}

-- The largest representable Luau number below the signed 64-bit limit.
Scores.NativeMaximum=2^63-1024

function Scores.Native(value)
	if type(value)~="number" or value~=value or value<0 or value==math.huge then return 0 end
	return math.min(Scores.NativeMaximum,math.floor(value))
end

return Scores
