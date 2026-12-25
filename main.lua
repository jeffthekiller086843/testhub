--// ============================================================\\--
--//   BLOX FRUITS MEGA HUB v4  (Self-Contained GUI Edition)      \\--
--//   No external UI library needed = GUI always opens            \\--
--//   Farm / PvP / M1 Auto Aim / Dragon Storm / Raid / ESP        \\--
--//   Compatible: Delta, Fluxus, KRNL, Solara, Xeno, Arceus X     \\--
--//   WARNING: Breaks Roblox ToS. Ban risk. Use an alt account.   \\--
--// ============================================================\\--

--// ---- SAFE RE-EXECUTE GUARD (stops old loops instead of duplicating) ----
if getgenv().MegaHubStop then pcall(getgenv().MegaHubStop) end
if getgenv().MegaHubGui then pcall(function() getgenv().MegaHubGui:Destroy() end) end
local STOP = false
getgenv().MegaHubStop = function() STOP = true end

--// ---- SERVICES ----
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

--// ---- CONFIG ----
getgenv().Config = getgenv().Config or {}
local C = getgenv().Config
local defaults = {
    AutoFarmLevel=false, AutoFarmMastery=false, AutoFarmBoss=false, AutoFarmSeaEvent=false,
    AutoFarmNear=false, MobAura=false, AutoFruitSniper=false, AutoChestFarm=false,
    BringMobs=false, FastAttack=false, AutoHaki=false, AutoKenHaki=false, AutoBusoHaki=false,
    AutoPvP=false, M1AutoAim=false, KillAura=false, AutoSkill=false, AutoCombo=false,
    AutoBounty=false, AimPart="Head", PvPRange=50, PvPWeapon="Melee",
    InfiniteShot=false, DragonStorm=false, InfinitySkills=false,
    AutoRaid=false, RaidFruit="Dough", AutoThirdSea=false, AutoFactory=false,
    AutoAwaken=false, AutoRandomFruit=false, AutoStoreFruit=false, AutoGrabFruit=false,
    PlayerESP=false, FruitESP=false, MobESP=false, ChestESP=false,
    SpeedBoost=false, WalkSpeed=50, Weapon="Melee", BossName="The Boss",
    FarmRange=150, AttackDelay=0.1,
}
for k,v in pairs(defaults) do if C[k] == nil then C[k] = v end end

--// ---- HELPERS ----
local function GetChar()
    local c = LocalPlayer.Character
    if c and c:FindFirstChildOfClass("Humanoid") then return c end
    return LocalPlayer.Character
end

local function GetHum()
    local c = GetChar()
    return c and c:FindFirstChildOfClass("Humanoid") or nil
end

local function GetRoot()
    local c = GetChar()
    return c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart) or nil
end

local function GetBackpackTools()
    local t = {}
    local ok, items = pcall(function() return LocalPlayer.Backpack:GetChildren() end)
    if ok then for _, i in ipairs(items) do if i:IsA("Tool") then t[#t+1] = i end end end
    local c = GetChar()
    if c then
        for _, i in ipairs(c:GetChildren()) do if i:IsA("Tool") then t[#t+1] = i end end
    end
    return t
end

local function GetTool(name)
    for _, tool in ipairs(GetBackpackTools()) do
        if string.find(string.lower(tool.Name), string.lower(name)) then return tool end
    end
    return GetBackpackTools()[1]
end

local function EquipTool(name)
    local hum = GetHum()
    if not hum then return nil end
    local tool = GetTool(name)
    if tool and tool.Parent ~= GetChar() then
        pcall(function() hum:EquipTool(tool) end)
    end
    return tool
end

local function Click()
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    end)
end

local function PressKey(key)
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, key, false, game)
        task.wait(0.02)
        VirtualInputManager:SendKeyEvent(false, key, false, game)
    end)
end

local function GetCommF()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    if remotes then
        for _, n in ipairs({"CommF_","CommE","CommF"}) do
            local r = remotes:FindFirstChild(n)
            if r then return r end
        end
    end
    return nil
end

