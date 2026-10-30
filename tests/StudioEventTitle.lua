-- CLIENT-only title/camera fixture; discard Play afterwards.
local m=workspace.MiningValley;local gate=m:FindFirstChild('Halloween gate',true);local gui=gate['Event title anchor'].EventTitle;local title=gui.Title
local cam=workspace.CurrentCamera;cam.CameraType=Enum.CameraType.Scriptable;cam.CFrame=CFrame.lookAt(Vector3.new(0,10,40),Vector3.new(0,27,0))
for _,words in {'HALLOWEEN EVENT','MINING VALLEY'} do title.Text=words;task.wait(.2);assert(title.TextFits and gui.Size.X.Offset<=cam.ViewportSize.X,'Event title cropped');assert(gui.Size.X.Offset>=math.min(gui:GetAttribute('TitleWidth') or 650,(cam.ViewportSize.X-24)*(gui:GetAttribute('TitleWidth') or 650)/650)-1);print('PASS event title',words,'viewport',cam.ViewportSize,'title',gui.Size.X.Offset) end
