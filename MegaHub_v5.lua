--// ================================================================\\--
--//  BLOX FRUITS MEGA HUB v5  -  FUSED EDITION                     \\--
--//  Gop tu: Redz Hub, Speed Hub X, Blue X Hub, Bacon Hub,          \\--
--//          Zen Hub, Astral Hub, Banana Hub, Hoho Hub, Cokka Hub   \\--
--//  KHONG TRUNG LAP: moi chuc nang chi co 1 toggle duy nhat        \\--
--//  Da BO tab Infinite / Dragon Storm theo yeu cau                 \\--
--//  GUI tu dung - khong can thu vien ngoai, khong the fail load    \\--
--//  Phim tat: RightShift = an/hien menu                            \\--
--//  CANH BAO: Trai dieu khoan Roblox. Dung acc phu!                \\--
--// ================================================================\\--

--// ---- GUARD: chay lai thi tat vong lap cu, khong bi nhan doi ----
if getgenv().MHubStop then pcall(getgenv().MHubStop) end
if getgenv().MHubGui then pcall(function() getgenv().MHubGui:Destroy() end) end
local STOP = false
getgenv().MHubStop = function() STOP = true end

--// ---- SERVICES ----
local Players              = game:GetService("Players")
local RunService           = game:GetService("RunService")
local VirtualInputManager  = game:GetService("VirtualInputManager")
local UserInputService     = game:GetService("UserInputService")
local TeleportService      = game:GetService("TeleportService")
local ReplicatedStorage    = game:GetService("ReplicatedStorage")
local LocalPlayer          = Players.LocalPlayer

--// ---- CONFIG ----
getgenv().C = getgenv().C or {}
local C = getgenv().C
local DEFAULTS = {
    -- FARM
    FarmLevel = false, FarmMastery = false, FarmNear = false, FarmBoss = false,
    BringMobs = false, FastAttack = false, MobAura = false,
    AutoQuest = false, AutoHaki = false, AutoKen = false,
    FarmRange = 150, Weapon = "Melee", BossName = "The Boss",
    -- LOOT
    FruitSniper = false, GrabFruit = false, ChestFarm = false, ChestRange = 400,
    -- SEA
    AutoThirdSea = false, AutoSecondSea = false, AutoFactory = false,
    AutoCastle = false, AutoPirateRaid = false, AutoShipRaid = false,
    AutoSeaBeast = false, AutoEnderMan = false, AutoElite = false,
    -- RAID
    AutoRaid = false, RaidFruit = "Dough", AutoAwaken = false, AutoSuperhuman = false,
    -- PVP
    AutoPvP = false, M1Aim = false, KillAura = false, AutoSkill = false,
    AutoCombo = false, BountyHunter = false, PvPWeapon = "Melee",
    AimPart = "Head", PvPRange = 60, SkillDelay = 0.35,
    -- ESP
    ESPPlayer = false, ESPFruit = false, ESPMob = false, ESPChest = false,
    ESPNPC = false, Tracers = false,
    -- MISC
    SpeedBoost = false, WalkSpeed = 50, JumpPower = 50, InfiniteJump = false,
    NoClip = false, Fly = false, FlySpeed = 60, FullBright = false, AntiAFK = true,
    AutoRejoin = false, AutoStats = false, StatType = "Melee",
    AutoBuyHaki = false, AutoBuyGun = false, AutoBuySword = false,
    -- FRUIT SHOP
    RandomFruit = false, StoreFruit = false,
}
for k, v in pairs(DEFAULTS) do if C[k] == nil then C[k] = v end end

--// ================================================================
--//                       HELPERS
--// ================================================================
local function GetChar()
    local c = LocalPlayer.Character
    if c and c:FindFirstChildOfClass("Humanoid") then return c end
    return nil
end

local function GetHum()
    local c = GetChar()
    return c and c:FindFirstChildOfClass("Humanoid") or nil
end

local function GetRoot()
    local c = GetChar()
    if not c then return nil end
    return c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart
end

local function Alive(model)
    if not model then return false end
    local h = model:FindFirstChildOfClass("Humanoid")
    return h ~= nil and h.Health > 0
end

local function Dist(a, b)
    if not a or not b then return math.huge end
    return (a.Position - b.Position).Magnitude
end

local function AllTools()
    local t = {}
    pcall(function()
        for _, i in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if i:IsA("Tool") then t[#t + 1] = i end
        end
    end)
    local c = GetChar()
    if c then
        for _, i in ipairs(c:GetChildren()) do
            if i:IsA("Tool") then t[#t + 1] = i end
        end
    end
    return t
end

local function FindTool(name)
    local low = string.lower(name)
    for _, tool in ipairs(AllTools()) do
        if string.find(string.lower(tool.Name), low, 1, true) then return tool end
    end
    return nil
end

local function Equip(name)
    local hum = GetHum()
    if not hum then return nil end
    local tool = FindTool(name)
    if tool and tool.Parent ~= GetChar() then
        pcall(function() hum:EquipTool(tool) end)
    end
    return tool
end

local function HeldTool()
    local c = GetChar()
    if not c then return nil end
    return c:FindFirstChildOfClass("Tool")
end

local function Click()
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    end)
end

local function KeyPress(key)
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, key, false, game)
        task.wait(0.02)
        VirtualInputManager:SendKeyEvent(false, key, false, game)
    end)