local function Invoke(remote, ...)
    local r = GetCommF()
    if not r then return end
    pcall(function() r:InvokeServer(...) end)
end

local function GetEnemies()
    local e = workspace:FindFirstChild("Enemies")
    return e and e:GetChildren() or {}
end

local function IsAlive(model)
    if not model then return false end
    local h = model:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function Dist(a, b)
    if not a or not b then return math.huge end
    return (a.Position - b.Position).Magnitude
end

local function GetNearestMob(range)
    local root = GetRoot(); if not root then return nil end
    local best, bestD = nil, range or C.FarmRange
    for _, mob in ipairs(GetEnemies()) do
        if IsAlive(mob) then
            local hrp = mob:FindFirstChild("HumanoidRootPart")
            local d = Dist(root, hrp)
            if d < bestD then best, bestD = mob, d end
        end
    end
    return best, bestD
end

local function GetAlivePlayers()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and IsAlive(p.Character) then
            list[#list+1] = p
        end
    end
    return list
end

local function GetNearestPlayer(range)
    local root = GetRoot(); if not root then return nil end
    local best, bestD = nil, range or C.PvPRange
    for _, p in ipairs(GetAlivePlayers()) do
        local hrp = p.Character:FindFirstChild("HumanoidRootPart")
        local d = Dist(root, hrp)
        if d < bestD then best, bestD = p, d end
    end
    return best
end

local function GetHighestBountyPlayer()
    local best, bestBounty = nil, -1
    for _, p in ipairs(GetAlivePlayers()) do
        local b = 0
        pcall(function()
            local ls = p:FindFirstChild("leaderstats")
            if ls and ls:FindFirstChild("Bounty") then b = ls.Bounty.Value end
        end)
        if b > bestBounty then best, bestBounty = p, b end
    end
    return best
end

local function AimAt(character, part)
    if not character or not character.Parent then return end
    local target = character:FindFirstChild(part) or character:FindFirstChild("HumanoidRootPart")
    local cam = workspace.CurrentCamera
    if target and cam then
        pcall(function() cam.CFrame = CFrame.new(cam.CFrame.Position, target.Position) end)
    end
end

local function M1(target)
    if not target or not target.Parent then return end
    EquipTool(C.Weapon)
    AimAt(target, C.AimPart)
    pcall(function()
        local tool = GetChar() and GetChar():FindFirstChildOfClass("Tool")
        if tool then tool:Activate() end
    end)
    Click()
end

local function TeleportToCFrame(cf)
    local char = GetChar(); if not char then return end
    pcall(function() char:PivotTo(cf) end)
    local root = GetRoot()
    if root then pcall(function() root.CFrame = cf end) end
end

local function TeleportToPosition(pos)
    local root = GetRoot(); if not root then return end
    local off = Vector3.new(0, 3, 0)
    TeleportToCFrame(CFrame.new(pos + off))
end

--// ---- ESP ----
local function AddESP(object, color, tag)
    if not object or not object.Parent then return end
    if object:FindFirstChild("MegaESP_" .. tag) then return end
    pcall(function()
        local h = Instance.new("Highlight")
        h.Name = "MegaESP_" .. tag
        h.FillColor = color
        h.OutlineColor = color
        h.FillTransparency = 0.6
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Parent = object
    end)
end

local function ClearESP(tag)
    for _, obj in ipairs(workspace:GetDescendants()) do
        local h = obj:FindFirstChild("MegaESP_" .. tag)
        if h then pcall(function() h:Destroy() end) end
    end
end

--// ============================================================
--//       IN-ENGINE GUI  (no HttpGet, cannot fail)
--// ============================================================
local COL = {
    bg      = Color3.fromRGB(18, 18, 24),
    panel   = Color3.fromRGB(26, 26, 34),
    elem    = Color3.fromRGB(36, 36, 46),
    accent  = Color3.fromRGB(120, 70, 255),
    accent2 = Color3.fromRGB(60, 200, 140),
    text    = Color3.fromRGB(235, 235, 245),
    sub     = Color3.fromRGB(150, 150, 165),
}

local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then pcall(function() o[k] = v end) end
    end
    if parent then o.Parent = parent end
    return o
end

local function corner(parent, r)
    mk("UICorner", { CornerRadius = UDim.new(0, r or 6) }, parent)
end

local gui = mk("ScreenGui", {
    Name = "MegaHubGUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, game:GetService("CoreGui"))
getgenv().MegaHubGui = gui

local main = mk("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(620, 420),
    Position = UDim2.new(0.5, -310, 0.5, -210),
    BackgroundColor3 = COL.bg,
    BorderSizePixel = 0,
    Active = true,
}, gui)
corner(main, 10)
mk("UIStroke", { Color = COL.accent, Thickness = 1.5, Transparency = 0.3 }, main)

-- title bar
local titleBar = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = COL.panel,
    BorderSizePixel = 0,
}, main)
corner(titleBar, 10)

