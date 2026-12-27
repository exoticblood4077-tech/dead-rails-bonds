-- Blur: wrapper only, original auto-bond loaded unchanged below.
local Players=game:GetService("Players") local RS=game:GetService("ReplicatedStorage")
local LP=Players.LocalPlayer local genv=(getgenv and getgenv()) or _G genv.autoexec=true
local SELF='loadstring(game:HttpGet("https://raw.githubusercontent.com/exoticblood4077-tech/dead-rails-bonds/main/blur.lua"))()'
local qt=genv.queue_on_teleport or genv.queueonteleport or (syn and syn.queue_on_teleport)
if qt then pcall(qt,SELF) end
if genv.__BlurUnload then pcall(genv.__BlurUnload) end
local pg=LP:WaitForChild("PlayerGui")
local gui=Instance.new("ScreenGui") gui.Name="BlurUI" gui.ResetOnSpawn=false
pcall(function() gui.Parent=(genv.gethui and genv.gethui()) or pg end) if not gui.Parent then gui.Parent=pg end
local fr=Instance.new("Frame") fr.Size=UDim2.new(0,240,0,118) fr.Position=UDim2.new(1,-255,0,15)
fr.BackgroundColor3=Color3.fromRGB(18,18,24) fr.BorderSizePixel=0 fr.Active=true fr.Draggable=true fr.Parent=gui
local uc=Instance.new("UICorner") uc.CornerRadius=UDim.new(0,10) uc.Parent=fr
local function lab(t,y,s,b) local l=Instance.new("TextLabel") l.Size=UDim2.new(1,-16,0,24) l.Position=UDim2.new(0,8,0,y) l.BackgroundTransparency=1 l.Text=t l.TextColor3=Color3.new(1,1,1) l.TextSize=s l.Font=b and Enum.Font.GothamBold or Enum.Font.Gotham l.TextXAlignment=Enum.TextXAlignment.Left l.Parent=fr return l end
lab("Blur",4,20,true)
local bl=lab("Bonds earned: detecting...",34,15) local ml=lab("Mode: detecting...",58,15) local dl=lab("Difficulty: detecting...",82,15)
local alive=true genv.__BlurUnload=function() alive=false gui:Destroy() end
local earned,last=0,nil
if genv.isfile and genv.readfile and genv.isfile("BlurBonds.txt") then local ok,d=pcall(genv.readfile,"BlurBonds.txt") if ok and d then local a,b=tostring(d):match("^(%-?%d+),(%-?%d+)$") earned,last=tonumber(a) or 0,tonumber(b) end end
local function save() if genv.writefile and last then pcall(genv.writefile,"BlurBonds.txt",earned..","..last) end end
local function findBonds() local best=nil for _,o in LP:GetDescendants() do if (o:IsA("IntValue") or o:IsA("NumberValue")) and o.Name:lower():find("bond",1,true) then if not best or o.Value>best then best=o.Value end end end return best end
local function findMode() local m,d=nil,nil for _,o in pg:GetDescendants() do if o:IsA("TextLabel") or o:IsA("TextButton") then local t=o.Text:lower() if t:find("nightmare",1,true) then d="Nightmare" end if t:find("classic",1,true) then m="Classic" end if not d and t:find("normal",1,true) then d="Normal" end end end return m,d end
task.spawn(function() while alive do local b=findBonds() if b then if last and b>last then earned+=b-last end last=b save() bl.Text="Bonds earned: "..earned.." (total "..b..")" end local m,d=findMode() if m then ml.Text="Mode: "..m end if d then dl.Text="Difficulty: "..d end if game.PlaceId==116495829188952 then if not m then ml.Text="Mode: Classic (joining)" end if not d then dl.Text="Difficulty: Nightmare (joining)" end end task.wait(1) end end)
if game.PlaceId==116495829188952 then task.spawn(function() local cp=RS:WaitForChild("Shared"):WaitForChild("CreatePartyClient") while true do local zones=workspace:FindFirstChild("TeleportZones") local ch=LP.Character local hrp=ch and ch:FindFirstChild("HumanoidRootPart") if zones and hrp then for _,zone in zones:GetChildren() do local zg=zone:FindFirstChild("BillboardGui",true) local label=zg and zg:FindFirstChild("StateLabel",true) if zone.Name=="TeleportZone" and label and label.Text=="Waiting for players..." then local cont=zone:FindFirstChild("ZoneContainer") if cont then hrp.CFrame=cont.CFrame task.wait(1) for _,o in pg:GetDescendants() do if o:IsA("TextButton") then local t=o.Text:lower() if t:find("nightmare",1,true) or t:find("classic",1,true) then if genv.firesignal then pcall(genv.firesignal,o.MouseButton1Click) end end end end task.wait(0.3) cp:FireServer({maxPlayers=1,gameMode="Nightmare",mode="Classic",difficulty="Nightmare",gamemode="NightmareClassic"}) return end end end end task.wait(0.5) end end) end
loadstring(game:HttpGet("https://raw.githubusercontent.com/afkar-gg/sc/refs/heads/main/auto-bond"))()