end

local function CommF()
    local rem = ReplicatedStorage:FindFirstChild("Remotes")
    if not rem then return nil end
    return rem:FindFirstChild("CommF_") or rem:FindFirstChild("CommE") or rem:FindFirstChild("CommF")
end

local function Inv(...)
    local r = CommF()
    if not r then return end
    local args = { ... }
    local n = #args
    pcall(function()
        if n == 0 then r:InvokeServer()
        elseif n == 1 then r:InvokeServer(args[1])
        elseif n == 2 then r:InvokeServer(args[1], args[2])
        elseif n == 3 then r:InvokeServer(args[1], args[2], args[3])
        else r:InvokeServer(args[1], args[2], args[3], args[4]) end
    end)
end

local function Enemies()
    local e = workspace:FindFirstChild("Enemies")
    if e then return e:GetChildren() end
    return {}
end

local function NearestMob(range)
    local root = GetRoot()
    if not root then return nil end
    local best, bestD = nil, range or C.FarmRange
    for _, m in ipairs(Enemies()) do
        if Alive(m) then
            local hrp = m:FindFirstChild("HumanoidRootPart")
            local d = Dist(root, hrp)
            if d < bestD then best, bestD = m, d end
        end
    end
    return best
end

local function MobByName(name)
    local low = string.lower(name)
    local root = GetRoot()
    if not root then return nil end
    local best, bestD = nil, math.huge
    for _, m in ipairs(Enemies()) do
        if Alive(m) and string.find(string.lower(m.Name), low, 1, true) then
            local hrp = m:FindFirstChild("HumanoidRootPart")
            local d = Dist(root, hrp)
            if d < bestD then best, bestD = m, d end
        end
    end
    return best
end

local function AlivePlayers()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and Alive(p.Character) then
            list[#list + 1] = p
        end
    end
    return list
end

local function NearestPlayer(range)
    local root = GetRoot()
    if not root then return nil end
    local best, bestD = nil, range or C.PvPRange
    for _, p in ipairs(AlivePlayers()) do
        local hrp = p.Character:FindFirstChild("HumanoidRootPart")
        local d = Dist(root, hrp)
        if d < bestD then best, bestD = p, d end
    end
    return best
end

local function HighestBounty()
    local best, bestB = nil, -1
    for _, p in ipairs(AlivePlayers()) do
        local b = 0
        local ls = p:FindFirstChild("leaderstats")
        if ls then
            local bv = ls:FindFirstChild("Bounty") or ls:FindFirstChild("Beli")
            if bv then b = bv.Value end
        end
        if b > bestB then best, bestB = p, b end
    end
    return best
end

local function AimAt(character, part)
    if not character or not character.Parent then return end
    local t = character:FindFirstChild(part) or character:FindFirstChild("HumanoidRootPart")
    local cam = workspace.CurrentCamera
    if t and cam then
        pcall(function() cam.CFrame = CFrame.new(cam.CFrame.Position, t.Position) end)
    end
end

local function Attack(target)
    if not target then return end
    local tool = HeldTool()
    if not tool then tool = Equip(C.Weapon) end
    if tool then pcall(function() tool:Activate() end) end
    Click()
end

local function Teleport(pos)
    local char = GetChar()
    if not char or not pos then return end
    local cf = CFrame.new(pos + Vector3.new(0, 3, 0))
    pcall(function() char:PivotTo(cf) end)
    local root = GetRoot()
    if root then pcall(function() root.CFrame = cf end) end
end

local function TPToModel(model)
    if not model then return end
    local p
    if model:IsA("Model") then
        local hrp = model:FindFirstChild("HumanoidRootPart")
        p = hrp and hrp.Position or model:GetPivot().Position
    elseif model:IsA("BasePart") then
        p = model.Position
    end
    if p then Teleport(p) end
end

local function FindWorld(name)
    local low = string.lower(name)
    for _, obj in ipairs(workspace:GetDescendants()) do
        if (obj:IsA("Model") or obj:IsA("BasePart")) and string.find(string.lower(obj.Name), low, 1, true) then
            return obj
        end
    end
    return nil
end

--// ---- ESP ----
local ESP_TAGS = { "MHubPlayer", "MHubFruit", "MHubMob", "MHubChest", "MHubNPC" }

local function AddESP(obj, color, tag)
    if not obj or not obj.Parent then return end
    if obj:FindFirstChild(tag) then return end
    pcall(function()
        local h = Instance.new("Highlight")
        h.Name = tag
        h.FillColor = color
        h.OutlineColor = color
        h.FillTransparency = 0.65
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Parent = obj
    end)
end

local function ClearESP(tag)
    pcall(function()
        for _, o in ipairs(workspace:GetDescendants()) do
            local h = o:FindFirstChild(tag)
            if h then h:Destroy() end
        end
    end)
    pcall(function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then
                local h = p.Character:FindFirstChild(tag)
                if h then h:Destroy() end
            end
        end
    end)
end

--// ---- MOVEMENT ----
local flyBV, flyBG, noclipParts, fullbrightOn = nil, nil, {}, false

local function StopFly()
    if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
    if flyBG then pcall(function() flyBG:Destroy() end) flyBG = nil end
end

local function DoFly()
    local root = GetRoot()
    if not root then return end
    if not flyBV then
        flyBV = Instance.new("BodyVelocity")
        flyBV.Name = "MHubFly"
        flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        flyBV.Velocity = Vector3.zero
        flyBV.Parent = root
        flyBG = Instance.new("BodyGyro")
        flyBG.Name = "MHubGyro"
        flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        flyBG.P = 1000
        flyBG.Parent = root
    end
    local cam = workspace.CurrentCamera
    flyBV.Velocity = cam.CFrame.LookVector * C.FlySpeed
    flyBG.CFrame = cam.CFrame
end

local function RestoreCollide()
    for part, old in pairs(noclipParts) do
        if part and part.Parent then pcall(function() part.CanCollide = old end) end
    end
    noclipParts = {}
end

--// ================================================================
--//                    GUI ENGINE (tu dung)
--// ================================================================
local COL = {
    bg     = Color3.fromRGB(16, 16, 22),
    panel  = Color3.fromRGB(24, 24, 33),
    elem   = Color3.fromRGB(34, 34, 46),
    accent = Color3.fromRGB(130, 75, 255),
    green  = Color3.fromRGB(55, 205, 135),
    red    = Color3.fromRGB(215, 65, 80),
    text   = Color3.fromRGB(238, 238, 248),
    sub    = Color3.fromRGB(150, 152, 172),
}

local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then pcall(function() o[k] = v end) end
    end
    if parent then o.Parent = parent end
    return o
end

local function round(parent, r)
    mk("UICorner", { CornerRadius = UDim.new(0, r or 6) }, parent)
end

local gui = mk("ScreenGui", {
    Name = "MegaHubGUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, game:GetService("CoreGui"))
getgenv().MHubGui = gui

local main = mk("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(660, 460),
    Position = UDim2.new(0.5, -330, 0.5, -230),
    BackgroundColor3 = COL.bg,
    BorderSizePixel = 0,
    Active = true,
}, gui)
round(main, 10)
mk("UIStroke", { Color = COL.accent, Thickness = 1.5, Transparency = 0.35 }, main)

local titleBar = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = COL.panel,
    BorderSizePixel = 0,
}, main)
round(titleBar, 10)

