-- Dead Rails fast auto-bonds v2: force-teleports to every area/outpost
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local genv = (getgenv and getgenv()) or _G
if genv.__DeadRailsBondsUnload then pcall(genv.__DeadRailsBondsUnload) end
local Config = { CollectDelay = 0.03, SegmentDelay = 0.25, TeleportHeight = 3, SegmentHeight = 250, RetryAfter = 2 }
local running, collected = false, 0
local connections, attempted = {}, {}
local function connect(s, fn) local c = s:Connect(fn) table.insert(connections, c) return c end
local function new(cls, props, parent) local o = Instance.new(cls) for k, v in props do o[k] = v end o.Parent = parent return o end
local gui = new("ScreenGui", { Name = "DeadRailsBondsUI", ResetOnSpawn = false, DisplayOrder = 999 }, PlayerGui)
local frame = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14), Size = UDim2.fromOffset(220, 132), BackgroundColor3 = Color3.fromRGB(18, 14, 12), BorderSizePixel = 0 }, gui)
new("UICorner", { CornerRadius = UDim.new(0, 12) }, frame)
new("UIStroke", { Color = Color3.fromRGB(212, 160, 60), Thickness = 1, Transparency = 0.3 }, frame)
local title = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(160, 22), Font = Enum.Font.GothamBold, Text = "Dead Rails Bonds", TextColor3 = Color3.fromRGB(245, 238, 225), TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left }, frame)
local closeBtn = new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = Color3.fromRGB(52, 40, 30), BorderSizePixel = 0, Font = Enum.Font.GothamBold, Text = "X", TextColor3 = Color3.fromRGB(245, 238, 225), TextSize = 15 }, frame)
new("UICorner", { CornerRadius = UDim.new(0, 7) }, closeBtn)
local actionBtn = new("TextButton", { Position = UDim2.fromOffset(12, 40), Size = UDim2.new(1, -24, 0, 36), BackgroundColor3 = Color3.fromRGB(92, 190, 110), BorderSizePixel = 0, Font = Enum.Font.GothamBold, Text = "Start", TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 15 }, frame)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, actionBtn)
local status = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 84), Size = UDim2.new(1, -24, 0, 38), Font = Enum.Font.Gotham, Text = "Bonds collected: 0", TextColor3 = Color3.fromRGB(205, 190, 165), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = true }, frame)
local function setStatus(extra) status.Text = "Bonds collected: " .. collected .. (extra and ("\n" .. extra) or "") end
local function setAction(text, color) actionBtn.Text = text TweenService:Create(actionBtn, TweenInfo.new(0.15), { BackgroundColor3 = color }):Play() end
do local dragging, dragStart, frameStart = false, nil, nil
connect(title.InputBegan, function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging, dragStart, frameStart = true, i.Position, frame.Position end end)
connect(UserInputService.InputChanged, function(i) if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then local d = i.Position - dragStart frame.Position = UDim2.new(frameStart.X.Scale, frameStart.X.Offset + d.X, frameStart.Y.Scale, frameStart.Y.Offset + d.Y) end end)
connect(UserInputService.InputEnded, function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end end) end
local function getRoot() local c = LocalPlayer.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function findRemote() local p = ReplicatedStorage:FindFirstChild("Packages") local r = p and p:FindFirstChild("ActivateObjectClient") if r then return r end for _, o in ReplicatedStorage:GetDescendants() do if (o:IsA("RemoteEvent") or o:IsA("RemoteFunction")) and o.Name:lower():find("activateobject") then return o end end end
local collectRemote = findRemote()
local function bondPart(b) if b:IsA("BasePart") then return b end return b:FindFirstChild("Part") or b.PrimaryPart or b:FindFirstChildWhichIsA("BasePart", true) end
local function isBond(o) if o.Name == "BondCalculated" then return false end local l = o.Name:lower() return l == "bond" or l:find("bond", 1, true) ~= nil end
local function findBonds(root) local bonds, seen = {}, {} local items = workspace:FindFirstChild("RuntimeItems") local containers = items and { items } or { workspace }
for _, container in containers do for _, o in container:GetChildren() do if isBond(o) and not seen[o] then local part = bondPart(o) if part then seen[o] = true table.insert(bonds, { obj = o, part = part, dist = (part.Position - root.Position).Magnitude }) end end end end
if #bonds == 0 and items then for _, o in workspace:GetDescendants() do if (o:IsA("Model") or o:IsA("BasePart")) and isBond(o) and not seen[o] and not (o.Parent and isBond(o.Parent)) then local part = bondPart(o) if part then seen[o] = true table.insert(bonds, { obj = o, part = part, dist = (part.Position - root.Position).Magnitude }) end end end end
table.sort(bonds, function(a, b) return a.dist < b.dist end) return bonds end
local function collectBond(bond, root) local part = bondPart(bond) if not part then return false end
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = CFrame.new(part.Position + Vector3.new(0, Config.TeleportHeight, 0))
pcall(function() part.CFrame = root.CFrame end)
if collectRemote then pcall(function() if collectRemote:IsA("RemoteFunction") then collectRemote:InvokeServer(bond) else collectRemote:FireServer(bond) end end) end
local prompt = bond:FindFirstChildOfClass("ProximityPrompt", true)
if prompt and genv.fireproximityprompt then pcall(genv.fireproximityprompt, prompt) end
if genv.firetouchinterest then pcall(genv.firetouchinterest, root, part, 0) pcall(genv.firetouchinterest, root, part, 1) end
return true end
local function equipBond() local c = LocalPlayer.Character local h = c and c:FindFirstChildOfClass("Humanoid") local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
if h and bp then for _, tool in bp:GetChildren() do if tool:IsA("Tool") and tool.Name:lower():find("bond", 1, true) then pcall(function() h:EquipTool(tool) end) end end end end
local function collectAll(root, label) for _ = 1, 3 do if not running then return end local bonds, did = findBonds(root), false
for _, entry in bonds do if not running then return end local last = attempted[entry.obj] if last and os.clock() - last < Config.RetryAfter and entry.obj.Parent then continue end attempted[entry.obj] = os.clock()
if collectBond(entry.obj, root) then did = true task.wait(Config.CollectDelay) if not entry.obj.Parent then collected += 1 equipBond() setStatus(label) end end end
if not did then break end task.wait(0.05) end end
local STRUCTURE_WORDS = { "town", "outpost", "bank", "castle", "fort", "tesla", "house", "building", "sheriff", "church", "saloon", "station" }
local function structuresNear(position, radius) local found, seen = {}, {}
for _, obj in workspace:GetDescendants() do if obj:IsA("Model") and not seen[obj] then local lower = obj.Name:lower()
for _, word in STRUCTURE_WORDS do if lower:find(word, 1, true) then local ok, pivot = pcall(function() return obj:GetPivot() end)
if ok and (pivot.Position - position).Magnitude <= radius then seen[obj] = true table.insert(found, { obj = obj, position = pivot.Position }) end break end end end end
table.sort(found, function(a, b) return (a.position - position).Magnitude < (b.position - position).Magnitude end) return found end
local function orderedSegments() local folder = workspace:FindFirstChild("RailSegments") if not folder then return {} end
local ordered, seen, current = {}, {}, folder:FindFirstChild("RailSegment") or folder:GetChildren()[1]
while current and not seen[current] do seen[current] = true table.insert(ordered, current) local nxt = current:FindFirstChild("NextTrack") current = nxt and nxt.Value or nil end
for _, segment in folder:GetChildren() do if not seen[segment] then table.insert(ordered, segment) end end return ordered end
local function farmLoop() local segments = orderedSegments()
if #segments == 0 then setStatus("No rail areas found. Join a run first.") running = false setAction("Start", Color3.fromRGB(92, 190, 110)) return end
for index, segment in segments do if not running then break end local root = getRoot() if not root then task.wait(0.5) root = getRoot() if not root then break end end
root.Anchored = true local label = "Area " .. index .. "/" .. #segments local guide = segment:FindFirstChild("Guide")
if guide and guide:IsA("BasePart") then root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = CFrame.new(guide.Position + Vector3.new(0, Config.SegmentHeight, 0))
setStatus(label .. " - loading area...") task.wait(Config.SegmentDelay) collectAll(root, label .. " - collecting...")
for _, structure in structuresNear(guide.Position, 1200) do if not running then break end
root.AssemblyLinearVelocity = Vector3.zero root.CFrame = CFrame.new(structure.position + Vector3.new(0, 15, 0))
setStatus(label .. " - " .. structure.obj.Name) task.wait(0.15) collectAll(root, label .. " - " .. structure.obj.Name) end end end
local root = getRoot() if root then root.Anchored = false end
if running then running = false setAction("Start", Color3.fromRGB(92, 190, 110)) setStatus("Done. Every area checked.") end end
local function stop() running = false local root = getRoot() if root then root.Anchored = false end setAction("Start", Color3.fromRGB(92, 190, 110)) setStatus("Stopped.") end
local function unload() running = false local root = getRoot() if root then root.Anchored = false end
for _, c in connections do pcall(function() c:Disconnect() end) end table.clear(connections)
if gui then gui:Destroy() end if genv.__DeadRailsBondsUnload == unload then genv.__DeadRailsBondsUnload = nil end end
genv.__DeadRailsBondsUnload = unload
connect(closeBtn.MouseButton1Click, unload)
connect(actionBtn.MouseButton1Click, function() if running then stop() else running = true table.clear(attempted) setAction("Stop", Color3.fromRGB(220, 70, 80)) setStatus("Collecting...") task.spawn(farmLoop) end end)
setStatus("Press Start in Dead Rails.")
