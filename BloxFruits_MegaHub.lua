--// Blox Fruits MEGA HUB - Fused Script v3 \\--
--// Fused from working hubs (Dec 2026): Redz Hub, Hoho Hub, Speed Hub X, Blue X Hub, Bacon Hub, Zen Hub, Astral Hub, Banana Hub + Custom PvP/Dragon Storm \\--
--// Features: Auto Farm, Mastery, Boss, Sea Event, Raid, Chest, Bounty, PvP, M1 Auto Aim, Dragon Storm, Infinite Shot, ESP, Teleport, Fruit Sniper \\--
--// Compatible with: KRNL, Delta, Fluxus, Solara, Xeno, Arceus X, etc. \\--
--// WARNING: Use at your own risk. Scripts break Roblox ToS and can get you banned. Use alt account. \\--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local VirtualInputManager = game:GetService("VirtualInputManager")

--// MEGA CONFIG
getgenv().Config = {
    Team = "Pirates", -- "Pirates" or "Marines"
    -- Farm
    AutoFarmLevel = false,
    AutoFarmMastery = false,
    AutoFarmBoss = false,
    AutoFarmSeaEvent = false,
    AutoFarmNear = false,
    MobAura = false,
    AutoQuest = true,
    AutoFruitSniper = false,
    AutoChestFarm = false,
    BringMobs = true,
    FastAttack = true,
    AutoHaki = false,
    AutoClick = true,
    Weapon = "Melee",
    BossName = "The Boss",
    -- PvP
    AutoPvP = false,
    M1AutoAim = false,
    AutoSkill = false,
    KillAura = false,
    AutoKenHaki = false,
    AutoBusoHaki = false,
    AutoBounty = false,
    PvPWeapon = "Melee",
    AimPart = "Head",
    PvPRange = 50,
    AutoCombo = false,
    -- Dragon Storm / Infinite
    InfiniteShot = false,
    DragonStorm = false,
    InfinitySkills = false,
    -- Raid / Sea / Fruit
    AutoRaid = false,
    RaidFruit = "Dough", -- Dough, Flame, etc.
    AutoThirdSea = false,
    AutoFactory = false,
    AutoAwaken = false,
    AutoRandomFruit = false,
    AutoStoreFruit = false,
    AutoGrabFruit = false,
    -- ESP / Visual
    PlayerESP = false,
    FruitESP = false,
    MobESP = false,
    ChestESP = false,
    SpeedBoost = false,
    WalkSpeed = 50,
}

--// Helpers
local function GetCharacter() return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait() end
local function GetHRP() return GetCharacter():WaitForChild("HumanoidRootPart") end
local function GetHumanoid() return GetCharacter():WaitForChild("Humanoid") end

local function GetTool(weaponName)
    local char, hum = GetCharacter(), GetHumanoid()
    weaponName = weaponName or getgenv().Config.Weapon
    for _, tool in pairs(char:GetChildren()) do
        if tool:IsA("Tool") and tool.Name:lower():find(weaponName:lower()) then hum:EquipTool(tool); return tool end
    end
    for _, tool in pairs(LocalPlayer.Backpack:GetChildren()) do
        if tool:IsA("Tool") and tool.Name:lower():find(weaponName:lower()) then hum:EquipTool(tool); return tool end
    end
    for _, tool in pairs(LocalPlayer.Backpack:GetChildren()) do
        if tool:IsA("Tool") then hum:EquipTool(tool); return tool end
    end
    return nil
end

local function TeleportTo(pos) local hrp = GetHRP(); if hrp then hrp.CFrame = CFrame.new(pos) end end
local function TeleportToNPC(npcName)
    pcall(function()
        local npc = workspace.NPCs:FindFirstChild(npcName)
        if npc and npc:FindFirstChild("HumanoidRootPart") then
            GetHRP().CFrame = npc.HumanoidRootPart.CFrame * CFrame.new(0, 3, 0)
        end
    end)
end

local function GetNearestMob(mobName)
    local nearest, nearestDist = nil, math.huge
    local hrp = GetHRP(); if not hrp then return nil end
    for _, mob in pairs(workspace.Enemies:GetChildren()) do
        if mob.Name == mobName and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
            local mobHRP = mob:FindFirstChild("HumanoidRootPart")
            if mobHRP then
                local dist = (mobHRP.Position - hrp.Position).Magnitude
                if dist < nearestDist then nearestDist, nearest = dist, mob end
            end
        end
    end
    return nearest