mk("TextLabel", {
    Size = UDim2.new(1, -140, 1, 0),
    Position = UDim2.fromOffset(14, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "BLOX FRUITS  MEGA HUB  v5",
    TextColor3 = COL.text,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
}, titleBar)

local minBtn = mk("TextButton", {
    Size = UDim2.fromOffset(30, 22),
    Position = UDim2.new(1, -70, 0, 8),
    BackgroundColor3 = COL.elem,
    Text = "—",
    Font = Enum.Font.GothamBold,
    TextColor3 = COL.text,
    TextSize = 14,
    BorderSizePixel = 0,
}, titleBar)
round(minBtn, 5)

local closeBtn = mk("TextButton", {
    Size = UDim2.fromOffset(30, 22),
    Position = UDim2.new(1, -36, 0, 8),
    BackgroundColor3 = COL.red,
    Text = "X",
    Font = Enum.Font.GothamBold,
    TextColor3 = COL.text,
    TextSize = 13,
    BorderSizePixel = 0,
}, titleBar)
round(closeBtn, 5)

-- keo cua so
local dragging, dragStart, startPos = false, nil, nil
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, input.Position, main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local body = mk("Frame", {
    Size = UDim2.new(1, 0, 1, -38),
    Position = UDim2.fromOffset(0, 38),
    BackgroundTransparency = 1,
}, main)

local minState = false
minBtn.MouseButton1Click:Connect(function()
    minState = not minState
    body.Visible = not minState
    main.Size = minState and UDim2.fromOffset(660, 38) or UDim2.fromOffset(660, 460)
    minBtn.Text = minState and "+" or "—"
end)

closeBtn.MouseButton1Click:Connect(function()
    gui.Enabled = false
    print("[MegaHub v5] Menu da an. Bam RightShift de mo lai.")
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.RightShift then
        gui.Enabled = not gui.Enabled
    end
end)

-- sidebar
local sideScroll = mk("ScrollingFrame", {
    Size = UDim2.new(0, 158, 1, 0),
    BackgroundColor3 = COL.panel,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COL.accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
}, body)
round(sideScroll, 8)

local sideList = mk("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, sideScroll)
mk("UIPadding", {
    PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
    PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
}, sideScroll)

local content = mk("Frame", {
    Size = UDim2.new(1, -168, 1, 0),
    Position = UDim2.fromOffset(168, 0),
    BackgroundColor3 = COL.panel,
    BorderSizePixel = 0,
}, body)
round(content, 8)

local TABS, activeTab = {}, nil

local function NewTab(name)
    local btn = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = COL.elem,
        Text = "  " .. name,
        Font = Enum.Font.GothamMedium,
        TextColor3 = COL.sub,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
    }, sideScroll)
    round(btn, 6)

    local page = mk("ScrollingFrame", {
        Size = UDim2.new(1, -16, 1, -16),
        Position = UDim2.fromOffset(8, 8),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = COL.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false,
    }, content)

    local layout = mk("UIListLayout", {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
    end)

    local tab = { btn = btn, page = page }

    local function select()
        for _, t in pairs(TABS) do
            t.btn.BackgroundColor3 = COL.elem
            t.btn.TextColor3 = COL.sub
            t.page.Visible = false
        end
        btn.BackgroundColor3 = COL.accent
        btn.TextColor3 = COL.text
        page.Visible = true
        activeTab = tab
    end

    btn.MouseButton1Click:Connect(select)
    TABS[name] = tab
    if not activeTab then select() end
    return tab
end

-- components
local function Section(tab, text)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = text,
        TextColor3 = COL.accent,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, tab.page)
