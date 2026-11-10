local World={}

function World.Install(winter,template)
 if not winter then return end
 local existing=winter:FindFirstChild("Santa and sleigh")
 if existing or not template then return existing end
 local scene=template:Clone()
 scene.Parent=winter
 return scene
end

return World
