local HttpService = game:GetService("HttpService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")
local Workspace = game:GetService("Workspace")
local BASE = "http://127.0.0.1:3210"
local KEY = "StudioForgeSession"
local sessionId = plugin:GetSetting(KEY)

local toolbar = plugin:CreateToolbar("StudioForge")
local button = toolbar:CreateButton("StudioForge", "Connect StudioForge", "")
button.ClickableWhenViewportHidden = true
local info = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, true, false, 320, 190, 260, 150)
local widget = plugin:CreateDockWidgetPluginGuiAsync("StudioForgeConnect", info)
widget.Title = "StudioForge"
local frame = Instance.new("Frame"); frame.Size=UDim2.fromScale(1,1); frame.BackgroundColor3=Color3.fromRGB(25,29,40); frame.Parent=widget
local label = Instance.new("TextLabel"); label.Size=UDim2.new(1,-20,0,45); label.Position=UDim2.fromOffset(10,8); label.BackgroundTransparency=1; label.TextColor3=Color3.new(1,1,1); label.TextWrapped=true; label.Text="Start bridge/server.py on your PC, then enter its pairing code."; label.Parent=frame
local input = Instance.new("TextBox"); input.Size=UDim2.new(1,-20,0,36); input.Position=UDim2.fromOffset(10,60); input.PlaceholderText="6-digit pairing code"; input.Text=""; input.Parent=frame
local connect = Instance.new("TextButton"); connect.Size=UDim2.new(1,-20,0,36); connect.Position=UDim2.fromOffset(10,105); connect.Text="Connect"; connect.Parent=frame
local function call(method,path,body,headers)
 local h=headers or {}
 if body then h["Content-Type"]="application/json" end
 local r=HttpService:RequestAsync({Url=BASE..path,Method=method,Headers=h,Body=body and HttpService:JSONEncode(body) or nil})
 if not r.Success then error(r.Body) end
 return HttpService:JSONDecode(r.Body)
end
local function buildLobby(prompt,title)
 local recording=ChangeHistoryService:TryBeginRecording("StudioForge","Create starter lobby")
 local model=Instance.new("Model"); model.Name=(title~="" and title or "StudioForge Lobby"); model.Parent=Workspace
 local function part(name,size,pos,color,material,shape)
  local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Position=pos; p.Anchored=true; p.Color=color; p.Material=material or Enum.Material.SmoothPlastic; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth; if shape then p.Shape=shape end; p.Parent=model; return p
 end
 part("Lobby Floor",Vector3.new(64,2,64),Vector3.new(0,0,0),Color3.fromRGB(91,170,112),Enum.Material.Grass)
 part("Spawn Platform",Vector3.new(12,1,12),Vector3.new(0,1.5,0),Color3.fromRGB(111,194,255))
 part("Welcome Sign",Vector3.new(18,8,1),Vector3.new(0,7,-24),Color3.fromRGB(113,82,190))
 part("Left Boundary",Vector3.new(64,8,2),Vector3.new(-32,4,0),Color3.fromRGB(83,139,92))
 part("Right Boundary",Vector3.new(64,8,2),Vector3.new(32,4,0),Color3.fromRGB(83,139,92))
 part("Back Boundary",Vector3.new(2,8,64),Vector3.new(0,4,32),Color3.fromRGB(83,139,92))
 part("Front Boundary",Vector3.new(2,8,64),Vector3.new(0,4,-32),Color3.fromRGB(83,139,92))
 local t=string.lower(prompt)
 if string.find(t,"hill") or string.find(t,"heuvel") then
  for i=1,6 do local x=(i%2==0 and 1 or -1)*(18+math.floor(i/2)*3); local z=-18+i*6; part("Grass Hill "..i,Vector3.new(12,7,12),Vector3.new(x,3.5,z),Color3.fromRGB(77,145,82),Enum.Material.Grass,Enum.PartType.Ball) end
 end
 if string.find(t,"tree") or string.find(t,"boom") then
  for i=1,5 do local x=-22+i*10; part("Tree Trunk "..i,Vector3.new(2,7,2),Vector3.new(x,4,-19),Color3.fromRGB(112,75,45),Enum.Material.Wood); part("Tree Crown "..i,Vector3.new(8,8,8),Vector3.new(x,10,-19),Color3.fromRGB(63,150,79),Enum.Material.Grass,Enum.PartType.Ball) end
 end
 if recording then ChangeHistoryService:FinishRecording(recording,Enum.FinishRecordingOperation.Commit) end
 return "Starter lobby created ("..#model:GetChildren().." parts). Review it in Workspace."
end
connect.MouseButton1Click:Connect(function()
 label.Text="Connecting..."
 local ok,result=pcall(function() return call("POST","/api/pair",{pairCode=input.Text,placeId=tostring(game.PlaceId)}) end)
 if ok and result.sessionId then sessionId=result.sessionId; plugin:SetSetting(KEY,sessionId); label.Text="Connected. Leave Studio open to receive build requests."
 else label.Text="Connection failed. Check bridge and pairing code." end
end)
button.Click:Connect(function() widget.Enabled=not widget.Enabled end)
task.spawn(function()
 while true do task.wait(2)
  if sessionId then
   local ok,result=pcall(function() return call("GET","/api/next",nil,{["X-StudioForge-Session"]=sessionId}) end)
   if ok and result.job then
    local job=result.job; local built,message=pcall(function() return buildLobby(job.prompt or "",job.title or "") end)
    pcall(function() call("POST","/api/complete",{jobId=job.jobId,ok=built,message=built and message or tostring(message)}) end)
    label.Text=built and message or ("Build failed: "..tostring(message))
   elseif not ok then label.Text="Bridge offline. Restart bridge/server.py." end
  end
 end
end)
