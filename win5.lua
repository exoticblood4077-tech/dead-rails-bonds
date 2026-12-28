-- Win5: mount horse, FLY to end (no teleport), pull lever.
local Players=game:GetService("Players") local RS=game:GetService("ReplicatedStorage")
local VIM=game:GetService("VirtualInputManager") local LP=Players.LocalPlayer
local genv=(getgenv and getgenv()) or _G
local pg=LP:WaitForChild("PlayerGui")
local gui=Instance.new("ScreenGui") gui.Name="WinUI" gui.ResetOnSpawn=false gui.Parent=pg
local fr=Instance.new("Frame") fr.Size=UDim2.new(0,320,0,70) fr.Position=UDim2.new(0,15,0,15)
fr.BackgroundColor3=Color3.fromRGB(18,18,24) fr.BorderSizePixel=0 fr.Active=true fr.Draggable=true fr.Parent=gui
local sl=Instance.new("TextLabel") sl.Size=UDim2.new(1,-16,1,-10) sl.Position=UDim2.new(0,8,0,5)
sl.BackgroundTransparency=1 sl.Text="Win: starting..." sl.TextColor3=Color3.new(1,1,1) sl.TextSize=15
sl.Font=Enum.Font.GothamBold sl.TextWrapped=true sl.Parent=fr
local function partOf(o) if o:IsA("BasePart") then return o end return o:FindFirstChildWhichIsA("BasePart",true) end
local function hrp() local ch=LP.Character return ch and ch:FindFirstChild("HumanoidRootPart") end
local function hum() local ch=LP.Character return ch and ch:FindFirstChildOfClass("Humanoid") end
local function findThing(word,far)
	local best,bp,bz=nil,nil,far and 0 or math.huge
	for _,o in workspace:GetDescendants() do
		if o.Name:lower():find(word,1,true) and (o:IsA("Model") or o:IsA("BasePart")) then
			local p=partOf(o) local h=hrp()
			if p and h then local d=far and math.abs(p.Position.Z) or (p.Position-h.Position).Magnitude
				if (far and d>bz) or (not far and d<bz) then best,bp,bz=o,p,d end end
		end
	end
	return best,bp
end
local function interact(o,p)
	local h=hrp() if not h then return end
	h.CFrame=CFrame.new(p.Position+Vector3.new(0,3,5),p.Position) task.wait(0.5)
	local remote=RS:FindFirstChild("Packages") and RS.Packages:FindFirstChild("ActivateObjectClient")
	if remote then pcall(function() remote:FireServer(o) end) end
	for _,d in o:GetDescendants() do if d:IsA("ProximityPrompt") and genv.fireproximityprompt then pcall(genv.fireproximityprompt,d) end end
	pcall(function() VIM:SendKeyEvent(true,Enum.KeyCode.E,false,game) end) task.wait(1.2)
	pcall(function() VIM:SendKeyEvent(false,Enum.KeyCode.E,false,game) end)
end
local function flyTo(target,speed)
	-- fly the seat/horse (or character) smoothly, no teleport
	local h=hum() local root=(h and h.SeatPart) or hrp() if not root then return false end
	local bv=Instance.new("BodyVelocity") bv.MaxForce=Vector3.new(1e6,1e6,1e6) bv.Parent=root
	local bg=Instance.new("BodyGyro") bg.MaxTorque=Vector3.new(1e6,1e6,1e6) bg.P=1e5 bg.Parent=root
	local t0=os.clock()
	while os.clock()-t0<180 do
		local cur=root.Position local dest=target+Vector3.new(0,25,0)
		local diff=dest-cur
		if diff.Magnitude<40 then break end
		bv.Velocity=diff.Unit*math.min(speed,diff.Magnitude*2)
		bg.CFrame=CFrame.lookAt(cur,Vector3.new(dest.X,cur.Y,dest.Z))
		sl.Text="Win: flying to end... "..math.floor(diff.Magnitude).." studs left"
		task.wait(0.1)
	end
	bv.Velocity=Vector3.new(0,-10,0) task.wait(1) bv:Destroy() bg:Destroy()
	return true
end
task.spawn(function()
	sl.Text="Win: opening crate..."
	for i=1,10 do local o,p=findThing("crate") if o then interact(o,p) task.wait(1) else break end end
	sl.Text="Win: getting on horse..."
	for i=1,30 do
		local h=hum() if h and h.SeatPart then break end
		local o,p=findThing("horse") if o then interact(o,p) end task.wait(0.5)
	end
	local h=hum() sl.Text=(h and h.SeatPart) and "Win: on horse, flying..." or "Win: no horse, flying on foot..."
	local lever,lp=findThing("lever",true)
	local target
	if lp then target=lp.Position else
		local _,gp=findThing("guide",true) target=gp and gp.Position
	end
	if not target then sl.Text="Win: cant find end. Tell Muse." return end
	flyTo(target,220)
	for i=1,20 do
		lever,lp=findThing("lever",true) or findThing("crank",true)
		if lever then break end task.wait(1)
	end
	if not lever then sl.Text="Win: at end, lever NOT found." return end
	sl.Text="Win: pulling lever..."
	for i=1,8 do interact(lever,lp) task.wait(0.5) end
	sl.Text="Win: hiding in wall..."
	local h=hrp() if h then
		for _,part in (LP.Character and LP.Character:GetDescendants() or {}) do if part:IsA("BasePart") then part.CanCollide=false end end
		h.CFrame=CFrame.new(h.Position+Vector3.new(0,-6,0))
		h.Anchored=true
	end
	sl.Text="Win: done, hidden in wall"
end)