mk("TextLabel", {
    Size = UDim2.new(1, -100, 1, 0),
    Position = UDim2.fromOffset(14, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "BLOX FRUITS  MEGA HUB  v4",
    TextColor3 = COL.text,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
}, titleBar)

-- minimize
local minBtn = mk("TextButton", {
    Size = UDim2.fromOffset(28, 22),
    Position = UDim2.new(1, -68, 0, 8),
    BackgroundColor3 = COL.elem,
    Text = "—",
    Font = Enum.Font.GothamBold,
    TextColor3 = COL.text,
    TextSize = 14,
    BorderSizePixel = 0,
    AutoButtonColor = true,
}, titleBar)
corner(minBtn, 5)

-- close (hide)
local closeBtn = mk("TextButton", {
    Size = UDim2.fromOffset(28, 22),
    Position = UDim2.new(1, -34, 0, 8),
    BackgroundColor3 = Color3.fromRGB(200, 60, 70),
    Text = "X",
    Font = Enum.Font.GothamBold,
    TextColor3 = COL.text,
    TextSize = 13,
    BorderSizePixel = 0,
}, titleBar)
corner(closeBtn, 5)

-- draggable
local dragging, dragStart, startPos = false, nil, nil
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- minimized state
local minimized = false
local body = mk("Frame", {
    Size = UDim2.new(1, 0, 1, -38),
    Position = UDim2.fromOffset(0, 38),
    BackgroundTransparency = 1,
}, main)

minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        body.Visible = false
        main.Size = UDim2.fromOffset(620, 38)
        minBtn.Text = "+"
    else
        body.Visible = true
        main.Size = UDim2.fromOffset(620, 420)
        minBtn.Text = "—"
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    gui.Enabled = false
    print("[MegaHub] GUI hidden. Press RightShift to show again.")
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.RightShift then
        gui.Enabled = not gui.Enabled
    end
end)

-- tab bar
local tabBar = mk("Frame", {
    Size = UDim2.new(0, 150, 1, 0),
    BackgroundColor3 = COL.panel,
    BorderSizePixel = 0,
}, body)
corner(tabBar, 8)

local content = mk("Frame", {
    Size = UDim2.new(1, -160, 1, 0),
    Position = UDim2.fromOffset(158, 0),
    BackgroundColor3 = COL.panel,
    BorderSizePixel = 0,
}, body)
corner(content, 8)

local tabs = {}
local activeTab = nil

