-- Cosmetic only: the confirmed receipt supplies the deposit and actual bag award.
local shared=game.ReplicatedStorage.Mining
local Effects=require(shared.MiningEffects)
local Snowball=require(shared.SnowballModel)
local RunService=game:GetService("RunService")
local throws={}

shared.MiningCycle.OnClientEvent:Connect(function(action,target,value)
 if action=="Hit" then Effects.Hit(target,value);return end
 if action=="SnowballRelease" then Effects.SnowballRelease(target);return end
 if action=="SnowballSplat" then Effects.SnowballSplat(target,value);return end
 if action=="ElfStartle" then Effects.ElfStartle(target);return end
 if action~="SnowballThrow" or not target then return end
 local torso=target:FindFirstChild("UpperTorso") or target:FindFirstChild("Torso")
 local arm=target:FindFirstChild("RightUpperArm") or target:FindFirstChild("Right Arm")
 local root=target:FindFirstChild("HumanoidRootPart")
 local shoulder=arm and arm:FindFirstChild("RightShoulder") or torso and (torso:FindFirstChild("RightShoulder") or torso:FindFirstChild("Right Shoulder"))
 if not shoulder or not (shoulder:IsA("AnimationConstraint") or shoulder:IsA("Motor6D")) or not shoulder.Part0 or not root then return end
 local pose=throws[shoulder] or {}
 pose.Start=value;pose.Root=root;throws[shoulder]=pose
end)

-- Remove the prior offset before the Animator evaluates the next pose.
RunService.PreAnimation:Connect(function()
 for shoulder,pose in throws do
  if pose.Base and shoulder.Parent then shoulder.Transform=pose.Base end
  pose.Base=nil
 end
end)

RunService.PreSimulation:Connect(function()
 if not next(throws) then return end
 local now=workspace:GetServerTimeNow()
 for shoulder,pose in throws do
  local elapsed=now-pose.Start
  if elapsed>=Snowball.ThrowDuration or not shoulder:IsDescendantOf(workspace) or not shoulder.Part0 then
   throws[shoulder]=nil
  else
   local jointFrame=shoulder.Part0.CFrame*shoulder.C0
   local axis=jointFrame:VectorToObjectSpace(pose.Root.CFrame.RightVector)
   pose.Base=shoulder.Transform
   shoulder.Transform=CFrame.fromAxisAngle(axis,Snowball.ThrowPitch(elapsed))*pose.Base
  end
 end
end)