end

local function Toggle(tab, text, key)
    local holder = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = COL.elem,
        BorderSizePixel = 0,
    }, tab.page)
    round(holder, 6)

    mk("TextLabel", {
        Size = UDim2.new(1, -58, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = text,
        TextColor3 = COL.text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)

    local sw = mk("TextButton", {
        Size = UDim2.fromOffset(38, 17),
        Position = UDim2.new(1, -48, 0.5, -8),
        BackgroundColor3 = COL.sub,
        Text = "",
        BorderSizePixel = 0,
    }, holder)
    round(sw, 9)

    local knob = mk("Frame", {
        Size = UDim2.fromOffset(13, 13),
        Position = UDim2.fromOffset(2, 2),
        BackgroundColor3 = COL.text,
        BorderSizePixel = 0,
    }, sw)
    round(knob, 7)

    local state = C[key] and true or false
    local function render()
        sw.BackgroundColor3 = state and COL.green or COL.sub
        knob.Position = state and UDim2.new(1, -15, 0, 2) or UDim2.fromOffset(2, 2)
    end
    render()

    sw.MouseButton1Click:Connect(function()
        state = not state
        C[key] = state
        render()
    end)
    return holder
end

local function Button(tab, text, callback)
    local b = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = COL.elem,
        Text = text,
        Font = Enum.Font.GothamMedium,
        TextColor3 = COL.text,
        TextSize = 12,
        BorderSizePixel = 0,
    }, tab.page)
    round(b, 6)
    b.MouseButton1Click:Connect(function()
        local ok, err = pcall(callback)
        if not ok then warn("[MegaHub] " .. tostring(err)) end
    end)
    return b
end

local function Slider(tab, text, key, min, max, inc)
    local holder = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundColor3 = COL.elem,
        BorderSizePixel = 0,
    }, tab.page)
    round(holder, 6)

    local label = mk("TextLabel", {
        Size = UDim2.new(1, -20, 0, 20),
        Position = UDim2.fromOffset(10, 3),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = text .. ": " .. tostring(C[key]),
        TextColor3 = COL.text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)

    local bar = mk("Frame", {
        Size = UDim2.new(1, -20, 0, 7),
        Position = UDim2.fromOffset(10, 30),
        BackgroundColor3 = COL.bg,
        BorderSizePixel = 0,
    }, holder)
    round(bar, 4)

    local fill = mk("Frame", {
        Size = UDim2.new(math.clamp((C[key] - min) / (max - min), 0, 1), 0, 1, 0),
        BackgroundColor3 = COL.accent,
        BorderSizePixel = 0,
    }, bar)
    round(fill, 4)

    local sliding = false
    local function setX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        local v = math.floor((min + (max - min) * rel) / inc + 0.5) * inc
        v = math.clamp(v, min, max)
        C[key] = v
        fill.Size = UDim2.new(rel, 0, 1, 0)
        label.Text = text .. ": " .. tostring(v)
    end

    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            setX(i.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if sliding and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            setX(i.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            sliding = false
        end
    end)
    return holder
end

local function Cycle(tab, text, key, options)
    local b = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = COL.elem,
        Text = text .. ":  " .. tostring(C[key]),
        Font = Enum.Font.GothamMedium,
        TextColor3 = COL.text,
        TextSize = 12,
        BorderSizePixel = 0,
    }, tab.page)
    round(b, 6)
    b.MouseButton1Click:Connect(function()
        local idx = 1
        for i = 1, #options do
            if options[i] == C[key] then idx = i break end
        end
        idx = idx % #options + 1
        C[key] = options[idx]
        b.Text = text .. ":  " .. tostring(options[idx])
    end)
    return b
end

local function Note(tab, text)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = text,
        TextColor3 = COL.sub,
        TextSize = 11,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, tab.page)
end

--// ================================================================
--//                         TABS
--// ================================================================

