-- Blur7 Nightmare x2: wrapper only, original auto-bond loaded unchanged at the end.
-- Fix: picks Nightmare in English AND Russian (Кошмар, +100%), verifies x2, then Solo + Start.
local Players=game:GetService("Players") local RS=game:GetService("ReplicatedStorage")
local VIM=game:GetService("VirtualInputManager")
local LP=Players.LocalPlayer local genv=(getgenv and getgenv()) or _G genv.autoexec=true
local SELF='loadstring(game:HttpGet("https://raw.githubusercontent.com/exoticblood4077-tech/dead-rails-bonds/main/blur7.lua"))()'
local qt=genv.queue_on_teleport or genv.queueonteleport or (syn and syn.queue_on_teleport)
if qt then pcall(qt,SELF) end
if genv.__BlurUnload then pcall(genv.__BlurUnload) end
local pg=LP:WaitForChild("PlayerGui")
local gui=Instance.new("ScreenGui") gui.Name="BlurUI" gui.ResetOnSpawn=false
pcall(function() gui.Parent=(genv.gethui and genv.gethui()) or pg end) if not gui.Parent then gui.Parent=pg end
local fr=Instance.new("Frame") fr.Size=UDim2.new(0,260,0,142) fr.Position=UDim2.new(1,-275,0,15)
fr.BackgroundColor3=Color3.fromRGB(18,18,24) fr.BorderSizePixel=0 fr.Active=true fr.Draggable=true fr.Parent=gui
local uc=Instance.new("UICorner") uc.CornerRadius=UDim.new(0,10) uc.Parent=fr
local function lab(t,y,s,b) local l=Instance.new("TextLabel") l.Size=UDim2.new(1,-16,0,24) l.Position=UDim2.new(0,8,0,y) l.BackgroundTransparency=1 l.Text=t l.TextColor3=Color3.new(1,1,1) l.TextSize=s l.Font=b and Enum.Font.GothamBold or Enum.Font.Gotham l.TextXAlignment=Enum.TextXAlignment.Left l.Parent=fr return l end
lab("Blur7",4,20,true)
local bl=lab("Bonds earned: detecting...",34,15) local ml=lab("Mode: Classic",58,15) local dl=lab("Difficulty: Nightmare x2 (picking)",82,15) local sl=lab("Status: starting...",106,15)
local alive=true genv.__BlurUnload=function() alive=false gui:Destroy() end
local earned,last=0,nil
if genv.isfile and genv.readfile and genv.isfile("BlurBonds.txt") then local ok,d=pcall(genv.readfile,"BlurBonds.txt") if ok and d then local a,b=tostring(d):match("^(%-?%d+),(%-?%d+)$") earned,last=tonumber(a) or 0,tonumber(b) end end
local function save() if genv.writefile and last then pcall(genv.writefile,"BlurBonds.txt",earned..","..last) end end
task.spawn(function() while alive do local best=nil for _,o in LP:GetDescendants() do if (o:IsA("IntValue") or o:IsA("NumberValue")) and o.Name:lower():find("bond",1,true) then if not best or o.Value>best then best=o.Value end end end if best then if last and best>last then earned+=best-last end last=best save() bl.Text="Bonds earned: "..earned.." (total "..best..")" end task.wait(1) end end)
local function allText(o) local t="" if o:IsA("TextButton") or o:IsA("TextLabel") then t=o.Text end for _,d in o:GetDescendants() do if d:IsA("TextLabel") or d:IsA("TextButton") then t=t.." "..d.Text end end return t end
local function clickBtn(o) local inset=game:GetService("GuiService"):GetGuiInset() local pos=o.AbsolutePosition+o.AbsoluteSize/2+inset pcall(function() VIM:SendMouseButtonEvent(pos.X,pos.Y,0,true,game,1) end) task.wait(0.15) pcall(function() VIM:SendMouseButtonEvent(pos.X,pos.Y,0,false,game,1) end) task.wait(0.7) end
local function findAndClick(words) local best=nil for _,o in pg:GetDescendants() do if o:IsA("GuiButton") and o.Visible and o.AbsoluteSize.X>10 then local t=allText(o):lower() for _,w in words do if t:find(w,1,true) then if not best or o.AbsoluteSize.X*o.AbsoluteSize.Y<best.AbsoluteSize.X*best.AbsoluteSize.Y then best=o end end end end end if best then clickBtn(best) return true end return false end
local function rewardsText() for _,o in ipairs(pg:GetDescendants()) do if o:IsA("TextLabel") and o.Visible then local t=o.Text:lower() if t:find("reward",1,true) or t:find("наград",1,true) then local out=o.Text if o.Parent then for _,c in ipairs(o.Parent:GetDescendants()) do if c:IsA("TextLabel") then out=out.." | "..c.Text end end end return out end end end return "no rewards label" end
local function nightmareConfirmed() local r=rewardsText():lower() return (r:find("x2",1,true) or r:find("×2",1,true)) and not r:find("x1",1,true) end
local function lobbyFlow()
	sl.Text="Status: opening run settings..."
	local ok=false
	for attempt=1,6 do
		if nightmareConfirmed() then ok=true break end
		if not findAndClick({"кошмар","nightmare"}) then
			findAndClick({"настройки бега","run settings","extreme","обычный","normal","x1,5","x1.5","×1,5","×1.5"}) task.wait(0.8)
			findAndClick({"кошмар","nightmare"})
		end
		task.wait(0.8)
		if nightmareConfirmed() then ok=true break end
		sl.Text="Status: retry "..attempt.." rewards="..rewardsText()
	end
	if not ok then sl.Text="Status: STOPPED rewards="..rewardsText() dl.Text="Difficulty: NOT Nightmare - stopped" return end
	sl.Text="Status: Nightmare x2 confirmed, starting" dl.Text="Difficulty: Nightmare x2"
	findAndClick({"соло","solo"}) task.wait(0.5)
	findAndClick({"начало","start","play"}) task.wait(2)
	-- fallback: old zone + party remote if still in lobby
	if game.PlaceId==116495829188952 then
		local zones=workspace:FindFirstChild("TeleportZones") local ch=LP.Character local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
		if zones and hrp then for _,zone in zones:GetChildren() do local zg=zone:FindFirstChild("BillboardGui",true) local label=zg and zg:FindFirstChild("StateLabel",true) if zone.Name=="TeleportZone" and label and (label.Text=="Waiting for players..." or label.Text:find("игрок")) then local cont=zone:FindFirstChild("ZoneContainer") if cont then hrp.CFrame=cont.CFrame task.wait(1) findAndClick({"кошмар","nightmare"}) local cp=RS:FindFirstChild("Shared") and RS.Shared:FindFirstChild("CreatePartyClient") if cp then cp:FireServer({maxPlayers=1,difficulty="Nightmare",gameMode="Classic",mode="Classic"}) end return end end end end
	end