local function newTab(name)
    local btn = mk("TextButton", {
        Size = UDim2.new(1, -16, 0, 32),
        Position = UDim2.fromOffset(8, 8 + (#tabs * 36)),
        BackgroundColor3 = COL.elem,
        Text = "  " .. name,
        Font = Enum.Font.GothamMedium,
        TextColor3 = COL.sub,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
        AutoButtonColor = true,
    }, tabBar)
    corner(btn, 6)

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

    local list = mk("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)

    local function refresh()
        page.CanvasSize = UDim2.new(0, 0, 0, list.AbsoluteContentSize.Y + 10)
    end
    list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(refresh)

    local tab = { button = btn, page = page, refresh = refresh, y = 0 }

    local function select()
        for _, t in pairs(tabs) do
            t.button.BackgroundColor3 = COL.elem
            t.button.TextColor3 = COL.sub
            t.page.Visible = false
        end
        btn.BackgroundColor3 = COL.accent
        btn.TextColor3 = COL.text
        page.Visible = true
        activeTab = tab
    end

    btn.MouseButton1Click:Connect(select)
    tabs[name] = tab
    if #tabs == 1 or not activeTab then select() end
    return tab
end

-- component makers
local function addSection(tab, text)
    local lbl = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = text,
        TextColor3 = COL.accent,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, tab.page)
    return lbl
end

local function addToggle(tab, text, key, default)
    local holder = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = COL.elem,
        BorderSizePixel = 0,
    }, tab.page)
    corner(holder, 6)

    mk("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = text,
        TextColor3 = COL.text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)

    local btn = mk("TextButton", {
        Size = UDim2.fromOffset(40, 18),
        Position = UDim2.new(1, -50, 0.5, -9),
        BackgroundColor3 = COL.sub,
        Text = "",
        BorderSizePixel = 0,
    }, holder)
    corner(btn, 9)

    local knob = mk("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.fromOffset(2, 2),
        BackgroundColor3 = COL.text,
        BorderSizePixel = 0,
    }, btn)
    corner(knob, 7)

    local state = not not C[key]
    local function render()
        if state then
            btn.BackgroundColor3 = COL.accent2
            knob.Position = UDim2.new(1, -16, 0, 2)
        else
            btn.BackgroundColor3 = COL.sub
            knob.Position = UDim2.fromOffset(2, 2)
        end
    end
    render()

    btn.MouseButton1Click:Connect(function()
        state = not state
        C[key] = state
        render()
    end)
    return holder
end

local function addButton(tab, text, callback)
    local btn = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = COL.elem,
        Text = text,
        Font = Enum.Font.GothamMedium,
        TextColor3 = COL.text,
        TextSize = 12,
        BorderSizePixel = 0,
        AutoButtonColor = true,
    }, tab.page)
    corner(btn, 6)
    btn.MouseButton1Click:Connect(function() pcall(callback) end)
    return btn
end

local function addSlider(tab, text, key, min, max, inc)
    local holder = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = COL.elem,
        BorderSizePixel = 0,
    }, tab.page)
    corner(holder, 6)

    local label = mk("TextLabel", {
        Size = UDim2.new(1, -20, 0, 20),
        Position = UDim2.fromOffset(10, 4),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = text .. ": " .. tostring(C[key]),
        TextColor3 = COL.text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)

    local bar = mk("Frame", {
        Size = UDim2.new(1, -20, 0, 8),
        Position = UDim2.fromOffset(10, 30),
        BackgroundColor3 = COL.bg,
        BorderSizePixel = 0,
    }, holder)
    corner(bar, 4)

    local fill = mk("Frame", {
        Size = UDim2.new((C[key] - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = COL.accent,
        BorderSizePixel = 0,
    }, bar)
    corner(fill, 4)

    local sliding = false
    local function setFromX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local val = math.floor((min + (max - min) * rel) / inc) * inc
        val = math.clamp(val, min, max)
        C[key] = val
        fill.Size = UDim2.new(rel, 0, 1, 0)
        label.Text = text .. ": " .. tostring(val)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = false
        end
    end)
    return holder
end

-- cycle button (acts as dropdown)
local function addCycle(tab, text, key, options)
    local btn = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = COL.elem,
        Text = text .. ":  " .. tostring(C[key]),
        Font = Enum.Font.GothamMedium,
        TextColor3 = COL.text,
        TextSize = 12,
        BorderSizePixel = 0,
    }, tab.page)
    corner(btn, 6)
    btn.MouseButton1Click:Connect(function()
        local idx = 1
        for i, o in ipairs(options) do if o == C[key] then idx = i break end end
        idx = idx % #options + 1
        C[key] = options[idx]
        btn.Text = text .. ":  " .. tostring(options[idx])
    end)
    return btn
end