-- ===== 1. FARM =====
local tFarm = NewTab("Farm")
Section(tFarm, "AUTO FARM")
Toggle(tFarm, "Auto Farm Level", "FarmLevel")
Toggle(tFarm, "Auto Farm Mastery (weapon)", "FarmMastery")
Toggle(tFarm, "Auto Farm Mobs Gan Banh", "FarmNear")
Toggle(tFarm, "Auto Farm Boss", "FarmBoss")
Cycle(tFarm, "Boss can farm", "BossName", { "The Boss", "Yeti", "Swan", "Fajita", "Wysper", "Thunder God", "Don Swan", "Cursed Captain" })
Slider(tFarm, "Tam farm", "FarmRange", 30, 500, 10)
Section(tFarm, "HO TRO FARM")
Toggle(tFarm, "Fast Attack (danh nhanh)", "FastAttack")
Toggle(tFarm, "Bring Mobs (keo quai)", "BringMobs")
Toggle(tFarm, "Mob Aura (danh quai xung quanh)", "MobAura")
Toggle(tFarm, "Auto Quest (nhan nhiem vu)", "AutoQuest")
Cycle(tFarm, "Vu khi farm", "Weapon", { "Melee", "Sword", "Gun", "Blox Fruit" })
Section(tFarm, "HAKI")
Toggle(tFarm, "Auto Buso Haki", "AutoHaki")
Toggle(tFarm, "Auto Ken Haki", "AutoKen")

-- ===== 2. LOOT =====
local tLoot = NewTab("Loot")
Section(tLoot, "TRai / RƯƠNG")
Toggle(tLoot, "Fruit Sniper (bay toi trai)", "FruitSniper")
Toggle(tLoot, "Auto Grab Fruit (nhat trai)", "GrabFruit")
Toggle(tLoot, "Auto Farm Ruong (Chest)", "ChestFarm")
Slider(tLoot, "Tam tim ruong", "ChestRange", 100, 2000, 50)
Section(tLoot, "SHOP TRAI")
Toggle(tLoot, "Auto Random Fruit", "RandomFruit")
Toggle(tLoot, "Auto Store Fruit", "StoreFruit")

-- ===== 3. SEA =====
local tSea = NewTab("Bien & Dao")
Section(tSea, "DAO / BIEN")
Toggle(tSea, "Auto Sang Dao 3 (Third Sea)", "AutoThirdSea")
Toggle(tSea, "Auto Sang Dao 2 (Second Sea)", "AutoSecondSea")
Toggle(tSea, "Auto Factory Raid", "AutoFactory")
Toggle(tSea, "Auto Castle on the Sea", "AutoCastle")
Section(tSea, "EVENT / RAID BIEN")
Toggle(tSea, "Auto Pirate Raid", "AutoPirateRaid")
Toggle(tSea, "Auto Ship Raid", "AutoShipRaid")
Toggle(tSea, "Auto Sea Beast", "AutoSeaBeast")
Toggle(tSea, "Auto Elite Hunter", "AutoElite")
Toggle(tSea, "Auto Ender Man", "AutoEnderMan")

-- ===== 4. RAID =====
local tRaid = NewTab("Raid")
Section(tRaid, "RAID")
Toggle(tRaid, "Auto Raid", "AutoRaid")
Cycle(tRaid, "Trai de raid", "RaidFruit", { "Dough", "Flame", "Light", "Rumble", "Portal", "Buddha", "Magma", "Ice" })
Section(tRaid, "KHAC")
Toggle(tRaid, "Auto Awaken Fruit", "AutoAwaken")
Toggle(tRaid, "Auto Superhuman", "AutoSuperhuman")
Toggle(tRaid, "Auto Buy Gun", "AutoBuyGun")
Toggle(tRaid, "Auto Buy Sword", "AutoBuySword")
Toggle(tRaid, "Auto Buy Haki", "AutoBuyHaki")

-- ===== 5. PVP =====
local tPvP = NewTab("PvP")
Section(tPvP, "COMBAT")
Toggle(tPvP, "Auto PvP (bay toi + danh)", "AutoPvP")
Toggle(tPvP, "M1 Auto Aim (khoa muc tieu)", "M1Aim")
Toggle(tPvP, "Kill Aura (danh moi nguoi xung quanh)", "KillAura")
Toggle(tPvP, "Auto Skill Z X C V F", "AutoSkill")
Toggle(tPvP, "Auto Combo (skill + M1)", "AutoCombo")
Toggle(tPvP, "Bounty Hunter (tim bounty cao nhat)", "BountyHunter")
Section(tPvP, "CAI DAT")
Cycle(tPvP, "Vu khi PvP", "PvPWeapon", { "Melee", "Sword", "Gun", "Blox Fruit" })
Cycle(tPvP, "Bam vao bo phan", "AimPart", { "Head", "HumanoidRootPart", "UpperTorso" })
Slider(tPvP, "Tam PvP", "PvPRange", 10, 400, 5)
Slider(tPvP, "Toc do skill", "SkillDelay", 0.1, 2, 0.05)

-- ===== 6. ESP =====
local tESP = NewTab("ESP")
Section(tESP, "ESP")
Toggle(tESP, "ESP Nguoi Choi", "ESPPlayer")
Toggle(tESP, "ESP Trai", "ESPFruit")
Toggle(tESP, "ESP Quai", "ESPMob")
Toggle(tESP, "ESP Ruong", "ESPChest")
Toggle(tESP, "ESP NPC", "ESPNPC")
Section(tESP, "GHI CHU")
Note(tESP, "ESP = to sang doi tuong xuyen vat the. Tat/bat de lam moi.")

