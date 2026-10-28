-- Presentation timing only: awards and hit deadlines remain on the server.
local Timing={}
function Timing.Start(previous,deadline,duration,automatic,localNow)
 if typeof(duration)~="number" or duration<=0 or duration~=duration then return end
 return {Deadline=deadline,Duration=duration,Automatic=automatic==true,
  StartedAt=automatic and previous and previous.Automatic and previous.StartedAt or localNow}
end
function Timing.Progress(state,localNow,serverNow)
 if state.Automatic then return ((localNow-state.StartedAt)%state.Duration)/state.Duration end
 return math.clamp(1-(state.Deadline-serverNow)/state.Duration,0,1)
end
return Timing
