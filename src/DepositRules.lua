-- Shared deposit accounting; only the server mutates live records.
local DepositRules={Blocks=15,PerBlock=20,RespawnSeconds=300}
function DepositRules.New()
 local state={Remaining={},ReadyAt={},Active=1}
 for i=1,DepositRules.Blocks do state.Remaining[i]=DepositRules.PerBlock;state.ReadyAt[i]=0 end
 return state
end
function DepositRules.Refresh(state,now)
 local changed=false
 for i=1,DepositRules.Blocks do
  if state.ReadyAt[i]>0 and now>=state.ReadyAt[i] then
   state.Remaining[i]=DepositRules.PerBlock;state.ReadyAt[i]=0;changed=true
  end
 end
 return changed
end
function DepositRules.Total(state)
 local total=0
 for _,amount in state.Remaining do total+=amount end
 return total
end
function DepositRules.Take(state,requested,now)
 DepositRules.Refresh(state,now)
 if type(requested)~="number" or requested~=requested or requested<=0 or requested%1~=0 or requested==math.huge then return 0 end
 local left=requested
 -- Keep working the same block when an earlier depleted block regenerates.
 for _=1,DepositRules.Blocks do
  local index=state.Active
  local amount=math.min(left,state.Remaining[index])
  state.Remaining[index]-=amount;left-=amount
  if amount>0 and state.Remaining[index]==0 then state.ReadyAt[index]=now+DepositRules.RespawnSeconds end
  if state.Remaining[index]==0 then state.Active=index%DepositRules.Blocks+1 else break end
  if left==0 then break end
 end
 return requested-left
end
return DepositRules