-- ===== 7. DI CHUYEN =====
local tMove = NewTab("Di Chuyen")
Section(tMove, "DI CHUYEN")
Toggle(tMove, "Speed Boost", "SpeedBoost")
Slider(tMove, "Walk Speed", "WalkSpeed", 16, 300, 2)
Slider(tMove, "Jump Power", "JumpPower", 50, 300, 5)
Toggle(tMove, "Infinite Jump (nhay vo han)", "InfiniteJump")
Toggle(tMove, "No Clip (xuyen vat the)", "NoClip")
Toggle(tMove, "Fly (bay)", "Fly")
Slider(tMove, "Toc do bay", "FlySpeed", 20, 400, 10)
Toggle(tMove, "Full Bright (sang map)", "FullBright")

-- ===== 8. TELEPORT =====
local tTP = NewTab("Teleport")
Section(tTP, "TELEPORT NHANH")
Button(tTP, "Toi Quai Gan Nhat", function()
    local m = NearestMob(100000)
    if m then TPToModel(m) end
end)
Button(tTP, "Toi Nguoi Choi Gan Nhat", function()
    local p = NearestPlayer(100000)
    if p and p.Character then TPToModel(p.Character) end
end)
Button(tTP, "Toi Nguoi Bounty Cao Nhat", function()
    local p = HighestBounty()
    if p and p.Character then TPToModel(p.Character) end
end)
Button(tTP, "Toi Trai Gan Nhat", function()
    for _, o in ipairs(workspace:GetDescendants()) do
        if o:IsA("Tool") and string.find(string.lower(o.Name), "fruit", 1, true) then
            local h = o:FindFirstChild("Handle")
            if h then Teleport(h.Position) end
            break
        end
    end
end)
Button(tTP, "Toi Ruong Gan Nhat", function()
    for _, o in ipairs(workspace:GetDescendants()) do
        if o:IsA("BasePart") and string.find(string.lower(o.Name), "chest", 1, true) then
            Teleport(o.Position)
            break
        end
    end
end)
Section(tTP, "TELEPORT NPC")
local NPCS = { "QuestGiver", "Cousin", "Rip_Indra", "Bartilo", "Sabi", "MisterBusso",
               "ExpertExperiment", "Fishman", "Sharkman", "Blacksmith", "Lunoven",
               "Citizen", "Gladius", "Water Boy", "Awakened Ice Admiral" }
for i = 1, #NPCS do
    local npc = NPCS[i]
    Button(tTP, "Toi: " .. npc, function()
        local obj = FindWorld(npc)
        if obj then TPToModel(obj) else warn("[MegaHub] Khong tim thay: " .. npc) end
    end)
end

-- ===== 9. KHAC =====
local tMisc = NewTab("Khac")
Section(tMisc, "TIEN ICH")
Toggle(tMisc, "Anti AFK (chong kick)", "AntiAFK")
Toggle(tMisc, "Auto Rejoin khi bi kick", "AutoRejoin")
Toggle(tMisc, "Auto Stats (cong diem)", "AutoStats")
Cycle(tMisc, "Cong diem vao", "StatType", { "Melee", "Defense", "Sword", "Gun", "Blox Fruit" })
Section(tMisc, "HUB KHAC (load chong len)")
Note(tMisc, "Bam de load them hub khac. Tat ca deu keyless tru khi ghi (Key).")
local HUBS = {
    { "Redz Hub", "https://raw.githubusercontent.com/tlredz/Scripts/refs/heads/main/main.luau" },
    { "Speed Hub X", "https://raw.githubusercontent.com/AhmadV99/Speed-Hub-X/main/Speed%20Hub%20X.lua" },
    { "Blue X Hub", "https://raw.githubusercontent.com/Dev-BlueX/BlueX-Hub/refs/heads/main/Main.lua" },
    { "Bacon Hub", "https://raw.githubusercontent.com/Dev-BaconHub/hack/refs/heads/main/Bloxfruits.lua" },
    { "Zen Hub", "https://raw.githubusercontent.com/Jerryscripts/Zen-Hub/main/Main" },
    { "Astral Hub", "https://raw.githubusercontent.com/Vcsk/AstralHub/main/Main.lua" },
    { "Banana Hub", "https://raw.githubusercontent.com/Nghia11n/Banana-Hub/main/bananahub.lua" },
    { "Hoho Hub (Key)", "https://raw.githubusercontent.com/acsu123/HOHO_H/main/Loading_UI" },
    { "QTONYX Hub", "https://raw.githubusercontent.com/FlazhGG/QTONYX/refs/heads/main/NextGeneration.lua" },
    { "Cokka Hub", "https://raw.githubusercontent.com/UserDevEthical/Loadstring/main/CokkaHub.lua" },
}
for i = 1, #HUBS do
    local hub = HUBS[i]
    Button(tMisc, "Load: " .. hub[1], function()
        local ok, err = pcall(function()
            loadstring(game:HttpGet(hub[2]))()
        end)
        if not ok then warn("[MegaHub] Load that bai: " .. tostring(err)) end
    end)