local function addLabel(tab, text)
    local lbl = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = text,
        TextColor3 = COL.sub,
        TextSize = 11,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, tab.page)
    return lbl
end

--// ============================================================
--//                        TABS
--// ============================================================
local farmTab = newTab("Farm")
addSection(farmTab, "AUTO FARM")
addToggle(farmTab, "Auto Farm Level", "AutoFarmLevel")
addToggle(farmTab, "Auto Farm Mastery", "AutoFarmMastery")
addToggle(farmTab, "Auto Farm Boss", "AutoFarmBoss")
addToggle(farmTab, "Auto Farm Near / Mob Aura", "AutoFarmNear")
addToggle(farmTab, "Bring Mobs To You", "BringMobs")
addToggle(farmTab, "Fast Attack", "FastAttack")
addSection(farmTab, "LOOT")
addToggle(farmTab, "Fruit Sniper", "AutoFruitSniper")
addToggle(farmTab, "Chest Farm", "AutoChestFarm")
addToggle(farmTab, "Auto Grab Fruit", "AutoGrabFruit")
addSection(farmTab, "SETTINGS")
addCycle(farmTab, "Weapon", "Weapon", {"Melee","Sword","Gun","Blox Fruit"})
addSlider(farmTab, "Farm Range", "FarmRange", 30, 400, 10)

local pvpTab = newTab("PvP")
addSection(pvpTab, "COMBAT")
addToggle(pvpTab, "Auto PvP", "AutoPvP")
addToggle(pvpTab, "M1 Auto Aim", "M1AutoAim")
addToggle(pvpTab, "Kill Aura", "KillAura")
addToggle(pvpTab, "Auto Skill (Z X C V F)", "AutoSkill")
addToggle(pvpTab, "Auto Combo", "AutoCombo")
addToggle(pvpTab, "Auto Bounty (highest)", "AutoBounty")
addSection(pvpTab, "HAKI")
addToggle(pvpTab, "Auto Ken Haki", "AutoKenHaki")
addToggle(pvpTab, "Auto Buso Haki", "AutoBusoHaki")
addSection(pvpTab, "AIM SETTINGS")
addCycle(pvpTab, "Aim Part", "AimPart", {"Head","HumanoidRootPart","UpperTorso"})
addSlider(pvpTab, "PvP Range", "PvPRange", 10, 300, 5)

local stormTab = newTab("Dragon Storm")
addSection(stormTab, "INFINITE / STORM")
addToggle(stormTab, "Infinite Shot (Gun)", "InfiniteShot")
addToggle(stormTab, "Dragon Storm (all skills)", "DragonStorm")
addToggle(stormTab, "Infinity Skills", "InfinitySkills")
addLabel(stormTab, "Dragon Storm spams Z X C V F + your fruit skills on the nearest player. Works best with Dragon / Dough / Kitsune.")

local raidTab = newTab("Raid & Sea")
addSection(raidTab, "RAID")
addToggle(raidTab, "Auto Raid", "AutoRaid")
addCycle(raidTab, "Raid Fruit", "RaidFruit", {"Dough","Flame","Light","Rumble","Portal","Buddha"})
addSection(raidTab, "ISLANDS / EVENTS")
addToggle(raidTab, "Auto Third Sea", "AutoThirdSea")
addToggle(raidTab, "Auto Factory Raid", "AutoFactory")
addToggle(raidTab, "Auto Awaken Fruit", "AutoAwaken")
addSection(raidTab, "FRUITS")
addToggle(raidTab, "Auto Random Fruit", "AutoRandomFruit")
addToggle(raidTab, "Auto Store Fruit", "AutoStoreFruit")

