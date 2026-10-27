-- Scenic meshes from Aerophagia's free Mountain model, Creator Store11386636281.
-- Templates are baked into ServerStorage; never download or execute a model at runtime.
local Scenery={Version=1,AssetId="11386636281"}
function Scenery.Upgrade(map,templates,api)
 api=api or {Instance=Instance,Vector3=Vector3,CFrame=CFrame,Enum=Enum,Color3=Color3}
 templates=templates or game:GetService("ServerStorage"):FindFirstChild("AlpineMountainTemplates")
 assert(templates and templates:FindFirstChild("PeakA") and templates:FindFirstChild("PeakB"),"Missing baked alpine mountain templates")
 local folder=api.Instance.new("Folder");folder.Name="VillageMountains"
 folder:SetAttribute("SceneryVersion",Scenery.Version);folder:SetAttribute("SourceAssetId",Scenery.AssetId)
 local ok,message=pcall(function()
  for i,definition in {{Template="PeakA",Name="Willow Spires",X=-235,Z=400,Scale=4.4,Yaw=12},{Template="PeakB",Name="Snowcap Summit",X=230,Z=435,Scale=4,Yaw=-18}} do
   local source=templates[definition.Template];assert(source:IsA("MeshPart"),"Mountain template must be a mesh")
   local peak=source:Clone();peak.Name=definition.Name;peak.Size=source.Size*definition.Scale
   peak.CFrame=api.CFrame.new(definition.X,peak.Size.Y/2-12,definition.Z)*api.CFrame.Angles(0,math.rad(definition.Yaw),0)*source.CFrame.Rotation
   peak.Anchored=true;peak.CanCollide=false;peak.CanTouch=false;peak.CanQuery=false;peak.CastShadow=false
   peak.RenderFidelity=api.Enum.RenderFidelity.Automatic
   peak:SetAttribute("ScenicMountain",true);peak.Parent=folder
  end
  -- Broad low foothills bury the stock meshes' flat bases and meet the garden banks.
  for _,side in {-1,1} do
   for _,d in {{X=140,Y=-20,Z=325,W=240,H=50,D=220},{X=265,Y=-35,Z=430,W=380,H=80,D=350},{X=285,Y=-52,Z=550,W=400,H=90,D=270}} do
    local hill=api.Instance.new("Part");hill.Name="Alpine foothill";local mesh=api.Instance.new("SpecialMesh");mesh.MeshType=api.Enum.MeshType.Sphere;mesh.Parent=hill
    hill.Size=api.Vector3.new(d.W,d.H,d.D);hill.CFrame=api.CFrame.new(side*d.X,d.Y,d.Z);hill.Color=api.Color3.fromRGB(91,118,66);hill.Material=api.Enum.Material.Grass
    hill.Anchored=true;hill.CanCollide=false;hill.CanTouch=false;hill.CanQuery=false;hill.CastShadow=false;hill.Parent=folder
   end
  end
 end)
 if not ok then folder:Destroy();error(message) end
 -- Replace only the old scenic wedges/backdrop, retaining all cliffs and walking barriers.
 local old=map:FindFirstChild("VillageMountains");if old then old:Destroy() end
 local landmarks=map:FindFirstChild("VillageLandmarks")
 if landmarks then for _,p in landmarks:GetChildren() do if p.Name=="Distant alpine peak" then p:Destroy() end end end
 folder.Parent=map
 return 2
end
return Scenery