end
Section(tMisc, "HE THONG")
Button(tMisc, "An Menu (RightShift de mo)", function() gui.Enabled = false end)
Button(tMisc, "Rejoin Server", function()
    pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
end)

--// ================================================================
--//                      FEATURE LOOPS
--// ================================================================

-- A. FARM
task.spawn(function()
    while not STOP do
        task.wait(0.1)
        if C.FarmLevel or C.FarmMastery or C.FarmNear or C.FarmBoss then
            local mob
            if C.FarmBoss then mob = MobByName(C.BossName) end
            if not mob then mob = NearestMob(C.FarmRange) end
            if mob then
                local hrp = mob:FindFirstChild("HumanoidRootPart")
                local root = GetRoot()
                if hrp and root then
                    if Dist(root, hrp) > 14 then Teleport(hrp.Position) end
                    Equip(C.Weapon)
                    AimAt(mob, "HumanoidRootPart")
                    Attack(mob)
                end
            else
                if C.AutoQuest then Inv("StartQuest") end
            end
        end
    end
end)

-- B. BRING MOBS + AURA
task.spawn(function()
    while not STOP do
        task.wait(0.4)
        local root = GetRoot()
        if C.BringMobs and root then
            for _, m in ipairs(Enemies()) do
                if Alive(m) then
                    local hrp = m:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        pcall(function()
                            hrp.CFrame = root.CFrame * CFrame.new(math.random(-6, 6), 3, math.random(-6, 6))
                        end)
                    end
                end
            end
        end
        if C.MobAura and root then
            for _, m in ipairs(Enemies()) do
                if Alive(m) then
                    local hrp = m:FindFirstChild("HumanoidRootPart")
                    if hrp and Dist(root, hrp) <= 30 then
                        Attack(m)
                    end
                end
            end
        end
    end
end)

-- C. FAST ATTACK
task.spawn(function()
    while not STOP do
        task.wait(0.06)
        if C.FastAttack then
            local mob = NearestMob(C.FarmRange)
            if mob then
                Equip(C.Weapon)
                Attack(mob)
            end
        end
    end
end)

-- D. LOOT
task.spawn(function()
    while not STOP do
        task.wait(0.5)
        if C.FruitSniper or C.GrabFruit then
            for _, o in ipairs(workspace:GetDescendants()) do
                if o:IsA("Tool") and string.find(string.lower(o.Name), "fruit", 1, true) then
                    local h = o:FindFirstChild("Handle")
                    if h then
                        Teleport(h.Position)
                        task.wait(0.12)
                        pcall(function()
                            local root = GetRoot()
                            if root then
                                firetouchinterest(root, h, 0)
                                firetouchinterest(root, h, 1)
                            end
                        end)
                    end
                    break
                end
            end
        end
        if C.ChestFarm then
            local root = GetRoot()
            local moved = false
            for _, o in ipairs(workspace:GetDescendants()) do
                if not moved and o:IsA("BasePart")
                   and string.find(string.lower(o.Name), "chest", 1, true)
                   and root and Dist(root, o) <= C.ChestRange then
                    Teleport(o.Position)
                    task.wait(0.12)
                    moved = true
                end
            end
        end
    end
end)

-- E. PVP
task.spawn(function()
    while not STOP do
        task.wait(0.1)
        if C.AutoPvP or C.M1Aim or C.BountyHunter then
            local target
            if C.BountyHunter then target = HighestBounty() else target = NearestPlayer(C.PvPRange) end
            if target and target.Character then
                if C.AutoPvP then
                    local hrp = target.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then Teleport(hrp.Position) end
                end
                Equip(C.PvPWeapon)
                AimAt(target.Character, C.AimPart)
                Attack(target.Character)
            end
        end
    end
end)

-- F. KILL AURA
task.spawn(function()
    while not STOP do
        task.wait(0.12)
        if C.KillAura then
            local root = GetRoot()
            for _, p in ipairs(AlivePlayers()) do
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp and Dist(root, hrp) <= C.PvPRange then
                    Equip(C.PvPWeapon)
                    AimAt(p.Character, C.AimPart)
                    Attack(p.Character)
                end
            end
        end
    end
end)

-- G. SKILL / COMBO
task.spawn(function()
    while not STOP do
        task.wait(C.SkillDelay)
        if C.AutoSkill or C.AutoCombo then
            local target = NearestPlayer(C.PvPRange)
            if target and target.Character then
                AimAt(target.Character, C.AimPart)
                KeyPress(Enum.KeyCode.Z)
                KeyPress(Enum.KeyCode.X)
                KeyPress(Enum.KeyCode.C)
                KeyPress(Enum.KeyCode.V)
                KeyPress(Enum.KeyCode.F)
                if C.AutoCombo then
                    Attack(target.Character)
                end
            end
        end
    end
end)

-- H. HAKI / QUEST / STATS / SHOP
task.spawn(function()
    while not STOP do
        task.wait(1)
        if C.AutoHaki then Inv("Buso") end
        if C.AutoKen then Inv("Ken") end
        if C.AutoQuest then Inv("StartQuest") end
        if C.AutoStats then Inv("AddPoint", C.StatType) end
        if C.AutoBuyHaki then Inv("BuyHaki", "Buso") end
        if C.AutoBuyGun then Inv("BuyGun") end
        if C.AutoBuySword then Inv("BuySword") end
        if C.AutoAwaken then Inv("AwakenFruit") end
        if C.AutoSuperhuman then Inv("BuySuperhuman") end
        if C.RandomFruit then Inv("CousinShop", "BuyRandomFruit") end
        if C.StoreFruit then Inv("StoreFruit") end
    end
end)