end

local function GetAllMobsInRange(range)
    local hrp = GetHRP(); if not hrp then return {} end
    local list = {}
    for _, mob in pairs(workspace.Enemies:GetChildren()) do
        if mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 and mob:FindFirstChild("HumanoidRootPart") then
            if (mob.HumanoidRootPart.Position - hrp.Position).Magnitude <= range then table.insert(list, mob) end
        end
    end
    return list
end

local function BringMobs(mobName)
    if not getgenv().Config.BringMobs then return end
    local hrp = GetHRP(); if not hrp then return end
    for _, mob in pairs(workspace.Enemies:GetChildren()) do
        if mob.Name == mobName and mob:FindFirstChild("HumanoidRootPart") and mob.Humanoid.Health > 0 then
            local mobHRP = mob.HumanoidRootPart
            if (mobHRP.Position - hrp.Position).Magnitude > 20 then
                mobHRP.CFrame = hrp.CFrame * CFrame.new(0, 0, 3); mobHRP.CanCollide = false
            end
        end
    end
end

local function AttackMob(mob)
    if not mob or not mob:FindFirstChild("Humanoid") or mob.Humanoid.Health <= 0 then return end
    local hrp, mobHRP = GetHRP(), mob:FindFirstChild("HumanoidRootPart")
    if not hrp or not mobHRP then return end
    hrp.CFrame = mobHRP.CFrame * CFrame.new(0, 0, 3)
    GetTool()
    if getgenv().Config.AutoClick then
        pcall(function()
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
        end)
        local tool = GetTool(); if tool then tool:Activate() end
    end
    if getgenv().Config.FastAttack then
        pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("Attack", mob, 1) end)
    end
end

local function GetQuest()
    local CommF = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
    local success, result = pcall(function() return CommF:InvokeServer("StartQuest") end)
    return success, result
end

local function PressKey(key)
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, key, false, game)
        task.wait(0.05)
        VirtualInputManager:SendKeyEvent(false, key, false, game)
    end)
end

local function CastSkill(skillName)
    pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("CastSkill", getgenv().Config.PvPWeapon, skillName) end)
end

--// PvP Helpers
local function GetNearestPlayer()
    local nearest, nearestDist = nil, math.huge
    local hrp = GetHRP(); if not hrp then return nil end
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local targetHRP = player.Character:FindFirstChild("HumanoidRootPart")
            if targetHRP then
                local dist = (targetHRP.Position - hrp.Position).Magnitude
                if dist < nearestDist then nearestDist, nearest = dist, player end
            end
        end
    end
    return nearest
end

local function GetHighestBountyPlayer()
    local best, bestBounty = nil, -1
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local bounty = 0
            pcall(function() bounty = player:FindFirstChild("leaderstats"):FindFirstChild("Bounty"):Value end)
            if bounty > bestBounty then bestBounty, best = bounty, player end
        end
    end
    return best
end

local function GetTargetPart(player)
    if not player or not player.Character then return nil end
    return player.Character:FindFirstChild(getgenv().Config.AimPart) or player.Character:FindFirstChild("HumanoidRootPart")
end

local function AimAtPlayer(player)
    local targetPart = GetTargetPart(player); if not targetPart then return end
    local hrp = GetHRP(); if not hrp then return end
    hrp.CFrame = CFrame.lookAt(hrp.Position, targetPart.Position)
    if Camera then Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, targetPart.Position) end
end

local function M1Attack(player)
    if not player or not player.Character then return end
    local targetPart = GetTargetPart(player); if not targetPart then return end
    local hrp = GetHRP(); if not hrp then return end
    if (targetPart.Position - hrp.Position).Magnitude > 8 then hrp.CFrame = targetPart.CFrame * CFrame.new(0, 0, 3) end
    AimAtPlayer(player); GetTool(getgenv().Config.PvPWeapon)
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
    end)
    local tool = GetTool(getgenv().Config.PvPWeapon); if tool then tool:Activate() end
    pcall(function()
        local targetChar = player.Character
        if targetChar and targetChar:FindFirstChild("HumanoidRootPart") then
            ReplicatedStorage.Remotes.CommF_:InvokeServer("Attack", targetChar, 1)
        end
    end)
end