local espTab = newTab("ESP & TP")
addSection(espTab, "ESP")
addToggle(espTab, "Player ESP", "PlayerESP")
addToggle(espTab, "Fruit ESP", "FruitESP")
addToggle(espTab, "Mob ESP", "MobESP")
addToggle(espTab, "Chest ESP", "ChestESP")
addSection(espTab, "MOVEMENT")
addToggle(espTab, "Speed Boost", "SpeedBoost")
addSlider(espTab, "Walk Speed", "WalkSpeed", 16, 250, 2)
addToggle(espTab, "Auto Haki (Buso)", "AutoHaki")
addSection(espTab, "TELEPORT")
for _, npc in ipairs({"QuestGiver","Cousin","Rip_Indra","Bartilo","Sabi","MisterBusso","ExpertExperiment","Fishman","Sharkman"}) do
    addButton(espTab, "Teleport: " .. npc, function()
        local found = nil
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj.Name == npc and (obj:IsA("Model") or obj:IsA("BasePart")) then found = obj break end
            if obj.Name:find(npc) and (obj:IsA("Model") or obj:IsA("BasePart")) then found = obj break end
        end
        if found then
            local p = found:IsA("Model") and (found:FindFirstChild("HumanoidRootPart") and found.HumanoidRootPart.Position or found:GetPivot().Position) or found.Position
            TeleportToPosition(p)
        else
            warn("[MegaHub] NPC not found: " .. npc)
        end
    end)
end
addButton(espTab, "Teleport: Nearest Mob", function()
    local mob = GetNearestMob(10000)
    if mob then local hrp = mob:FindFirstChild("HumanoidRootPart"); TeleportToPosition(hrp.Position) end
end)
addButton(espTab, "Teleport: Nearest Player", function()
    local p = GetNearestPlayer(10000)
    if p then local hrp = p.Character:FindFirstChild("HumanoidRootPart"); TeleportToPosition(hrp.Position) end
end)

local hubTab = newTab("Hub Loader")
addSection(hubTab, "LOAD WORKING HUBS (Dec 2026)")
addLabel(hubTab, "Click any hub to load it on top of Mega Hub.")
local hubList = {
    {"Redz Hub (No Key)", "https://raw.githubusercontent.com/tlredz/Scripts/refs/heads/main/main.luau"},
    {"Speed Hub X (No Key)", "https://raw.githubusercontent.com/AhmadV99/Speed-Hub-X/main/Speed%20Hub%20X.lua"},
    {"Blue X Hub (No Key)", "https://raw.githubusercontent.com/Dev-BlueX/BlueX-Hub/refs/heads/main/Main.lua"},
    {"Bacon Hub (No Key)", "https://raw.githubusercontent.com/Dev-BaconHub/hack/refs/heads/main/Bloxfruits.lua"},
    {"Zen Hub (No Key)", "https://raw.githubusercontent.com/Jerryscripts/Zen-Hub/main/Main"},
    {"Astral Hub (No Key)", "https://raw.githubusercontent.com/Vcsk/AstralHub/main/Main.lua"},
    {"Banana Hub (No Key)", "https://raw.githubusercontent.com/Nghia11n/Banana-Hub/main/bananahub.lua"},
    {"Hoho Hub (Key)", "https://raw.githubusercontent.com/acsu123/HOHO_H/main/Loading_UI"},
    {"QTONYX Hub", "https://raw.githubusercontent.com/FlazhGG/QTONYX/refs/heads/main/NextGeneration.lua"},
    {"Cokka Hub", "https://raw.githubusercontent.com/UserDevEthical/Loadstring/main/CokkaHub.lua"},
}
for _, hub in ipairs(hubList) do
    addButton(hubTab, "Load: " .. hub[1], function()
        loadstring(game:HttpGet(hub[2]))()
    end)
end
addSection(hubTab, "INFO")
addButton(hubTab, "Hide GUI (RightShift to reopen)", function()
    gui.Enabled = false
end)
addButton(hubTab, "Rejoin Server", function()
    TeleportService:Teleport(game.PlaceId, LocalPlayer)
end)

--// ============================================================
--//                    FEATURE LOOPS
--// ============================================================

