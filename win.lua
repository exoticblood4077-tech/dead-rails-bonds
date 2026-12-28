-- Blur Win: TP to end + pull lever to win. Wrapper only.
local Players=game:GetService("Players") local RS=game:GetService("ReplicatedStorage")
local VIM=game:GetService("VirtualInputManager") local LP=Players.LocalPlayer
local genv=(getgenv and getgenv()) or _G
local function partOf(o) if o:IsA("BasePart") then return o end return o:FindFirstChildWhichIsA("BasePart",true) end
local function findLever()
	local best,bp,bz=nil,nil,-math.huge
	for _,o in workspace:GetDescendants() do
		local n=o.Name:lower()
		if (n:find("lever",1,true) or n:find("crank",1,true)) and (o:IsA("Model") or o:IsA("BasePart")) then
			local p=partOf(o) if p and p.Position.Z>bz then best,bp,bz=o,p,p.Position.Z end
		end
	end
	return best,bp
end
local function pull(o,p)
	local ch=LP.Character local hrp=ch and ch:FindFirstChild("HumanoidRootPart") if not hrp then return end
	hrp.CFrame=CFrame.new(p.Position+Vector3.new(0,3,5),p.Position) task.wait(0.6)
	local remote=RS:FindFirstChild("Packages") and RS.Packages:FindFirstChild("ActivateObjectClient")
	for i=1,6 do
		if remote then pcall(function() remote:FireServer(o) end) end
		for _,d in o:GetDescendants() do if d:IsA("ProximityPrompt") and genv.fireproximityprompt then pcall(genv.fireproximityprompt,d) end end
		pcall(function() VIM:SendKeyEvent(true,Enum.KeyCode.E,false,game) end) task.wait(1.5)
		pcall(function() VIM:SendKeyEvent(false,Enum.KeyCode.E,false,game) end) task.wait(0.5)
	end
end
task.spawn(function()
	for i=1,30 do
		local o,p=findLever()
		if o then print("[Blur Win] lever found, TP + pull") pull(o,p) print("[Blur Win] done") return end
		task.wait(1)
	end
	print("[Blur Win] lever not found - are you in game?")
end)
