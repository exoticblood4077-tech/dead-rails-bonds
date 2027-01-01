-- WheeliePackages v2 Real: Untitled Wheelie Game auto farm packages
-- Key: beamisfemboy | Execute in game in Real
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local KEY = "beamisfemboy"
local farming = false

local parent = LP:WaitForChild("PlayerGui")
if parent:FindFirstChild("WheeliePackages") then parent.WheeliePackages:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "WheeliePackages"
gui.ResetOnSpawn = false
gui.Parent = parent

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 240, 0, 170)
frame.Position = UDim2.new(0.5, -120, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
frame.Active = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local function label(text, y, size, color)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -20, 0, 24)
	l.Position = UDim2.new(0, 10, 0, y)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.Text = text
	l.TextSize = size
	l.TextColor3 = color
	l.Parent = frame
	return l
end

label("Wheelie Packages v1", 8, 15, Color3.fromRGB(255, 255, 255))
local status = label("Status: enter key", 34, 12, Color3.fromRGB(170, 170, 180))

local keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(1, -20, 0, 32)
keyBox.Position = UDim2.new(0, 10, 0, 62)
keyBox.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
keyBox.Font = Enum.Font.Gotham
keyBox.PlaceholderText = "Enter key"
keyBox.Text = ""
keyBox.TextSize = 13
keyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
keyBox.Parent = frame
Instance.new("UICorner", keyBox).CornerRadius = UDim.new(0, 7)

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(1, -20, 0, 38)
btn.Position = UDim2.new(0, 10, 0, 104)
btn.BackgroundColor3 = Color3.fromRGB(35, 145, 65)
btn.Font = Enum.Font.GothamBold
btn.Text = "Unlock"
btn.TextSize = 14
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Parent = frame
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

local function teleport(cf)
	local char = LP.Character
	if not char then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hum and hum.SeatPart then
		local vehicle = hum.SeatPart:FindFirstAncestorOfClass("Model")
		if vehicle then
			vehicle:PivotTo(cf + Vector3.new(0, 4, 0))
			return true
		end
	end
	if hrp then
		hrp.CFrame = cf + Vector3.new(0, 4, 0)
		return true
	end
	return false
end

local function findZone(kind)
	local best, bestScore = nil, -1
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") and obj.Transparency < 0.9 then
			local name = obj.Name:lower()
			local c = obj.Color
			local score = -1
			if kind == "drop" then
				if c.G > 0.55 and c.G > c.R + 0.15 and c.G > c.B + 0.15 then
					score = 1
					if name:find("deliver") or name:find("drop") or name:find("marker") or name:find("zone") or name:find("target") then score = 3 end
					if obj.Shape == Enum.PartType.Cylinder or obj.Size.Y < 2 then score += 1 end
				end
			else
				if name:find("package") or name:find("box") or name:find("post") or name:find("job") or name:find("pickup") or name:find("delivery") then
					score = 2
					if c.R > 0.6 and c.G < 0.4 and c.B < 0.4 then score = 4 end
					if obj.Shape == Enum.PartType.Cylinder or obj.Size.Y < 2 then score += 1 end
				end
			end
			if score > bestScore then
				bestScore = score
				best = obj
			end
		end
	end
	return best
end

local function clickKeepGoing()
	local pg = LP:FindFirstChild("PlayerGui")
	if not pg then return end
	for _, obj in ipairs(pg:GetDescendants()) do
		if obj:IsA("TextButton") and obj.Visible and obj.Text:lower():find("keep going") then
			local vim = game:GetService("VirtualInputManager")
			local pos = obj.AbsolutePosition + obj.AbsoluteSize / 2
			pcall(function()
				vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
				task.wait(0.05)
				vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
			end)
			return true
		end
	end
	return false
end

local function farmLoop()
	while farming do
		clickKeepGoing()
		local drop = findZone("drop")
		if drop then
			status.Text = "Status: teleporting to drop-off"
			teleport(drop.CFrame)
			task.wait(1.2)
		else
			local pickup = findZone("pickup")
			if pickup then
				status.Text = "Status: taking package job"
				teleport(pickup.CFrame)
				task.wait(1.5)
			else
				status.Text = "Status: job marker not found"
				task.wait(1)
			end
		end
		task.wait(0.4)
	end
	status.Text = "Status: stopped"
end

local unlocked = false
btn.MouseButton1Click:Connect(function()
	if not unlocked then
		if keyBox.Text == KEY then
			unlocked = true
			keyBox.Visible = false
			btn.Text = "Auto Farm Packages: OFF"
			status.Text = "Status: unlocked"
		else
			status.Text = "Status: wrong key"
		end
		return
	end
	farming = not farming
	btn.Text = farming and "Auto Farm Packages: ON" or "Auto Farm Packages: OFF"
	btn.BackgroundColor3 = farming and Color3.fromRGB(190, 40, 40) or Color3.fromRGB(35, 145, 65)
	if farming then task.spawn(farmLoop) end
end)