-- Farm: level / mastery / near / boss
task.spawn(function()
    while not STOP do
        task.wait(C.AttackDelay)
        local active = C.AutoFarmLevel or C.AutoFarmMastery or C.AutoFarmNear or C.AutoFarmBoss
        if active then
            local mob
            if C.AutoFarmBoss then
                for _, m in ipairs(GetEnemies()) do
                    if IsAlive(m) and string.find(string.lower(m.Name), string.lower(C.BossName)) then mob = m break end
                end
            end
            if not mob then mob = GetNearestMob(C.FarmRange) end
            if mob then
                local hrp = mob:FindFirstChild("HumanoidRootPart")
                local root = GetRoot()
                if hrp and root then
                    if Dist(root, hrp) > 12 then
                        TeleportToPosition(hrp.Position)
                    end
                    EquipTool(C.Weapon)
                    AimAt(mob, "HumanoidRootPart")
                    local tool = GetChar() and GetChar():FindFirstChildOfClass("Tool")
                    if tool then pcall(function() tool:Activate() end) end
                    Click()
                end
            end
        end
    end
end)

-- Bring mobs
task.spawn(function()
    while not STOP do
        task.wait(0.5)
        if C.BringMobs then
            local root = GetRoot()
            if root then
                for _, m in ipairs(GetEnemies()) do
                    if IsAlive(m) then
                        local hrp = m:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            pcall(function()
                                hrp.CFrame = root.CFrame * CFrame.new(math.random(-5,5), 3, math.random(-5,5))
                            end)
                        end
                    end
                end
            end
        end
    end
end)

-- Fast attack
task.spawn(function()
    while not STOP do
        task.wait(0.05)
        if C.FastAttack then
            local mob = GetNearestMob(C.FarmRange)
            if mob then
                EquipTool(C.Weapon)
                local tool = GetChar() and GetChar():FindFirstChildOfClass("Tool")
                if tool then pcall(function() tool:Activate() end) end
            end
        end
    end
end)

-- Fruit sniper + chest farm + grab fruit
task.spawn(function()
    while not STOP do
        task.wait(0.6)
        if C.AutoFruitSniper or C.AutoGrabFruit then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("Tool") and string.find(string.lower(obj.Name), "fruit") then
                    local h = obj:FindFirstChild("Handle")
                    if h then
                        TeleportToPosition(h.Position)
                        task.wait(0.15)
                        pcall(function() firetouchinterest(GetRoot(), h, 0); firetouchinterest(GetRoot(), h, 1) end)
                    end
                    break
                end
            end
        end
        if C.AutoChestFarm then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if string.find(string.lower(obj.Name), "chest") and obj:IsA("BasePart") then
                    TeleportToPosition(obj.Position)
                    task.wait(0.15)
                    break
                end
            end
        end
    end
end)

-- PvP: nearest player, aim, M1
task.spawn(function()
    while not STOP do
        task.wait(C.AttackDelay)
        if C.AutoPvP or C.M1AutoAim then
            local target = C.AutoBounty and GetHighestBountyPlayer() or GetNearestPlayer(C.PvPRange)
            if target and target.Character then
                if C.AutoPvP then
                    local hrp = target.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then TeleportToPosition(hrp.Position) end
                end
                M1(target.Character)
            end
        end
    end
end)

-- Kill aura
task.spawn(function()
    while not STOP do
        task.wait(0.15)
        if C.KillAura then
            for _, p in ipairs(GetAlivePlayers()) do
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp and Dist(GetRoot(), hrp) <= C.PvPRange then
                    EquipTool(C.PvPWeapon)
                    AimAt(p.Character, C.AimPart)
                    local tool = GetChar() and GetChar():FindFirstChildOfClass("Tool")
                    if tool then pcall(function() tool:Activate() end) end
                    Click()
                end
            end
        end
    end
end)

-- Auto skill / combo
task.spawn(function()
    while not STOP do
        task.wait(0.35)
        if C.AutoSkill or C.AutoCombo then
            local target = GetNearestPlayer(C.PvPRange)
            if target and target.Character then
                AimAt(target.Character, C.AimPart)
                for _, key in ipairs({Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F}) do
                    PressKey(key)
                    task.wait(0.05)
                end
                if C.AutoCombo then
                    local tool = GetChar() and GetChar():FindFirstChildOfClass("Tool")
                    if tool then pcall(function() tool:Activate() end) end
                    Click()
                end
            end
        end
    end
end)

