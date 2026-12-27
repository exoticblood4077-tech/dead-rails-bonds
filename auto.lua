-- Wrapper only: original auto-bond code is loaded unchanged below.
-- Added: (1) auto-execute on teleport, (2) lobby auto Nightmare Classic, 1 player.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local genv = (getgenv and getgenv()) or _G
genv.autoexec = true
local SELF = 'loadstring(game:HttpGet("https://raw.githubusercontent.com/exoticblood4077-tech/dead-rails-bonds/main/auto.lua"))()'
local queueTeleport = genv.queue_on_teleport or genv.queueonteleport or (syn and syn.queue_on_teleport)
if queueTeleport then pcall(queueTeleport, SELF) end
if game.PlaceId == 116495829188952 then task.spawn(function()
local createParty = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatePartyClient")
while true do local zones = workspace:FindFirstChild("TeleportZones") local character = LocalPlayer.Character local hrp = character and character:FindFirstChild("HumanoidRootPart")
if zones and hrp then for _, zone in zones:GetChildren() do local gui = zone:FindFirstChild("BillboardGui", true) local label = gui and gui:FindFirstChild("StateLabel", true)
if zone.Name == "TeleportZone" and label and label.Text == "Waiting for players..." then local container = zone:FindFirstChild("ZoneContainer")
if container then hrp.CFrame = container.CFrame task.wait(1)
local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
if playerGui then for _, obj in playerGui:GetDescendants() do if obj:IsA("TextButton") then local text = obj.Text:lower()
if text:find("nightmare", 1, true) or text:find("classic", 1, true) then if genv.firesignal then pcall(genv.firesignal, obj.MouseButton1Click) end end end end end
task.wait(0.3)
createParty:FireServer({ maxPlayers = 1, gameMode = "Nightmare", mode = "Classic", difficulty = "Nightmare", gamemode = "NightmareClassic" })
return end end end end task.wait(0.5) end end) end
loadstring(game:HttpGet("https://raw.githubusercontent.com/afkar-gg/sc/refs/heads/main/auto-bond"))()