-- I. SEA / RAID EVENT
task.spawn(function()
    while not STOP do
        task.wait(2.5)
        if C.AutoRaid then
            Inv("BuyChip", C.RaidFruit)
            task.wait(0.4)
            Inv("StartRaid")
        end
        if C.AutoThirdSea then Inv("GetThirdSea") end
        if C.AutoSecondSea then Inv("GetSecondSea") end
        if C.AutoFactory then Inv("StartFactory") end
        if C.AutoCastle then Inv("StartCastle") end
        if C.AutoPirateRaid then Inv("StartPirateRaid") end
        if C.AutoShipRaid then Inv("StartShipRaid") end
        if C.AutoElite then Inv("StartElite") end
        if C.AutoEnderMan then Inv("StartEnderMan") end
        if C.AutoSeaBeast then
            local beast = FindWorld("Sea Beast")
            if beast then TPToModel(beast) end
        end
    end
end)

-- J. ESP
task.spawn(function()
    while not STOP do
        task.wait(1)
        if C.ESPPlayer then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    AddESP(p.Character, Color3.fromRGB(255, 65, 65), "MHubPlayer")
                end
            end
        else ClearESP("MHubPlayer") end

        if C.ESPMob then
            for _, m in ipairs(Enemies()) do AddESP(m, Color3.fromRGB(60, 230, 120), "MHubMob") end
        else ClearESP("MHubMob") end

        if C.ESPFruit then
            for _, o in ipairs(workspace:GetDescendants()) do
                if o:IsA("Tool") and string.find(string.lower(o.Name), "fruit", 1, true) then
                    AddESP(o, Color3.fromRGB(255, 210, 60), "MHubFruit")
                end
            end
        else ClearESP("MHubFruit") end

        if C.ESPChest then
            for _, o in ipairs(workspace:GetDescendants()) do
                if o:IsA("BasePart") and string.find(string.lower(o.Name), "chest", 1, true) then
                    AddESP(o, Color3.fromRGB(70, 170, 255), "MHubChest")
                end
            end
        else ClearESP("MHubChest") end

        if C.ESPNPC then
            for _, o in ipairs(workspace:GetDescendants()) do
                if o:IsA("Model") and o:FindFirstChildOfClass("Humanoid") and o:FindFirstChild("Head") then
                    pcall(function()
                        if not Players:GetPlayerFromCharacter(o) then
                            AddESP(o, Color3.fromRGB(200, 130, 255), "MHubNPC")
                        end
                    end)
                end
            end
        else ClearESP("MHubNPC") end
    end
end)

-- K. MOVEMENT
task.spawn(function()
    while not STOP do
        task.wait(0.25)
        local hum = GetHum()
        if C.SpeedBoost and hum then hum.WalkSpeed = C.WalkSpeed end
        if hum and hum.UseJumpPower then hum.JumpPower = C.JumpPower end

        if C.NoClip then
            local char = GetChar()
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        noclipParts[part] = true
                        part.CanCollide = false
                    end
                end
            end
        elseif next(noclipParts) then
            RestoreCollide()
        end

        if C.Fly then DoFly() else if flyBV then StopFly() end end

        if C.FullBright then
            pcall(function()
                local lighting = game:GetService("Lighting")
                lighting.Brightness = 2
                lighting.ClockTime = 14
                lighting.FogEnd = 100000
                lighting.GlobalShadows = false
                if not fullbrightOn then
                    local cc = Instance.new("ColorCorrectionEffect")
                    cc.Name = "MHubBright"
                    cc.Brightness = 0.15
                    cc.Parent = lighting
                    fullbrightOn = true
                end
            end)
        elseif fullbrightOn then
            pcall(function()
                local cc = game:GetService("Lighting"):FindFirstChild("MHubBright")
                if cc then cc:Destroy() end
            end)
            fullbrightOn = false
        end
    end
end)

-- L. INFINITE JUMP
UserInputService.JumpRequest:Connect(function()
    if STOP then return end
    if C.InfiniteJump then
        local hum = GetHum()
        if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
    end
end)

-- M. ANTI AFK
task.spawn(function()
    while not STOP do
        task.wait(5)
        if C.AntiAFK then
            pcall(function()
                local vu = game:GetService("VirtualUser")
                vu:CaptureController()
                vu:ClickButton2(Vector2.new(0.5, 0.5))
            end)
        end
    end
end)

-- N. AUTO REJOIN
LocalPlayer.OnTeleport:Connect(function(state)
    if state == Enum.TeleportState.Started and C.AutoRejoin and not STOP then
        pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
        end)
    end
end)

print("[MegaHub v5] Da load! Menu mo. RightShift = an/hien.")
print("[MegaHub v5] KHONG co tab Infinite/Dragon Storm (da bo theo yeu cau).")
