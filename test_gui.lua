--// TEST GUI - 20 dong - chay cai nay de kiem tra executor co hien GUI duoc khong
print("=== TEST GUI BAT DAU ===")

local Players = game:GetService("Players")
local LP = Players.LocalPlayer

-- thu CoreGui truoc
local parent, pname = nil, "?"
local ok, cg = pcall(function() return game:GetService("CoreGui") end)
print("1. GetService CoreGui:", ok, tostring(cg))
if ok and cg then
    local probe = Instance.new("Folder")
    local ok2 = pcall(function() probe.Parent = cg end)
    print("2. Gan vao CoreGui:", ok2, "Parent that =", tostring(probe.Parent))
    if ok2 and probe.Parent then parent, pname = cg, "CoreGui" end
    pcall(function() probe:Destroy() end)
end

if not parent then
    parent = LP:WaitForChild("PlayerGui", 5)
    pname = "PlayerGui"
    print("3. Fallback PlayerGui:", tostring(parent))
end

print("4. Dung noi dat:", pname)

local sg = Instance.new("ScreenGui")
sg.Name = "TESTGUI_12345"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 9999
sg.Enabled = true
sg.Parent = parent

local f = Instance.new("Frame")
f.Name = "TestBox"
f.Size = UDim2.fromOffset(300, 120)
f.Position = UDim2.new(0.5, -150, 0.4, -60)
f.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
f.BorderSizePixel = 0
f.Visible = true
f.Parent = sg

local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.new(1, 0, 1, 0)
lbl.BackgroundTransparency = 1
lbl.Font = Enum.Font.GothamBold
lbl.TextSize = 18
lbl.TextColor3 = Color3.new(1, 1, 1)
lbl.Text = "GUI HOAT DONG!\nDung o: " .. pname
lbl.Parent = f

print("5. ScreenGui Parent =", tostring(sg.Parent and sg.Parent:GetFullName() or "NIL - THAT BAI"))
print("6. Frame Visible =", f.Visible, "| AbsSize =", tostring(f.AbsoluteSize))
print("=== NEU BAN THAY HOP DO -> GUI OK. NEU KHONG -> EXECUTOR CHAN GUI ===")
