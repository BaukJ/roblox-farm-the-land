-- EDIT command bar. Disposable models only; no possessions or player changes.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local source=game.ReplicatedStorage.Mining.TorchModel
local clone=source:Clone();clone.Parent=source.Parent
local Model=require(clone)
local fixture=Instance.new("Folder");fixture.Name="Torch fade acceptance";fixture.Parent=workspace
local ok,err=xpcall(function()
 for _,held in {false,true} do
  local torch=Instance.new(held and "Tool" or "Model");torch.Parent=fixture
  Model.Add(torch,CFrame.new(0,10,0),held)
  local light=torch:FindFirstChild("Torch light",true);local fire=torch:FindFirstChild("Torch flame",true)
  local full=held and 1.5 or 3;local threshold=held and 30 or 150
  for _,fraction in {2,1,.75,.5,.25,.001} do
   local remaining=threshold*fraction;local scale=.2+.8*math.min(1,fraction)
   Model.Fade(torch,remaining,threshold)
   assert(light.Enabled and fire.Enabled,"Flame stays lit throughout fade")
   assert(math.abs(light.Brightness-2*scale)<1e-5 and math.abs(light.Range-34*scale)<1e-5)
   assert(math.abs(fire.Size.Keypoints[2].Value-full*scale)<1e-5,"Flame size follows remaining life")
   local brightness=light.Brightness
   Model.Fade(torch,remaining,threshold);assert(light.Brightness==brightness,"No random/time flicker")
  end
  Model.Fade(torch,0,threshold);assert(not light.Enabled and not fire.Enabled and light.Brightness==0)
  Model.Fade(torch,threshold,threshold);assert(math.abs(fire.Size.Keypoints[2].Value-full)<1e-5,"Fresh torch restores full size")
 end
 print("PASS TORCH FADE: held/placed full, intermediate,20% endpoint, stable output, expiry and fresh reset")
end,debug.traceback)
fixture:Destroy();clone:Destroy();assert(ok,err)