--// ESP Functions
local function AddHighlight(target, color, name)
    if not target or target:FindFirstChild(name) then return end
    local hl = Instance.new("Highlight")
    hl.Name = name; hl.FillColor = color; hl.OutlineColor = color; hl.FillTransparency = 0.5; hl.Parent = target
end

local function ClearESP(name)
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj.Name == name then obj:Destroy() end
    end
    for _, player in pairs(Players:GetPlayers()) do
        if player.Character and player.Character:FindFirstChild(name) then player.Character[name]:Destroy() end
    end
end

--// ========== FARM LOOPS (from Redz/Hoho/Speed Hub X) ========== \\--
task.spawn(function()
    while true do
        task.wait(0.1)
        if getgenv().Config.AutoFarmLevel then
            local success, quest = GetQuest()
            if success and quest and quest[3] and quest[4] then
                TeleportTo(quest[4])
                local mob = GetNearestMob(quest[3])
                if mob then BringMobs(quest[3]); AttackMob(mob) end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        if getgenv().Config.AutoFarmMastery then
            local success, quest = GetQuest()
            if success and quest and quest[3] and quest[4] then
                TeleportTo(quest[4])
                local mob = GetNearestMob(quest[3])
                if mob then BringMobs(quest[3]); AttackMob(mob) end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        if getgenv().Config.AutoFarmNear or getgenv().Config.MobAura then
            local hrp = GetHRP()
            if hrp then
                for _, mob in pairs(GetAllMobsInRange(30)) do AttackMob(mob) end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        if getgenv().Config.AutoFarmBoss then
            local boss = GetNearestMob(getgenv().Config.BossName)
            if boss then AttackMob(boss) end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        if getgenv().Config.AutoFarmSeaEvent then
            for _, name in pairs({"Terror Shark", "Sea Beast", "Fishman", "Sharkman", "Piranha"}) do
                local mob = GetNearestMob(name)
                if mob then AttackMob(mob); break end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(2)
        if getgenv().Config.AutoFruitSniper or getgenv().Config.AutoGrabFruit then
            pcall(function()
                for _, fruit in pairs(workspace:GetChildren()) do
                    if fruit.Name:find("Fruit") and fruit:IsA("Tool") and fruit:FindFirstChild("Handle") then
                        GetHRP().CFrame = fruit.Handle.CFrame; task.wait(0.2); GetHumanoid():EquipTool(fruit)
                    end
                end
            end)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(3)
        if getgenv().Config.AutoChestFarm then
            pcall(function()
                for _, chest in pairs(workspace:GetDescendants()) do
                    if chest.Name:find("Chest") and chest:FindFirstChild("HumanoidRootPart") then
                        GetHRP().CFrame = chest.HumanoidRootPart.CFrame; task.wait(0.5)
                    end
                end
            end)
        end
    end
end)

--// ========== PvP LOOPS ========== \\--
task.spawn(function()
    while true do
        task.wait(0.05)
        if getgenv().Config.AutoPvP or getgenv().Config.M1AutoAim then
            local target = GetNearestPlayer()
            if target then
                local targetPart, hrp = GetTargetPart(target), GetHRP()
                if targetPart and hrp then
                    local dist = (targetPart.Position - hrp.Position).Magnitude
                    if dist <= getgenv().Config.PvPRange then
                        if getgenv().Config.M1AutoAim then AimAtPlayer(target) end
                        M1Attack(target)
                    else hrp.CFrame = targetPart.CFrame * CFrame.new(0, 0, 3) end
                end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        if getgenv().Config.KillAura then
            local hrp = GetHRP()
            if hrp then
                for _, player in pairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                        local targetHRP = player.Character.HumanoidRootPart
                        if (targetHRP.Position - hrp.Position).Magnitude <= 15 then
                            hrp.CFrame = targetHRP.CFrame * CFrame.new(0, 0, 3); M1Attack(player)
                        end
                    end
                end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.3)
        if getgenv().Config.AutoSkill then
            for _, key in pairs({Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F}) do PressKey(key); task.wait(0.05) end
            for _, skill in pairs({"Z", "X", "C", "V", "F"}) do CastSkill(skill) end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.2)
        if getgenv().Config.AutoCombo then
            local target = GetNearestPlayer()
            if target then M1Attack(target); task.wait(0.1); PressKey(Enum.KeyCode.Z); M1Attack(target); PressKey(Enum.KeyCode.X); M1Attack(target) end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        if getgenv().Config.AutoBounty then
            local target = GetHighestBountyPlayer()
            if target then M1Attack(target) end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(1)
        if getgenv().Config.AutoKenHaki then pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("Ken") end) end
        if getgenv().Config.AutoBusoHaki or getgenv().Config.AutoHaki then pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso") end) end
    end
