-- V8 Pistons: 8 Piston blocks in a V (4 left bank, 4 right bank), connected on a base.
local Players=game:GetService("Players") local LP=Players.LocalPlayer
local char=LP.Character or LP.CharacterAdded:Wait() local hrp=char:WaitForChild("HumanoidRootPart")
local zones={black="BlackZone",blue="Really blueZone",green="CamoZone",red="Really redZone",white="WhiteZone",yellow="New YellerZone",magenta="MagentaZone"}
local zone=workspace:FindFirstChild(zones[LP.Team.Name] or "")
local function tool(n) return (LP.Backpack:FindFirstChild(n) or char:FindFirstChild(n)) end
local function findData(pat) for _,v in LP:WaitForChild("Data"):GetChildren() do if v.Name:lower():find(pat) then return v.Name,v.Value end end end
local origin=CFrame.new(math.floor(hrp.Position.X/2)*2, math.floor(hrp.Position.Y/2)*2+2, math.floor(hrp.Position.Z/2)*2) * CFrame.Angles(0,math.atan2(-hrp.CFrame.LookVector.X,-hrp.CFrame.LookVector.Z),0)
local function place(pat,cf)
 local name,id=findData(pat) if not name then warn("missing block",pat) return end
 local bt=tool("BuildingTool") if not bt then warn("no BuildingTool") return end
 local world=origin*cf
 pcall(function() bt.RF:InvokeServer(name,id,zone,zone and zone.CFrame:ToObjectSpace(world) or world,true,world,false) end)
 task.wait(0.15)
end
-- connected base spine
for i=-1,8 do place("metalblock",CFrame.new(0,0,i*2-8)) place("metalblock",CFrame.new(2,0,i*2-8)) place("metalblock",CFrame.new(-2,0,i*2-8)) end
-- 8 pistons: 4 per bank, angled 45deg in a V, connected to spine
for i=0,3 do
 local z=i*4-6
 place("piston",CFrame.new(-3,3,z)*CFrame.Angles(0,0,math.rad(45)))
 place("piston",CFrame.new(3,3,z)*CFrame.Angles(0,0,math.rad(-45)))
 place("metalrod",CFrame.new(-1.5,1.5,z)*CFrame.Angles(0,0,math.rad(45)))
 place("metalrod",CFrame.new(1.5,1.5,z)*CFrame.Angles(0,0,math.rad(-45)))
end
print("V8 pistons done")
