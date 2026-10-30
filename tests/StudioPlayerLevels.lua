-- SERVER Studio Play. Synthetic player attributes/characters; no real XP or respawn.
assert(game:GetService('RunService'):IsStudio())
local source=game.ServerScriptService.PlayerLevels.Source
local module=Instance.new('ModuleScript');module.Name='PlayerLevelAcceptance';module.Parent=game.ServerScriptService
module.Source=[==[
local attrs=Instance.new('Folder');attrs:SetAttribute('XP',0);attrs:SetAttribute('ProfileReady',true)
local changed=Instance.new('BindableEvent')
local function character()
 local c=Instance.new('Model');c.Name='LevelFixture';c.Parent=workspace;local head=Instance.new('Part');head.Name='Head';head.Anchored=true;head.Position=Vector3.new(0,-1000,0);head.Parent=c;return c
end
local p={Character=character(),CharacterAdded=changed.Event}
function p:GetAttribute(n)return attrs:GetAttribute(n)end
function p:GetAttributeChangedSignal(n)return attrs:GetAttributeChangedSignal(n)end
local added=Instance.new('BindableEvent')
local Players={PlayerAdded=added.Event,GetPlayers=function()return {p}end}
]==]..source:gsub('local Players=game:GetService%("Players"%)','')..[==[
return {Player=p,Attrs=attrs,Changed=changed,Added=added,Character=character}
]==]
local f=require(module);task.wait(.1)
local function check(level)
 task.wait(.1);local b=f.Player.Character.Head.PlayerLevel
 assert(b.Level.Text=='Level '..level,'Level text');assert(b.Enabled,'Profile ready');assert(b.AlwaysOnTop,'Visible overhead')
end
check(1)
for rank=1,3 do f.Attrs:SetAttribute("WealthCrown",rank);task.wait(.1);local crown=f.Player.Character.Head.WealthCrown3D;assert(crown:GetAttribute("Rank")==rank and #crown:GetChildren()>50,"Missing 3D crown");for _,part in crown:GetChildren() do assert(part:IsA("BasePart") and not part.CanCollide and part.Massless and part:FindFirstChildOfClass("WeldConstraint"),"Safe welded crown") end end
f.Attrs:SetAttribute("WealthCrown",0);task.wait(.1);assert(not f.Player.Character.Head:FindFirstChild("WealthCrown3D"))
local P=require(game.ReplicatedStorage.Mining.Progression)
f.Attrs:SetAttribute('XP',P.XPForLevel(37));check(37)
f.Player.Character.Head:Destroy();local head=Instance.new('Part');head.Name='Head';head.Parent=f.Player.Character;check(37)
local old=f.Player.Character;f.Player.Character=f.Character();f.Changed:Fire(f.Player.Character);check(37);old:Destroy()
f.Attrs:SetAttribute('ProfileReady',false);task.wait(.1);assert(not f.Player.Character.Head.PlayerLevel.Enabled)
f.Player.Character:Destroy();f.Attrs:Destroy();f.Changed:Destroy();f.Added:Destroy();module:Destroy()
print('PASS actual overhead level script: XP update, replaced avatar head, respawn and profile-ready guard')