end
local function partOf(o) if o:IsA("BasePart") then return o end if o:IsA("Model") then return o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart",true) end return o:FindFirstChildWhichIsA("BasePart",true) end
local function findThing(word) for _,root in {workspace:FindFirstChild("RuntimeItems"),workspace} do if root then for _,o in root:GetDescendants() do if o.Name:lower():find(word,1,true) and (o:IsA("Model") or o:IsA("BasePart")) then local p=partOf(o) if p then return o,p end end end end end return nil end
local function interact(o,p)
	local ch=LP.Character local hrp=ch and ch:FindFirstChild("HumanoidRootPart") if not hrp or not p then return end
	hrp.CFrame=CFrame.new(p.Position+Vector3.new(0,3,6),p.Position) task.wait(0.4)
	local cam=workspace.CurrentCamera if cam then cam.CameraType=Enum.CameraType.Scriptable cam.CFrame=CFrame.new(hrp.Position+Vector3.new(0,4,8),p.Position) end
	local remote=RS:FindFirstChild("Packages") and RS.Packages:FindFirstChild("ActivateObjectClient")
	if remote then pcall(function() remote:FireServer(o) end) end
	for _,d in o:GetDescendants() do if d:IsA("ProximityPrompt") and genv.fireproximityprompt then pcall(genv.fireproximityprompt,d) end end
	pcall(function() VIM:SendKeyEvent(true,Enum.KeyCode.E,false,game) end) task.wait(1.2)
	pcall(function() VIM:SendKeyEvent(false,Enum.KeyCode.E,false,game) end)
	if cam then cam.CameraType=Enum.CameraType.Custom end
end
if game.PlaceId==116495829188952 then task.spawn(lobbyFlow)
elseif game.PlaceId==70876832253163 then
	sl.Text="Status: opening crate..."
	for i=1,16 do local o,p=findThing("crate") if o then interact(o,p) break end task.wait(0.5) end
	sl.Text="Status: mounting horse..."
	for i=1,20 do local ch=LP.Character local hum=ch and ch:FindFirstChildOfClass("Humanoid") if hum and hum.SeatPart then sl.Text="Status: on horse, farming" break end local o,p=findThing("horse") if o then interact(o,p) end task.wait(0.5) end
	if sl.Text~="Status: on horse, farming" then sl.Text="Status: farming" end
end
loadstring(game:HttpGet("https://raw.githubusercontent.com/afkar-gg/sc/refs/heads/main/auto-bond"))()