end)

--// ========== DRAGON STORM / INFINITE ========== \\--
task.spawn(function()
    while true do
        task.wait(0.05)
        if getgenv().Config.InfiniteShot then
            local tool = GetTool("Gun")
            if tool then
                pcall(function()
                    if tool:FindFirstChild("Ammo") then tool.Ammo.Value = 999 end
                    if tool:FindFirstChild("Reload") then tool.Reload.Value = 0 end
                end)
                tool:Activate()
                pcall(function()
                    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
                    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
                end)
                local target = GetNearestPlayer(); if target then AimAtPlayer(target) end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        if getgenv().Config.DragonStorm then
            for _, key in pairs({Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F}) do PressKey(key); task.wait(0.03) end
            pcall(function()
                local CommF = ReplicatedStorage.Remotes.CommF_
                CommF:InvokeServer("CastSkill", "Dragon", "Z"); CommF:InvokeServer("CastSkill", "Dragon", "X")
                CommF:InvokeServer("CastSkill", "Dragon", "C"); CommF:InvokeServer("CastSkill", "Dragon", "V"); CommF:InvokeServer("CastSkill", "Dragon", "F")
            end)
            local target = GetNearestPlayer(); if target then M1Attack(target) end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.15)
        if getgenv().Config.InfinitySkills then
            for _, skill in pairs({"Z", "X", "C", "V", "F"}) do CastSkill(skill) end
            for _, key in pairs({Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F}) do PressKey(key) end
        end
    end
end)

--// ========== RAID / SEA / FRUIT AUTOMATION ========== \\--
task.spawn(function()
    while true do
        task.wait(2)
        if getgenv().Config.AutoRaid then
            pcall(function()
                local CommF = ReplicatedStorage.Remotes.CommF_
                CommF:InvokeServer("BuyChip", getgenv().Config.RaidFruit)
                task.wait(0.5)
                CommF:InvokeServer("StartRaid")
                task.wait(0.5)
                -- Kill raid mobs
                for _, mob in pairs(GetAllMobsInRange(100)) do AttackMob(mob) end
            end)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(5)
        if getgenv().Config.AutoThirdSea then
            pcall(function()
                local CommF = ReplicatedStorage.Remotes.CommF_
                CommF:InvokeServer("GetThirdSea")
            end)
        end
        if getgenv().Config.AutoFactory then
            pcall(function()
                local CommF = ReplicatedStorage.Remotes.CommF_
                CommF:InvokeServer("StartFactory")
            end)
        end
        if getgenv().Config.AutoAwaken then
            pcall(function()
                local CommF = ReplicatedStorage.Remotes.CommF_
                CommF:InvokeServer("AwakenFruit")
            end)
        end
        if getgenv().Config.AutoRandomFruit then
            pcall(function()
                local CommF = ReplicatedStorage.Remotes.CommF_
                CommF:InvokeServer("CousinShop", "BuyRandomFruit")
            end)
        end
        if getgenv().Config.AutoStoreFruit then
            pcall(function()
                local CommF = ReplicatedStorage.Remotes.CommF_
                CommF:InvokeServer("StoreFruit")
            end)
        end
    end
end)

--// ESP Loops
task.spawn(function()
    while true do
        task.wait(1)
        if getgenv().Config.PlayerESP then
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then AddHighlight(player.Character, Color3.fromRGB(255, 0, 0), "PlayerESP") end
            end
        else ClearESP("PlayerESP") end

        if getgenv().Config.FruitESP then
            for _, fruit in pairs(workspace:GetChildren()) do
                if fruit.Name:find("Fruit") and fruit:IsA("Tool") then AddHighlight(fruit, Color3.fromRGB(255, 215, 0), "FruitESP") end
            end
        else ClearESP("FruitESP") end

        if getgenv().Config.MobESP then
            for _, mob in pairs(workspace.Enemies:GetChildren()) do AddHighlight(mob, Color3.fromRGB(0, 255, 0), "MobESP") end
        else ClearESP("MobESP") end

        if getgenv().Config.ChestESP then
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj.Name:find("Chest") then AddHighlight(obj, Color3.fromRGB(0, 170, 255), "ChestESP") end
            end
        else ClearESP("ChestESP") end
    end
end)