-- Haki
task.spawn(function()
    while not STOP do
        task.wait(1)
        if C.AutoKenHaki then Invoke("Ken") end
        if C.AutoBusoHaki or C.AutoHaki then Invoke("Buso") end
    end
end)

-- Infinite shot
task.spawn(function()
    while not STOP do
        task.wait(0.06)
        if C.InfiniteShot then
            local tool = EquipTool("Gun")
            if tool then
                pcall(function()
                    local ammo = tool:FindFirstChild("Ammo")
                    if ammo and ammo:IsA("ValueBase") then ammo.Value = 999 end
                    local reload = tool:FindFirstChild("Reload")
                    if reload and reload:IsA("ValueBase") then reload.Value = 0 end
                end)
                pcall(function() tool:Activate() end)
                Click()
                local target = GetNearestPlayer(C.PvPRange)
                if target and target.Character then AimAt(target.Character, C.AimPart) end
            end
        end
    end
end)

-- Dragon Storm
task.spawn(function()
    while not STOP do
        task.wait(0.1)
        if C.DragonStorm then
            local target = GetNearestPlayer(C.PvPRange)
            if target and target.Character then
                AimAt(target.Character, C.AimPart)
                for _, key in ipairs({Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F}) do
                    PressKey(key)
                    task.wait(0.03)
                end
                Invoke("CastSkill", "Dragon", "Z")
                Invoke("CastSkill", "Dragon", "X")
                Invoke("CastSkill", "Dragon", "C")
                Invoke("CastSkill", "Dragon", "V")
                Invoke("CastSkill", "Dragon", "F")
                M1(target.Character)
            end
        end
    end
end)

-- Infinity skills
task.spawn(function()
    while not STOP do
        task.wait(0.15)
        if C.InfinitySkills then
            for _, s in ipairs({"Z","X","C","V","F"}) do Invoke("CastSkill", s) end
            for _, key in ipairs({Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F}) do
                PressKey(key)
            end
        end
    end
end)

-- Raid / sea / fruit automations
task.spawn(function()
    while not STOP do
        task.wait(2)
        if C.AutoRaid then
            Invoke("BuyChip", C.RaidFruit)
            task.wait(0.4)
            Invoke("StartRaid")
        end
        if C.AutoThirdSea then Invoke("GetThirdSea") end
        if C.AutoFactory then Invoke("StartFactory") end
        if C.AutoAwaken then Invoke("AwakenFruit") end
        if C.AutoRandomFruit then Invoke("CousinShop", "BuyRandomFruit") end
        if C.AutoStoreFruit then Invoke("StoreFruit") end
    end
end)

-- ESP
task.spawn(function()
    while not STOP do
        task.wait(1)
        if C.PlayerESP then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then AddESP(p.Character, Color3.fromRGB(255, 60, 60), "Player") end
            end
        else ClearESP("Player") end

        if C.MobESP then
            for _, m in ipairs(GetEnemies()) do AddESP(m, Color3.fromRGB(60, 255, 120), "Mob") end
        else ClearESP("Mob") end

        if C.FruitESP then
            for _, o in ipairs(workspace:GetDescendants()) do
                if o:IsA("Tool") and string.find(string.lower(o.Name), "fruit") then
                    AddESP(o, Color3.fromRGB(255, 215, 0), "Fruit")
                end
            end
        else ClearESP("Fruit") end

        if C.ChestESP then
            for _, o in ipairs(workspace:GetDescendants()) do
                if o:IsA("BasePart") and string.find(string.lower(o.Name), "chest") then
                    AddESP(o, Color3.fromRGB(60, 170, 255), "Chest")
                end
            end
        else ClearESP("Chest") end
    end
end)

-- Speed
task.spawn(function()
    while not STOP do
        task.wait(0.4)
        if C.SpeedBoost then
            local hum = GetHum()
            if hum then hum.WalkSpeed = C.WalkSpeed end
        end
    end
end)

print("[MegaHub v4] Loaded. GUI open. RightShift = hide/show.")