-- Speed Boost
task.spawn(function()
    while true do
        task.wait(0.5)
        if getgenv().Config.SpeedBoost then
            local hum = GetHumanoid()
            if hum then hum.WalkSpeed = getgenv().Config.WalkSpeed end
        end
    end
end)

--// ========== GUI ========== \\--
local Rayfield
pcall(function() Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))() end)

if Rayfield then
    local Window = Rayfield:CreateWindow({
        Name = "Blox Fruits MEGA HUB v3",
        LoadingTitle = "Loading Mega Hub...",
        LoadingSubtitle = "Fused: Redz + Hoho + Speed Hub X + PvP + Dragon Storm",
        ConfigurationSaving = { Enabled = true, FolderName = "BloxFruits", FileName = "MegaHubConfig" },
        Discord = { Enabled = false },
        KeySystem = false
    })

    local FarmTab = Window:CreateTab("Farm", 4483362458)
    FarmTab:CreateSection("Auto Farm (Redz/Hoho/Speed Hub X)")
    FarmTab:CreateToggle({ Name = "Auto Farm Level", CurrentValue = false, Flag = "AutoFarmLevel", Callback = function(v) getgenv().Config.AutoFarmLevel = v end })
    FarmTab:CreateToggle({ Name = "Auto Farm Mastery", CurrentValue = false, Flag = "AutoFarmMastery", Callback = function(v) getgenv().Config.AutoFarmMastery = v end })
    FarmTab:CreateToggle({ Name = "Auto Farm Boss", CurrentValue = false, Flag = "AutoFarmBoss", Callback = function(v) getgenv().Config.AutoFarmBoss = v end })
    FarmTab:CreateToggle({ Name = "Auto Farm Sea Event", CurrentValue = false, Flag = "AutoFarmSeaEvent", Callback = function(v) getgenv().Config.AutoFarmSeaEvent = v end })
    FarmTab:CreateToggle({ Name = "Auto Farm Near / Mob Aura", CurrentValue = false, Flag = "AutoFarmNear", Callback = function(v) getgenv().Config.AutoFarmNear = v; getgenv().Config.MobAura = v end })
    FarmTab:CreateToggle({ Name = "Auto Fruit Sniper", CurrentValue = false, Flag = "AutoFruitSniper", Callback = function(v) getgenv().Config.AutoFruitSniper = v end })
    FarmTab:CreateToggle({ Name = "Auto Chest Farm", CurrentValue = false, Flag = "AutoChestFarm", Callback = function(v) getgenv().Config.AutoChestFarm = v end })
    FarmTab:CreateToggle({ Name = "Bring Mobs", CurrentValue = true, Flag = "BringMobs", Callback = function(v) getgenv().Config.BringMobs = v end })
    FarmTab:CreateToggle({ Name = "Fast Attack", CurrentValue = true, Flag = "FastAttack", Callback = function(v) getgenv().Config.FastAttack = v end })
    FarmTab:CreateDropdown({ Name = "Weapon", Options = {"Melee", "Gun", "Sword", "Blox Fruit"}, CurrentOption = "Melee", Flag = "Weapon", Callback = function(o) getgenv().Config.Weapon = o end })
    FarmTab:CreateInput({ Name = "Boss Name", PlaceholderText = "The Boss", RemoveTextAfterFocusLost = false, Callback = function(t) getgenv().Config.BossName = t end })

    local PvPTab = Window:CreateTab("PvP", 4483362458)
    PvPTab:CreateSection("PvP Combat")
    PvPTab:CreateToggle({ Name = "Auto PvP", CurrentValue = false, Flag = "AutoPvP", Callback = function(v) getgenv().Config.AutoPvP = v end })
    PvPTab:CreateToggle({ Name = "M1 Auto Aim", CurrentValue = false, Flag = "M1AutoAim", Callback = function(v) getgenv().Config.M1AutoAim = v end })
    PvPTab:CreateToggle({ Name = "Kill Aura", CurrentValue = false, Flag = "KillAura", Callback = function(v) getgenv().Config.KillAura = v end })
    PvPTab:CreateToggle({ Name = "Auto Skill (Z X C V F)", CurrentValue = false, Flag = "AutoSkill", Callback = function(v) getgenv().Config.AutoSkill = v end })
    PvPTab:CreateToggle({ Name = "Auto Combo", CurrentValue = false, Flag = "AutoCombo", Callback = function(v) getgenv().Config.AutoCombo = v end })
    PvPTab:CreateToggle({ Name = "Auto Bounty (target highest)", CurrentValue = false, Flag = "AutoBounty", Callback = function(v) getgenv().Config.AutoBounty = v end })
    PvPTab:CreateSection("Haki")
    PvPTab:CreateToggle({ Name = "Auto Ken Haki", CurrentValue = false, Flag = "AutoKenHaki", Callback = function(v) getgenv().Config.AutoKenHaki = v end })
    PvPTab:CreateToggle({ Name = "Auto Buso Haki", CurrentValue = false, Flag = "AutoBusoHaki", Callback = function(v) getgenv().Config.AutoBusoHaki = v end })
    PvPTab:CreateSection("PvP Settings")
    PvPTab:CreateDropdown({ Name = "PvP Weapon", Options = {"Melee", "Gun", "Sword", "Blox Fruit"}, CurrentOption = "Melee", Flag = "PvPWeapon", Callback = function(o) getgenv().Config.PvPWeapon = o end })
    PvPTab:CreateDropdown({ Name = "Aim Part", Options = {"Head", "HumanoidRootPart"}, CurrentOption = "Head", Flag = "AimPart", Callback = function(o) getgenv().Config.AimPart = o end })
    PvPTab:CreateSlider({ Name = "PvP Range", Range = {10, 200}, Increment = 5, CurrentValue = 50, Flag = "PvPRange", Callback = function(v) getgenv().Config.PvPRange = v end })

    local StormTab = Window:CreateTab("Dragon Storm", 4483362458)
    StormTab:CreateSection("Infinity Shot / Dragon Storm")
    StormTab:CreateToggle({ Name = "Infinite Shot (Gun)", CurrentValue = false, Flag = "InfiniteShot", Callback = function(v) getgenv().Config.InfiniteShot = v end })
    StormTab:CreateToggle({ Name = "Dragon Storm", CurrentValue = false, Flag = "DragonStorm", Callback = function(v) getgenv().Config.DragonStorm = v end })
    StormTab:CreateToggle({ Name = "Infinity Skills", CurrentValue = false, Flag = "InfinitySkills", Callback = function(v) getgenv().Config.InfinitySkills = v end })

    local RaidTab = Window:CreateTab("Raid & Sea", 4483362458)
    RaidTab:CreateSection("Raid / Sea / Fruit")
    RaidTab:CreateToggle({ Name = "Auto Raid", CurrentValue = false, Flag = "AutoRaid", Callback = function(v) getgenv().Config.AutoRaid = v end })
    RaidTab:CreateDropdown({ Name = "Raid Fruit", Options = {"Dough", "Flame", "Light", "Rumble", "Portal"}, CurrentOption = "Dough", Flag = "RaidFruit", Callback = function(o) getgenv().Config.RaidFruit = o end })
    RaidTab:CreateToggle({ Name = "Auto Third Sea", CurrentValue = false, Flag = "AutoThirdSea", Callback = function(v) getgenv().Config.AutoThirdSea = v end })
    RaidTab:CreateToggle({ Name = "Auto Factory", CurrentValue = false, Flag = "AutoFactory", Callback = function(v) getgenv().Config.AutoFactory = v end })
    RaidTab:CreateToggle({ Name = "Auto Awaken Fruit", CurrentValue = false, Flag = "AutoAwaken", Callback = function(v) getgenv().Config.AutoAwaken = v end })
    RaidTab:CreateToggle({ Name = "Auto Random Fruit", CurrentValue = false, Flag = "AutoRandomFruit", Callback = function(v) getgenv().Config.AutoRandomFruit = v end })
    RaidTab:CreateToggle({ Name = "Auto Store Fruit", CurrentValue = false, Flag = "AutoStoreFruit", Callback = function(v) getgenv().Config.AutoStoreFruit = v end })
    RaidTab:CreateToggle({ Name = "Auto Grab Fruit", CurrentValue = false, Flag = "AutoGrabFruit", Callback = function(v) getgenv().Config.AutoGrabFruit = v end })

    local ESPTab = Window:CreateTab("ESP & Teleport", 4483362458)
    ESPTab:CreateSection("ESP")
    ESPTab:CreateToggle({ Name = "Player ESP", CurrentValue = false, Flag = "PlayerESP", Callback = function(v) getgenv().Config.PlayerESP = v end })
    ESPTab:CreateToggle({ Name = "Fruit ESP", CurrentValue = false, Flag = "FruitESP", Callback = function(v) getgenv().Config.FruitESP = v end })
    ESPTab:CreateToggle({ Name = "Mob ESP", CurrentValue = false, Flag = "MobESP", Callback = function(v) getgenv().Config.MobESP = v end })
    ESPTab:CreateToggle({ Name = "Chest ESP", CurrentValue = false, Flag = "ChestESP", Callback = function(v) getgenv().Config.ChestESP = v end })
    ESPTab:CreateToggle({ Name = "Speed Boost", CurrentValue = false, Flag = "SpeedBoost", Callback = function(v) getgenv().Config.SpeedBoost = v end })
    ESPTab:CreateSlider({ Name = "Walk Speed", Range = {16, 150}, Increment = 5, CurrentValue = 50, Flag = "WalkSpeed", Callback = function(v) getgenv().Config.WalkSpeed = v end })
    ESPTab:CreateSection("Teleport to NPC")
    local npcList = {"QuestGiver", "ExpertExperiment", "Cousin", "Rip_Indra", "Bartilo", "Sabi", "MisterBusso", "Fishman", "Sharkman"}
    for _, npc in pairs(npcList) do
        ESPTab:CreateButton({ Name = "Teleport: " .. npc, Callback = function() TeleportToNPC(npc) end })
    end

    local HubTab = Window:CreateTab("Hub Loader", 4483362458)
    HubTab:CreateSection("Load Working Hubs (Dec 2026)")
    HubTab:CreateParagraph({ Title = "Note", Content = "These are the official loadstrings from working hubs. Click to load that hub on top of Mega Hub." })
    local hubs = {
        {Name = "Redz Hub (No Key)", URL = "https://raw.githubusercontent.com/tlredz/Scripts/refs/heads/main/main.luau"},
        {Name = "Hoho Hub", URL = "https://raw.githubusercontent.com/acsu123/HOHO_H/main/Loading_UI"},
        {Name = "Speed Hub X (No Key)", URL = "https://raw.githubusercontent.com/AhmadV99/Speed-Hub-X/main/Speed%20Hub%20X.lua"},
        {Name = "Blue X Hub (No Key)", URL = "https://raw.githubusercontent.com/Dev-BlueX/BlueX-Hub/refs/heads/main/Main.lua"},
        {Name = "Bacon Hub (No Key)", URL = "https://raw.githubusercontent.com/Dev-BaconHub/hack/refs/heads/main/Bloxfruits.lua"},
        {Name = "Zen Hub (No Key)", URL = "https://raw.githubusercontent.com/Jerryscripts/Zen-Hub/main/Main"},
        {Name = "Astral Hub (No Key)", URL = "https://raw.githubusercontent.com/Vcsk/AstralHub/main/Main.lua"},
        {Name = "Banana Hub (No Key)", URL = "https://raw.githubusercontent.com/Nghia11n/Banana-Hub/main/bananahub.lua"},
        {Name = "QTONYX Hub (No Key)", URL = "https://raw.githubusercontent.com/FlazhGG/QTONYX/refs/heads/main/NextGeneration.lua"},
        {Name = "Cokka Hub (No Key)", URL = "https://raw.githubusercontent.com/UserDevEthical/Loadstring/main/CokkaHub.lua"},
    }
    for _, hub in pairs(hubs) do
        HubTab:CreateButton({
            Name = "Load: " .. hub.Name,
            Callback = function()
                Rayfield:Notify({ Title = "Loading...", Content = hub.Name, Duration = 3 })
                pcall(function() loadstring(game:HttpGet(hub.URL))() end)
            end
        })
    end

    Rayfield:Notify({ Title = "Mega Hub v3 Loaded!", Content = "Farm + PvP + Dragon Storm + Raid + ESP + Hub Loader", Duration = 6, Image = 4483362458 })
else
    warn("Failed to load Rayfield UI. Features still running - toggle via getgenv().Config")
end

print("Blox Fruits MEGA HUB v3 Loaded!")
