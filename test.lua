-- ═══════════════════════════════════════════════════════════════════════════
--   🌿 MONKz HUB v9.0 [FINAL — SAGE & IVORY] 🌿
--   ─────────────────────────────────────────────────────────────────────────
--   🤡 NOT MADE BY AI — FULLY MADE BY MoNkz
--   ✅ GUI Load Fixed (PlayerGui Direct — Arceus X / Delta / Solara / Xeno)
--   ✅ Net optional (GUI always loads)
--   ✅ Anti-Bang + DANGER NUKE + Bio + Sky Shelter + Title + Radar
--   ✅ Fit Copier + RGB + Size + Weather + Time + Fling
--   ✅ Unload previous instance before reload
-- ═══════════════════════════════════════════════════════════════════════════

local COMPAT = {}
COMPAT.executor = "Unknown"
COMPAT.env = _G

pcall(function()
    if getgenv then
        local ok, e = pcall(getgenv)
        if ok and e then COMPAT.env = e end
    end
end)

if COMPAT.env.MonkzHubFinal_Unload then
    pcall(COMPAT.env.MonkzHubFinal_Unload)
end
COMPAT.env.MonkzHubFinal = true

COMPAT.spawn = (task and task.spawn) or spawn or function(fn) return coroutine.wrap(fn)() end
COMPAT.wait = (task and task.wait) or wait or function(t) end
COMPAT.tick = tick or os.clock or function() return os.time() end
COMPAT.delay = (task and task.delay) or delay or function(t, fn)
    COMPAT.spawn(function() COMPAT.wait(t); fn() end)
end

pcall(function()
    if identifyexecutor then COMPAT.executor = identifyexecutor() end
end)

print("[MONKz] FINAL v9.0 loading on: " .. COMPAT.executor)

-- ═══════════════════════════════════════════════════════════
-- SERVICES
-- ═══════════════════════════════════════════════════════════

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService  = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local TextChatService
pcall(function() TextChatService = game:GetService("TextChatService") end)

local LP = Players.LocalPlayer
if not LP then warn("[MONKz] LocalPlayer missing"); return end

-- ═══════════════════════════════════════════════════════════
-- SAGE & IVORY PALETTE
-- ═══════════════════════════════════════════════════════════

local PAL = {
    bgDark     = Color3.fromRGB(23, 37, 31),    -- #17251F
    panel      = Color3.fromRGB(52, 75, 58),    -- #344B3A
    card       = Color3.fromRGB(101, 116, 90),  -- #65745A
    dimGold    = Color3.fromRGB(166, 160, 120), -- #A6A078
    accent     = Color3.fromRGB(214, 201, 154), -- #D6C99A
    textBright = Color3.fromRGB(241, 235, 221), -- #F1EBDD
    textDim    = Color3.fromRGB(170, 175, 150),
    ok         = Color3.fromRGB(130, 220, 160),
    bad        = Color3.fromRGB(230, 110, 100),
}

-- ═══════════════════════════════════════════════════════════
-- NET MODULE (NON-BLOCKING)
-- ═══════════════════════════════════════════════════════════

local Net = nil
COMPAT.spawn(function()
    pcall(function()
        local mod = ReplicatedStorage:WaitForChild("Modules", 5)
        local core = mod and mod:WaitForChild("Core", 3)
        local net = core and core:WaitForChild("Net", 3)
        if net then
            Net = require(net)
            print("[MONKz] Net module loaded")
        end
    end)
    if not Net then
        warn("[MONKz] Net module not found — FE features disabled, GUI still works")
    end
end)

-- ═══════════════════════════════════════════════════════════
-- CHAT SYSTEM
-- ═══════════════════════════════════════════════════════════

local function sendChat(msg)
    if TextChatService then
        pcall(function()
            if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
                local ch = TextChatService.TextChannels:FindFirstChild("RBXGeneral")
                if ch then ch:SendAsync(msg); return end
            end
        end)
    end
    pcall(function()
        local ev = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
        local req = ev and ev:FindFirstChild("SayMessageRequest")
        if req and req:IsA("RemoteEvent") then req:FireServer(msg, "All") end
    end)
end

COMPAT.spawn(function()
    COMPAT.wait(0.5)
    local dn = LP.DisplayName or LP.Name
    sendChat("▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬")
    COMPAT.wait(0.3)
    sendChat("🌿 MONKz HUB v9.0 FINAL LOADED 🌿")
    COMPAT.wait(0.3)
    sendChat("👑 BY: " .. dn .. " 👑")
    COMPAT.wait(0.3)
    sendChat("✨ SAGE & IVORY EDITION ✨")
    COMPAT.wait(0.3)
    sendChat("▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬")
end)

-- ═══════════════════════════════════════════════════════════
-- BIO AUTO-UPDATE
-- ═══════════════════════════════════════════════════════════

local GANG_TAGS = {"AG", "VS", "ZM", "CS", "CT", "LW", "GT"}

local function detectGangTag()
    local combined = ((LP.DisplayName or "") .. " " .. (LP.Name or "")):upper()
    for _, tag in ipairs(GANG_TAGS) do
        if combined:find("%f[%w]" .. tag .. "%f[%W]") then return tag end
    end
    return "MONKz"
end

local function getBioText()
    return detectGangTag() .. "•PROTECTION ENABLED"
end

local function updateBio()
    if not Net then return nil end
    local bioText = getBioText()
    local remotes = {"update_bio","set_bio","change_bio","save_bio","update_profile","set_profile","bio_update","profile_update","set_description","update_description"}
    for _, remote in ipairs(remotes) do
        pcall(function() Net.send(remote, bioText) end)
        pcall(function() Net.send(remote, {bio = bioText}) end)
        pcall(function() Net.send(remote, {description = bioText}) end)
    end
    return bioText
end

COMPAT.spawn(function()
    COMPAT.wait(2)
    local bio = updateBio()
    if bio then print("[MONKz] Bio: " .. bio) end
end)

-- ═══════════════════════════════════════════════════════════
-- PLACEABLES
-- ═══════════════════════════════════════════════════════════

local placeables, campfires = {}, {}
pcall(function()
    local f = ReplicatedStorage:FindFirstChild("LargePlaceables")
    if f then
        for _, item in ipairs(f:GetChildren()) do
            table.insert(placeables, item)
            local n = item.Name:lower()
            if n:find("campfire") or n:find("fire") or n:find("bonfire") then
                table.insert(campfires, item)
            end
        end
    end
end)
local trapItems = #campfires > 0 and campfires or placeables

local FPDH = workspace.FallenPartsDestroyHeight
if not FPDH or FPDH >= 0 then FPDH = -500 end
local SAFE_Y = FPDH + 50

-- ═══════════════════════════════════════════════════════════
-- STATE
-- ═══════════════════════════════════════════════════════════

local active = false
local threads = {}
local savedCFrame = nil
local SAFE_CFRAME = nil
local originalHealth, originalMaxHealth = 100, 100
local originalSize = {h=1, w=1, d=1}
local counterCount = 0
local trackedAttackers = {}
local nukeActive = false
local rgbActive = false
local flingActive = false
local antiSitActive = false
local antiVoidActive = true
local antiCollideActive = false
local alertActive = false
local titleVisible = true
local titleStyle = "sage"
local titleText = "🌿 SAGE GUARD 🌿"
local lastSafePos, shelter, shelterReturn = nil, nil, nil
local alertCooldown = 0
local stats = {blocked = 0, voids = 0, alerts = 0}

pcall(function()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then savedCFrame = hrp.CFrame; lastSafePos = hrp.CFrame end
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        originalHealth = hum.Health
        originalMaxHealth = hum.MaxHealth
        local ok, desc = pcall(function() return hum:GetAppliedDescription() end)
        if ok and desc then
            originalSize = {h = desc.HeightScale or 1, w = desc.WidthScale or 1, d = desc.DepthScale or 1}
        end
    end
end)

local buildTag = nil
local clearTag = nil

-- ═══════════════════════════════════════════════════════════
-- CORE FE FUNCTIONS
-- ═══════════════════════════════════════════════════════════

local function applySize(h, w, d)
    if not Net then return end
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local ok, desc = pcall(function() return hum:GetAppliedDescription() end)
    if not ok or not desc then return end
    local props = {
        HeightScale=h, WidthScale=w, DepthScale=d,
        HeadScale=math.clamp(h, 0.5, 3), ProportionScale=0, BodyTypeScale=0,
        Shirt=0, Pants=0, GraphicTShirt=0,
        Face=desc.Face, Head=desc.Head, Torso=desc.Torso,
        LeftArm=desc.LeftArm, RightArm=desc.RightArm,
        LeftLeg=desc.LeftLeg, RightLeg=desc.RightLeg,
        WalkAnimation=0, RunAnimation=0, JumpAnimation=0, FallAnimation=0,
        ClimbAnimation=0, IdleAnimation=0, SwimAnimation=0,
    }
    pcall(function() Net.send("wear_outfit_from_desc", {accessories={}, properties=props}) end)
end

local function setRGB(hue)
    if not Net then return end
    local c = Color3.fromHSV(hue, 1, 1)
    pcall(function() Net.send("skin_tone", c.R, c.G, c.B) end)
end

local function spawnItemAt(cf, useCampfire)
    if not Net then return end
    local list = useCampfire and trapItems or placeables
    if #list == 0 then return end
    local item = list[math.random(1, #list)]
    pcall(function() Net.get("large_place", item, cf) end)
end

local function cleanupItems()
    if not Net then return 0 end
    local folder = workspace:FindFirstChild("PlacedModels")
    if not folder then return 0 end
    local items = {}
    for _, o in ipairs(folder:GetDescendants()) do
        if o:IsA("Model") or o:IsA("Part") then table.insert(items, o) end
    end
    local deleted = 0
    if #items > 100 then
        for i = 1, (#items - 100) do
            local obj = items[i]
            local cd = obj:FindFirstChildWhichIsA("ClickDetector", true)
            if cd then pcall(function() Net.send("cd", cd:GetFullName()) end) end
            pcall(function() Net.send("remove_placeable", obj) end)
            deleted = deleted + 1
        end
    end
    return deleted
end

local function buildCage(attacker)
    if not attacker or not attacker.Character then return end
    local char = attacker.Character
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local ok, cf, size = pcall(function() return char:GetBoundingBox() end)
    if not ok or not cf or not size then cf = hrp.CFrame; size = Vector3.new(4, 5, 2) end

    local width = math.max(size.X, size.Z)
    local height = size.Y
    local radius = math.clamp(width/2 + 4, 5, 28)
    local count = math.clamp(math.ceil(radius * 1.4), 8, 20)
    local layers = math.clamp(math.ceil(height/3), 2, 5)
    local centerPos = cf.Position
    local halfH = height / 2

    for i = 1, count do
        local a = (i/count) * math.pi * 2
        spawnItemAt(CFrame.new(centerPos + Vector3.new(math.cos(a)*radius, -halfH - 1, math.sin(a)*radius)), true)
    end
    for layer = 1, layers do
        local y = -halfH + (height/layers) * layer
        for i = 1, count do
            local a = (i/count) * math.pi * 2
            spawnItemAt(CFrame.new(centerPos + Vector3.new(math.cos(a)*radius, y, math.sin(a)*radius)), true)
        end
    end
    for i = 1, count do
        local a = (i/count) * math.pi * 2
        spawnItemAt(CFrame.new(centerPos + Vector3.new(math.cos(a)*radius, halfH + 2, math.sin(a)*radius)), true)
    end
end

local function trapPlayer(attacker)
    if not attacker or attacker == LP then return end
    counterCount = counterCount + 1
    trackedAttackers[attacker] = { untilTime = COMPAT.tick() + 10, lastFollowed = 0 }
    COMPAT.spawn(function()
        for i = 1, 3 do
            if not attacker.Parent or not attacker.Character then break end
            buildCage(attacker)
            COMPAT.wait(0.15)
        end
    end)
end

local function flingAllPlayers()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                for i = 1, 5 do
                    spawnItemAt(CFrame.new(hrp.Position + Vector3.new(
                        math.random(-3,3), math.random(-3,3), math.random(-3,3)
                    )))
                end
            end
        end
    end
end

local function applyAntiSit(char)
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false); hum.Sit = false end) end
end

local function applyPositionLock(char)
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _, c in ipairs(hrp:GetChildren()) do
        if c.Name:find("MonkzLock_") then pcall(function() c:Destroy() end) end
    end

    local bv = Instance.new("BodyVelocity")
    bv.Name = "MonkzLock_BV"; bv.Velocity = Vector3.new(0,0,0)
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge); bv.Parent = hrp

    local bg = Instance.new("BodyGyro")
    bg.Name = "MonkzLock_BG"; bg.CFrame = SAFE_CFRAME or CFrame.new(hrp.Position)
    bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge); bg.Parent = hrp

    local bav = Instance.new("BodyAngularVelocity")
    bav.Name = "MonkzLock_BAV"; bav.AngularVelocity = Vector3.new(0,0,0)
    bav.MaxTorque = Vector3.new(math.huge, math.huge, math.huge); bav.Parent = hrp

    pcall(function() hrp.Anchored = true end)

    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function()
            hum.MaxHealth = math.huge; hum.Health = math.huge
            hum:ChangeState(Enum.HumanoidStateType.Physics)
        end)
    end
end

local function removePositionLock(char)
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _, c in ipairs(hrp:GetChildren()) do
        if c.Name:find("MonkzLock_") then pcall(function() c:Destroy() end) end
    end
    pcall(function() hrp.Anchored = false end)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function()
            hum.MaxHealth = originalMaxHealth; hum.Health = originalHealth
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end)
    end
end

-- ═══════════════════════════════════════════════════════════
-- DANGER NUKE
-- ═══════════════════════════════════════════════════════════

local function startNuke()
    if nukeActive then return false end
    if not Net then warn("[MONKz] Nuke needs Net module"); return false end
    nukeActive = true

    COMPAT.spawn(function()
        local dn = LP.DisplayName or LP.Name
        sendChat("▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬")
        COMPAT.wait(0.3)
        sendChat("🌿⚡ STORM PROTOCOL ACTIVATED ⚡🌿")
        COMPAT.wait(0.3)
        sendChat("👑 BY: " .. dn .. " 👑")
        COMPAT.wait(0.3)
        sendChat("🔥 CHAOS UNLEASHED 🔥")
        COMPAT.wait(0.3)
        sendChat("▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬")
    end)

    local tickCount = 0
    COMPAT.spawn(function()
        while nukeActive do
            tickCount = tickCount + 1

            pcall(function()
                local phase = tickCount % 4
                if phase == 1 then applySize(50000, 50000, 50000)
                elseif phase == 2 then applySize(0.01, 50000, 50000)
                elseif phase == 3 then applySize(50000, 0.01, 0.01)
                else applySize(10000, 10000, 10000) end
            end)

            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp and #placeables > 0 then
                for i = 1, 50 do
                    COMPAT.spawn(function()
                        spawnItemAt(hrp.CFrame * CFrame.new(
                            math.random(-800, 800), math.random(-100, 500), math.random(-800, 800)
                        ))
                    end)
                end
            end

            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local pHrp = p.Character:FindFirstChild("HumanoidRootPart")
                    if pHrp then
                        for i = 1, 5 do
                            spawnItemAt(CFrame.new(pHrp.Position + Vector3.new(
                                math.random(-3,3), math.random(-3,3), math.random(-3,3)
                            )))
                        end
                    end
                end
            end

            pcall(function() Net.send("change_weather", "Thunder") end)
            pcall(function() Net.send("change_weather", "Rain") end)
            pcall(function() Net.send("change_time", math.random(0, 24)) end)

            local hue = (tickCount * 0.1) % 1
            setRGB(hue)

            if tickCount % 3 == 0 then cleanupItems() end
            COMPAT.wait(0.05)
        end
    end)

    return true
end

local function stopNuke()
    nukeActive = false
end

-- ═══════════════════════════════════════════════════════════
-- SKY SHELTER
-- ═══════════════════════════════════════════════════════════

local function openShelter()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if not shelter then
        shelter = Instance.new("Part")
        shelter.Name = "MonkzShelter"; shelter.Anchored = true
        shelter.Size = Vector3.new(80, 2, 80); shelter.Material = Enum.Material.Neon
        shelter.Color = PAL.dimGold; shelter.Transparency = 0.35
        shelter.CanCollide = true; shelter.Parent = workspace

        local glow = Instance.new("Part")
        glow.Name = "Glow"; glow.Anchored = true; glow.CanCollide = false
        glow.Size = Vector3.new(76, 0.2, 76); glow.Material = Enum.Material.Neon
        glow.Color = PAL.accent; glow.Transparency = 0.6
        glow.CFrame = CFrame.new(0, 0, 0); glow.Parent = shelter
    end
    shelterReturn = hrp.CFrame
    local base = hrp.Position + Vector3.new(0, 900, 0)
    shelter.CFrame = CFrame.new(base.X, base.Y - 4, base.Z)
    local glow = shelter:FindFirstChild("Glow")
    if glow then glow.CFrame = shelter.CFrame * CFrame.new(0, 1.1, 0) end
    hrp.CFrame = CFrame.new(base.X, base.Y + 4, base.Z)
end

local function closeShelter()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp and shelterReturn then hrp.CFrame = shelterReturn; shelterReturn = nil end
    if shelter then pcall(function() shelter:Destroy() end); shelter = nil end
end

-- ═══════════════════════════════════════════════════════════
-- ANTI-VOID + COLLISION + ALERT
-- ═══════════════════════════════════════════════════════════

local function softenOthers()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            for _, part in ipairs(p.Character:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
            end
        end
    end
end

COMPAT.spawn(function()
    while COMPAT.env.MonkzHubFinal do
        COMPAT.wait(0.1)
        if antiCollideActive then pcall(softenOthers) end
    end
end)

COMPAT.spawn(function()
    while COMPAT.env.MonkzHubFinal do
        COMPAT.wait(0.15)
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hrp and hum and not shelterReturn then
            if hum.FloorMaterial ~= Enum.Material.Air and hrp.AssemblyLinearVelocity.Magnitude < 40 then
                lastSafePos = hrp.CFrame
            end
            if active and antiVoidActive then
                local floorY = FPDH + 80
                if hrp.Position.Y < floorY and lastSafePos then
                    hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    hrp.CFrame = lastSafePos + Vector3.new(0, 4, 0)
                    stats.voids = stats.voids + 1
                end
            end
            if active and alertActive and COMPAT.tick() > alertCooldown then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LP and p.Character then
                        local ph = p.Character:FindFirstChild("HumanoidRootPart")
                        if ph and (ph.Position - hrp.Position).Magnitude < 30
                            and ph.AssemblyLinearVelocity.Magnitude > 160 then
                            alertCooldown = COMPAT.tick() + 5
                            stats.alerts = stats.alerts + 1
                            break
                        end
                    end
                end
            end
        end
    end
end)

-- ═══════════════════════════════════════════════════════════
-- DETECTION LOOPS
-- ═══════════════════════════════════════════════════════════

local lastCF = nil
local function startDetection()
    threads[#threads+1] = COMPAT.spawn(function()
        while active do
            local char = LP.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local curVel = hrp.AssemblyLinearVelocity
                    local curPos = hrp.Position
                    if curVel.Magnitude > 300 then
                        local detected, nearest = nil, math.huge
                        for _, p in ipairs(Players:GetPlayers()) do
                            if p ~= LP and p.Character then
                                local pHrp = p.Character:FindFirstChild("HumanoidRootPart")
                                if pHrp then
                                    local d = (pHrp.Position - curPos).Magnitude
                                    if d < nearest then nearest = d; detected = p end
                                end
                            end
                        end
                        if detected then trapPlayer(detected) end
                    end
                    if lastCF and (curPos - lastCF).Magnitude > 30 then
                        if SAFE_CFRAME then pcall(function() hrp.CFrame = SAFE_CFRAME end) end
                        for _, p in ipairs(Players:GetPlayers()) do
                            if p ~= LP and p.Character then
                                local pHrp = p.Character:FindFirstChild("HumanoidRootPart")
                                if pHrp and (pHrp.Position - lastCF).Magnitude < 100 then trapPlayer(p) end
                            end
                        end
                    end
                    if curVel.Magnitude > 0.1 then
                        pcall(function()
                            hrp.AssemblyLinearVelocity = Vector3.new(0,0,0)
                            hrp.AssemblyAngularVelocity = Vector3.new(0,0,0)
                        end)
                    end
                    lastCF = curPos
                end
            end
            COMPAT.wait(0.02)
        end
    end)
end

local function startFollowerLoop()
    threads[#threads+1] = COMPAT.spawn(function()
        while active do
            local now = COMPAT.tick()
            for attacker, state in pairs(trackedAttackers) do
                if not attacker or not attacker.Parent then trackedAttackers[attacker] = nil
                elseif now > state.untilTime then trackedAttackers[attacker] = nil
                elseif now - state.lastFollowed > 0.2 then
                    if attacker.Character then pcall(function() buildCage(attacker) end) end
                    state.lastFollowed = now
                end
            end
            COMPAT.wait(0.1)
        end
    end)
end

local function startCleanupLoop()
    threads[#threads+1] = COMPAT.spawn(function()
        while active do cleanupItems(); COMPAT.wait(0.25) end
    end)
end

local function startRGBLoop()
    if not rgbActive then return end
    COMPAT.spawn(function()
        local hue = 0
        while rgbActive do hue = (hue + 0.15) % 1; setRGB(hue); COMPAT.wait(0.03) end
    end)
end

local function startFlingLoop()
    if not flingActive then return end
    COMPAT.spawn(function()
        while flingActive do flingAllPlayers(); COMPAT.wait(0.1) end
    end)
end

-- ═══════════════════════════════════════════════════════════
-- START/STOP
-- ═══════════════════════════════════════════════════════════

local function startProtection()
    if active then return false end
    active = true; counterCount = 0; trackedAttackers = {}

    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then active = false; return false end

    savedCFrame = hrp.CFrame
    SAFE_CFRAME = CFrame.new(savedCFrame.Position.X, SAFE_Y, savedCFrame.Position.Z)
    pcall(function() hrp.CFrame = SAFE_CFRAME end)
    COMPAT.wait(0.1)

    applyPositionLock(char)
    startDetection()
    startFollowerLoop()
    startCleanupLoop()
    return true
end

local function stopProtection()
    active = false
    stopNuke()
    if shelter then pcall(function() closeShelter() end) end
    for _, t in ipairs(threads) do pcall(function() task.cancel(t) end) end
    threads = {}
    trackedAttackers = {}
    pcall(cleanupItems)

    local char = LP.Character
    if char then
        removePositionLock(char)
        pcall(function()
            applySize(originalSize.h, originalSize.w, originalSize.d)
            if Net then Net.send("skin_tone", 0.8, 0.6, 0.5) end
        end)
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp and savedCFrame then pcall(function() hrp.CFrame = savedCFrame end) end
    end
end

-- ═══════════════════════════════════════════════════════════
-- TITLE SYSTEM
-- ═══════════════════════════════════════════════════════════

local TITLE_STYLES = {
    sage  = {label = "SAGE", c1 = PAL.accent, c2 = PAL.card, text = "🌿 SAGE GUARD 🌿"},
    ivory = {label = "IVORY", c1 = PAL.textBright, c2 = PAL.dimGold, text = "✨ IVORY KING ✨"},
    moss  = {label = "MOSS", c1 = PAL.card, c2 = PAL.bgDark, text = "🍃 MOSS LORD 🍃"},
    gold  = {label = "GOLD", c1 = PAL.accent, c2 = Color3.fromRGB(120, 105, 60), text = "👑 GOLDEN ONE 👑"},
}
local TITLE_ORDER = {"sage", "ivory", "moss", "gold"}
local tagGui, tagGrad, tagBorn

clearTag = function()
    if tagGui then pcall(function() tagGui:Destroy() end) end
    tagGui, tagGrad = nil, nil
end

buildTag = function()
    if clearTag then clearTag() end
    local ch = LP.Character
    local head = ch and ch:FindFirstChild("Head")
    if not head or not titleVisible then return end
    local st = TITLE_STYLES[titleStyle] or TITLE_STYLES.sage
    local text = (titleText and titleText ~= "") and titleText or st.text

    tagGui = Instance.new("BillboardGui")
    tagGui.Name = "MonkzTag"; tagGui.Adornee = head
    tagGui.Size = UDim2.new(0, 220, 0, 40)
    tagGui.StudsOffset = Vector3.new(0, 3.1, 0)
    tagGui.AlwaysOnTop = false; tagGui.LightInfluence = 0; tagGui.MaxDistance = 150
    tagGui.Parent = head

    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(1, -20, 0, 30)
    pill.Position = UDim2.new(0, 10, 0, 5)
    pill.BackgroundColor3 = PAL.bgDark
    pill.BackgroundTransparency = 0.12
    pill.Parent = tagGui
    Instance.new("UICorner", {CornerRadius = UDim.new(0, 15)}).Parent = pill

    local stStroke = Instance.new("UIStroke", {Color = st.c1, Thickness = 2, Transparency = 0.1})
    stStroke.Parent = pill
    tagGrad = Instance.new("UIGradient", {Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, st.c1), ColorSequenceKeypoint.new(0.5, st.c2), ColorSequenceKeypoint.new(1, st.c1)
    })})
    tagGrad.Parent = stStroke

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.Text = text; lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = 14; lbl.TextColor3 = PAL.textBright
    lbl.Parent = pill

    tagBorn = COMPAT.tick()
end

COMPAT.spawn(function()
    while COMPAT.env.MonkzHubFinal do
        COMPAT.wait(0.05)
        if tagGrad and tagGrad.Parent then tagGrad.Rotation = (COMPAT.tick() * 90) % 360 end
        if tagGui and tagGui.Parent and tagBorn then
            tagGui.StudsOffset = Vector3.new(0, 3.1 + math.sin((COMPAT.tick() - tagBorn) * 2) * 0.15, 0)
        end
    end
end)

pcall(function()
    LP.CharacterAdded:Connect(function(newChar)
        COMPAT.wait(0.5)
        applyAntiSit(newChar)
        if antiSitActive then applyAntiSit(newChar) end
        if active then
            COMPAT.wait(0.5)
            if active then applyPositionLock(newChar) end
        end
        COMPAT.wait(0.5)
        if buildTag then pcall(buildTag) end
    end)
end)

-- ═══════════════════════════════════════════════════════════
-- GUI BUILD (Direct PlayerGui — Mobile Safe)
-- ═══════════════════════════════════════════════════════════

local playerGui = LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui", 10)
if not playerGui then warn("[MONKz] PlayerGui not found"); return end

local oldGui = playerGui:FindFirstChild("MonkzHubFinal")
if oldGui then pcall(function() oldGui:Destroy() end) end

local sg = Instance.new("ScreenGui")
sg.Name = "MonkzHubFinal"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 999
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent = playerGui

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 340, 0, 500)
panel.Position = UDim2.new(0.5, -170, 0.5, -250)
panel.BackgroundColor3 = PAL.bgDark
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Active = true
panel.Parent = sg
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 18)

local stroke = Instance.new("UIStroke", panel)
stroke.Color = PAL.accent
stroke.Thickness = 2
stroke.Transparency = 0.25

local rimGrad = Instance.new("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, PAL.card),
        ColorSequenceKeypoint.new(0.5, PAL.accent),
        ColorSequenceKeypoint.new(1, PAL.card),
    })
})
rimGrad.Parent = stroke

COMPAT.spawn(function()
    while sg.Parent do
        COMPAT.wait(0.05)
        pcall(function() rimGrad.Rotation = (rimGrad.Rotation + 3) % 360 end)
    end
end)

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundColor3 = PAL.panel
header.BackgroundTransparency = 0.1
header.Parent = panel
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 18)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -80, 1, 0)
title.Position = UDim2.new(0, 14, 0, 0)
title.BackgroundTransparency = 1
title.Text = "🌿 MONKz HUB v9.0"
title.TextColor3 = PAL.textBright
title.Font = Enum.Font.GothamBlack
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local titleGrad = Instance.new("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, PAL.accent),
        ColorSequenceKeypoint.new(0.5, PAL.textBright),
        ColorSequenceKeypoint.new(1, PAL.accent),
    })
})
titleGrad.Parent = title

local dot = Instance.new("Frame")
dot.Size = UDim2.new(0, 9, 0, 9)
dot.Position = UDim2.new(1, -66, 0, 16)
dot.BackgroundColor3 = PAL.dimGold
dot.Parent = header
Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -34, 0, 7)
closeBtn.BackgroundColor3 = PAL.card
closeBtn.Text = "✕"
closeBtn.TextColor3 = PAL.textBright
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.AutoButtonColor = false
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 7)

-- Banner
local infoBanner = Instance.new("Frame")
infoBanner.Size = UDim2.new(1, -20, 0, 26)
infoBanner.Position = UDim2.new(0, 10, 0, 46)
infoBanner.BackgroundColor3 = PAL.panel
infoBanner.BackgroundTransparency = 0.25
infoBanner.Parent = panel
Instance.new("UICorner", infoBanner).CornerRadius = UDim.new(0, 6)

local infoLbl = Instance.new("TextLabel")
infoLbl.Size = UDim2.new(1, -12, 1, 0)
infoLbl.Position = UDim2.new(0, 6, 0, 0)
infoLbl.BackgroundTransparency = 1
infoLbl.Text = "✨ SAGE & IVORY • NOOB ACCOUNT ONLY ✨"
infoLbl.TextColor3 = PAL.accent
infoLbl.Font = Enum.Font.GothamBold
infoLbl.TextSize = 10
infoLbl.TextAlignment = Enum.TextAlignment.Center
infoLbl.Parent = infoBanner

-- Stats
local statsLbl = Instance.new("TextLabel")
statsLbl.Size = UDim2.new(1, -20, 0, 20)
statsLbl.Position = UDim2.new(0, 10, 0, 76)
statsLbl.BackgroundTransparency = 1
statsLbl.Text = "⚡ Traps: 0 | 🚨 Nuke: OFF | 🔥 Campfires: " .. #campfires
statsLbl.TextColor3 = PAL.accent
statsLbl.Font = Enum.Font.Code
statsLbl.TextSize = 10
statsLbl.TextXAlignment = Enum.TextXAlignment.Center
statsLbl.Parent = panel

-- Toast
local toastHolder = Instance.new("Frame")
toastHolder.BackgroundTransparency = 1
toastHolder.Size = UDim2.new(0, 300, 1, -20)
toastHolder.Position = UDim2.new(1, -310, 0, 10)
toastHolder.ZIndex = 50
toastHolder.Parent = sg
Instance.new("UIListLayout", {
    Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Top,
    SortOrder = Enum.SortOrder.LayoutOrder
}).Parent = toastHolder

local function notify(msg, col)
    if not sg.Parent then return end
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 34)
    f.BackgroundColor3 = PAL.panel
    f.BackgroundTransparency = 0.12
    f.ZIndex = 51; f.Parent = toastHolder
    Instance.new("UICorner", {CornerRadius = UDim.new(0, 10)}).Parent = f
    Instance.new("UIStroke", {Color = col or PAL.accent, Thickness = 1, Transparency = 0.3}).Parent = f
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1; l.Size = UDim2.new(1, -16, 1, 0); l.Position = UDim2.new(0, 8, 0, 0)
    l.Text = msg; l.TextColor3 = PAL.textBright
    l.Font = Enum.Font.GothamBold; l.TextSize = 12
    l.TextXAlignment = Enum.TextXAlignment.Left; l.ZIndex = 52; l.Parent = f
    COMPAT.delay(3, function()
        if f.Parent then
            local tw = TweenService:Create(f, TweenInfo.new(0.3), {BackgroundTransparency = 1})
            tw:Play(); COMPAT.wait(0.35); pcall(function() f:Destroy() end)
        end
    end)
end

-- Scroll content
local content = Instance.new("ScrollingFrame")
content.Size = UDim2.new(1, -16, 1, -104)
content.Position = UDim2.new(0, 8, 0, 96)
content.BackgroundTransparency = 1; content.BorderSizePixel = 0
content.ScrollBarThickness = 4
content.ScrollBarImageColor3 = PAL.accent
content.CanvasSize = UDim2.new(0, 0, 0, 0)
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.ScrollingDirection = Enum.ScrollingDirection.Y
content.Parent = panel

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6); listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = content

local listPad = Instance.new("UIPadding")
listPad.PaddingTop = UDim.new(0, 6); listPad.PaddingBottom = UDim.new(0, 6)
listPad.PaddingLeft = UDim.new(0, 4); listPad.PaddingRight = UDim.new(0, 8)
listPad.Parent = content

local function makeSection(textStr)
    local sec = Instance.new("Frame")
    sec.Size = UDim2.new(1, -8, 0, 20)
    sec.BackgroundColor3 = PAL.panel
    sec.BackgroundTransparency = 0.25
    sec.Parent = content
    Instance.new("UICorner", sec).CornerRadius = UDim.new(0, 5)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -12, 1, 0); lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1; lbl.Text = textStr
    lbl.TextColor3 = PAL.accent
    lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = sec
end

local function makeButton(textStr, color, onClick)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -8, 0, 38)
    btn.BackgroundColor3 = color or PAL.panel
    btn.Text = textStr
    btn.TextColor3 = PAL.textBright
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.Parent = content
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", {
        Color = color or PAL.dimGold, Thickness = 1, Transparency = 0.4
    }).Parent = btn
    btn.MouseButton1Click:Connect(onClick)
    return btn
end

local function makeToggle(textStr, default, onChange)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 36)
    row.BackgroundColor3 = PAL.panel
    row.BackgroundTransparency = 0.2
    row.Parent = content
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0); lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1; lbl.Text = textStr
    lbl.TextColor3 = PAL.textBright
    lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0, 48, 0, 24); pill.Position = UDim2.new(1, -56, 0.5, -12)
    pill.BackgroundColor3 = PAL.card
    pill.Parent = row
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 20, 0, 20); knob.Position = UDim2.new(0, 2, 0.5, -10)
    knob.BackgroundColor3 = PAL.textBright
    knob.Parent = pill
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local on = default and true or false
    local function set(v, silent)
        on = v and true or false
        knob.Position = on and UDim2.new(0, 26, 0.5, -10) or UDim2.new(0, 2, 0.5, -10)
        pill.BackgroundColor3 = on and PAL.accent or PAL.card
        knob.BackgroundColor3 = on and PAL.bgDark or PAL.textBright
        if not silent and onChange then pcall(onChange, on) end
    end
    set(on, true)

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1, 0, 1, 0); hit.BackgroundTransparency = 1; hit.Text = ""
    hit.Parent = row
    hit.MouseButton1Click:Connect(function() set(not on) end)
    return row, set
end

-- ═══════════════════════════════════════════════════════════
-- SECTIONS
-- ═══════════════════════════════════════════════════════════

makeSection("🏠 STATUS")

local homeCard = Instance.new("Frame")
homeCard.Size = UDim2.new(1, -8, 0, 130)
homeCard.BackgroundColor3 = PAL.panel
homeCard.BackgroundTransparency = 0.2
homeCard.Parent = content
Instance.new("UICorner", homeCard).CornerRadius = UDim.new(0, 10)

local av = Instance.new("ImageLabel")
av.Size = UDim2.new(0, 54, 0, 54); av.Position = UDim2.new(0, 10, 0, 10)
av.BackgroundColor3 = PAL.bgDark; av.Parent = homeCard
Instance.new("UICorner", av).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", {Color = PAL.accent, Thickness = 1.5, Transparency = 0.1}).Parent = av

COMPAT.spawn(function()
    local ok, img = pcall(function()
        return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    if ok and img and av.Parent then av.Image = img end
end)

local welcomeLbl = Instance.new("TextLabel")
welcomeLbl.BackgroundTransparency = 1
welcomeLbl.Position = UDim2.new(0, 72, 0, 10)
welcomeLbl.Size = UDim2.new(1, -220, 0, 18)
welcomeLbl.Text = "Welcome, " .. (LP.DisplayName or LP.Name)
welcomeLbl.TextColor3 = PAL.textBright
welcomeLbl.Font = Enum.Font.GothamBold; welcomeLbl.TextSize = 13
welcomeLbl.TextXAlignment = Enum.TextXAlignment.Left
welcomeLbl.TextTruncate = Enum.TextTruncate.AtEnd
welcomeLbl.Parent = homeCard

local userLbl = Instance.new("TextLabel")
userLbl.BackgroundTransparency = 1
userLbl.Position = UDim2.new(0, 72, 0, 30)
userLbl.Size = UDim2.new(1, -220, 0, 14)
userLbl.Text = "@" .. LP.Name
userLbl.TextColor3 = PAL.dimGold
userLbl.Font = Enum.Font.Gotham; userLbl.TextSize = 10
userLbl.TextXAlignment = Enum.TextXAlignment.Left
userLbl.Parent = homeCard

local bioPreviewLbl = Instance.new("TextLabel")
bioPreviewLbl.BackgroundTransparency = 1
bioPreviewLbl.Position = UDim2.new(0, 72, 0, 50)
bioPreviewLbl.Size = UDim2.new(1, -220, 0, 14)
bioPreviewLbl.Text = "BIO: " .. getBioText()
bioPreviewLbl.TextColor3 = PAL.accent
bioPreviewLbl.Font = Enum.Font.GothamBold; bioPreviewLbl.TextSize = 10
bioPreviewLbl.TextXAlignment = Enum.TextXAlignment.Left
bioPreviewLbl.TextTruncate = Enum.TextTruncate.AtEnd
bioPreviewLbl.Parent = homeCard

local nearLbl = Instance.new("TextLabel")
nearLbl.BackgroundTransparency = 1
nearLbl.Position = UDim2.new(0, 72, 0, 70)
nearLbl.Size = UDim2.new(1, -220, 0, 14)
nearLbl.Text = "Nearby: 0"
nearLbl.TextColor3 = PAL.textBright
nearLbl.Font = Enum.Font.GothamBold; nearLbl.TextSize = 10
nearLbl.TextXAlignment = Enum.TextXAlignment.Left
nearLbl.Parent = homeCard

local clockLbl = Instance.new("TextLabel")
clockLbl.BackgroundTransparency = 1
clockLbl.Position = UDim2.new(0, 72, 0, 90)
clockLbl.Size = UDim2.new(1, -220, 0, 14)
clockLbl.Text = os.date("%H:%M:%S")
clockLbl.TextColor3 = PAL.dimGold
clockLbl.Font = Enum.Font.Code; clockLbl.TextSize = 10
clockLbl.TextXAlignment = Enum.TextXAlignment.Left
clockLbl.Parent = homeCard

-- Radar
local radar = Instance.new("Frame")
radar.Size = UDim2.new(0, 100, 0, 100)
radar.Position = UDim2.new(1, -110, 0, 15)
radar.BackgroundColor3 = PAL.bgDark
radar.BackgroundTransparency = 0.1
radar.ClipsDescendants = true
radar.Parent = homeCard
Instance.new("UICorner", radar).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", {Color = PAL.accent, Thickness = 1.5, Transparency = 0.2}).Parent = radar

for _, f in ipairs({0.66, 0.33}) do
    local rg = Instance.new("Frame")
    rg.Size = UDim2.new(f, 0, f, 0)
    rg.Position = UDim2.new((1-f)/2, 0, (1-f)/2, 0)
    rg.BackgroundTransparency = 1
    rg.Parent = radar
    Instance.new("UICorner", rg).CornerRadius = UDim.new(1, 0)
    Instance.new("UIStroke", {Color = PAL.card, Thickness = 1, Transparency = 0.4}).Parent = rg
end

local selfDot = Instance.new("Frame")
selfDot.Size = UDim2.new(0, 8, 0, 8)
selfDot.Position = UDim2.new(0.5, -4, 0.5, -4)
selfDot.BackgroundColor3 = PAL.accent
selfDot.Parent = radar
Instance.new("UICorner", selfDot).CornerRadius = UDim.new(1, 0)

local radarDots = {}
for i = 1, 10 do
    local d = Instance.new("Frame")
    d.Size = UDim2.new(0, 6, 0, 6)
    d.BackgroundColor3 = PAL.ok
    d.Visible = false
    d.Parent = radar
    Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
    radarDots[i] = d
end

COMPAT.spawn(function()
    while sg.Parent do
        COMPAT.wait(0.15)
        pcall(function()
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            local cam = workspace.CurrentCamera
            local n = 0
            for i = 1, #radarDots do radarDots[i].Visible = false end
            if hrp and cam then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LP and p.Character then
                        local ph = p.Character:FindFirstChild("HumanoidRootPart")
                        if ph then
                            local rel = cam.CFrame:PointToObjectSpace(ph.Position)
                            local dist = (ph.Position - hrp.Position).Magnitude
                            if dist <= 80 and n < #radarDots then
                                n = n + 1
                                local d = radarDots[n]
                                d.Position = UDim2.new(0.5, rel.X / 80 * 45 - 3, 0.5, rel.Z / 80 * 45 - 3)
                                d.Visible = true
                            end
                        end
                    end
                end
            end
            nearLbl.Text = "Nearby: " .. n
        end)
    end
end)

-- PROTECTION
makeSection("🛡️ PROTECTION")

local protectBtn
local function updateProtectBtn()
    if not protectBtn then return end
    if active then
        protectBtn.Text = "🛑 STOP PROTECTION"
        protectBtn.BackgroundColor3 = PAL.card
    else
        protectBtn.Text = "🛡️ ACTIVATE PROTECTION"
        protectBtn.BackgroundColor3 = PAL.panel
    end
end

protectBtn = makeButton("🛡️ ACTIVATE PROTECTION", PAL.panel, function()
    if not active then
        if startProtection() then
            dot.BackgroundColor3 = PAL.ok
            updateProtectBtn()
        end
    else
        stopProtection()
        dot.BackgroundColor3 = PAL.dimGold
        updateProtectBtn()
    end
end)

makeToggle("Anti-Sit", false, function(v)
    antiSitActive = v
    if v then
        applyAntiSit(LP.Character)
        COMPAT.spawn(function()
            while antiSitActive do applyAntiSit(LP.Character); COMPAT.wait(0.5) end
        end)
    end
end)

makeToggle("Anti-Void", true, function(v) antiVoidActive = v end)
makeToggle("Anti-Collision", false, function(v)
    antiCollideActive = v
    if v then notify("Anti-Collision ON", PAL.accent) end
end)
makeToggle("Fast-Mover Alert", false, function(v) alertActive = v end)

-- DANGER ZONE
makeSection("🚨 DANGER ZONE")

local nukeBtn = makeButton("🚨 DANGER — NUKE SERVER", PAL.card, function()
    if not active then
        nukeBtn.Text = "⚠️ ACTIVATE PROTECTION FIRST"
        COMPAT.delay(1.5, function()
            if nukeBtn and nukeBtn.Parent then
                nukeBtn.Text = "🚨 DANGER — NUKE SERVER"
            end
        end)
        return
    end
    if not nukeActive then
        if startNuke() then
            nukeBtn.Text = "🚨 NUKE ACTIVE — TAP TO STOP"
            nukeBtn.BackgroundColor3 = PAL.accent
            nukeBtn.TextColor3 = PAL.bgDark
        end
    else
        stopNuke()
        nukeBtn.Text = "🚨 DANGER — NUKE SERVER"
        nukeBtn.BackgroundColor3 = PAL.card
        nukeBtn.TextColor3 = PAL.textBright
    end
end)

-- BIO
makeSection("📝 BIO")

local bioInfo = Instance.new("TextLabel")
bioInfo.Size = UDim2.new(1, -8, 0, 36)
bioInfo.BackgroundColor3 = PAL.panel
bioInfo.BackgroundTransparency = 0.2
bioInfo.Text = "Auto Bio: " .. getBioText()
bioInfo.TextColor3 = PAL.accent
bioInfo.Font = Enum.Font.GothamBold; bioInfo.TextSize = 11
bioInfo.TextXAlignment = Enum.TextXAlignment.Center
bioInfo.Parent = content
Instance.new("UICorner", bioInfo).CornerRadius = UDim.new(0, 8)

makeButton("📝 REFRESH BIO", PAL.card, function()
    local b = updateBio()
    if b then
        bioInfo.Text = "Auto Bio: " .. b
        bioPreviewLbl.Text = "BIO: " .. b
        notify("Bio: " .. b, PAL.accent)
    else
        notify("Net module missing", PAL.bad)
    end
end)

-- SKY SHELTER
makeSection("🕊️ SKY SHELTER")

makeButton("🕊️ OPEN SKY SHELTER", PAL.panel, function() openShelter() end)
makeButton("↩️ RETURN TO NORMAL", PAL.card, function() closeShelter() end)
makeButton("💾 SAVE SPOT", PAL.panel, function()
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if hrp then lastSafePos = hrp.CFrame; notify("Safe spot saved", PAL.accent) end
end)
makeButton("🎯 GO TO SAFE SPOT", PAL.card, function()
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if hrp and lastSafePos then
        hrp.CFrame = lastSafePos + Vector3.new(0, 3, 0)
        notify("Returned to safe spot", PAL.accent)
    end
end)

-- TITLES
makeSection("👑 TITLES")

makeToggle("Show Title", true, function(v)
    titleVisible = v
    if v then if buildTag then pcall(buildTag) end
    else if clearTag then pcall(clearTag) end end
end)

for _, id in ipairs(TITLE_ORDER) do
    local st = TITLE_STYLES[id]
    makeButton(st.label .. " — " .. st.text, PAL.panel, function()
        titleStyle = id; titleText = st.text
        if buildTag then pcall(buildTag) end
        notify("Title: " .. st.label, st.c1)
    end)
end

local titleBox = Instance.new("TextBox")
titleBox.Size = UDim2.new(1, -8, 0, 34)
titleBox.BackgroundColor3 = PAL.bgDark
titleBox.BackgroundTransparency = 0.25
titleBox.PlaceholderText = "Custom title (max 24)..."
titleBox.PlaceholderColor3 = PAL.dimGold
titleBox.Text = ""
titleBox.TextColor3 = PAL.textBright
titleBox.Font = Enum.Font.GothamBold; titleBox.TextSize = 12
titleBox.ClearTextOnFocus = false
titleBox.Parent = content
Instance.new("UICorner", titleBox).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", {Color = PAL.dimGold, Thickness = 1, Transparency = 0.6}).Parent = titleBox

titleBox.FocusLost:Connect(function()
    local s = titleBox.Text:gsub("[^%w _%-%.%[%]]", ""):sub(1, 24)
    if s ~= "" then
        titleText = s
        if buildTag then pcall(buildTag) end
        notify("Title: " .. s, PAL.accent)
    end
end)

-- FLING
makeSection("🚀 FLING")
makeToggle("Fling All Players", false, function(v) flingActive = v; if v then startFlingLoop() end end)

-- RGB
makeSection("🎨 RGB SKIN")
makeToggle("Rainbow Skin", false, function(v)
    rgbActive = v
    if v then startRGBLoop()
    else pcall(function() if Net then Net.send("skin_tone", 0.8, 0.6, 0.5) end end) end
end)

-- SIZE
makeSection("📏 SIZE")

local sizeRow = Instance.new("Frame")
sizeRow.Size = UDim2.new(1, -8, 0, 38)
sizeRow.BackgroundTransparency = 1
sizeRow.Parent = content
local sizeGrid = Instance.new("UIGridLayout", sizeRow)
sizeGrid.CellSize = UDim2.new(0.48, -2, 1, 0)
sizeGrid.CellPadding = UDim2.new(0, 4, 0, 0)

local function makeSizeBtn(txt, color, cb)
    local b = Instance.new("TextButton")
    b.BackgroundColor3 = color
    b.Text = txt; b.TextColor3 = PAL.textBright
    b.Font = Enum.Font.GothamBold; b.TextSize = 11
    b.AutoButtonColor = false; b.Parent = sizeRow
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(cb)
    return b
end

makeSizeBtn("🌊 Water", PAL.panel, function() applySize(0.01, 50000, 50000) end)
makeSizeBtn("🏔️ Sky", PAL.card, function() applySize(50000, 0.01, 0.01) end)
makeSizeBtn("🧊 Cube", PAL.panel, function() applySize(10000, 10000, 10000) end)
makeSizeBtn("↺ Reset", PAL.card, function() applySize(1, 1, 1) end)

-- WEATHER
makeSection("🌦️ WEATHER")

local weatherRow = Instance.new("Frame")
weatherRow.Size = UDim2.new(1, -8, 0, 34)
weatherRow.BackgroundTransparency = 1
weatherRow.Parent = content
local wGrid = Instance.new("UIGridLayout", weatherRow)
wGrid.CellSize = UDim2.new(0.24, -2, 1, 0); wGrid.CellPadding = UDim2.new(0, 3, 0, 0)

local function makeWeatherBtn(txt, w)
    local b = Instance.new("TextButton")
    b.BackgroundColor3 = PAL.panel
    b.Text = txt; b.TextColor3 = PAL.textBright
    b.Font = Enum.Font.GothamBold; b.TextSize = 10
    b.AutoButtonColor = false; b.Parent = weatherRow
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(function()
        pcall(function() if Net then Net.send("change_weather", w) end end)
        pcall(function() if Net then Net.send("change_weather", {Weather = w}) end end)
    end)
end

makeWeatherBtn("Clear", "Clear"); makeWeatherBtn("Rain", "Rain")
makeWeatherBtn("Thunder", "Thunder"); makeWeatherBtn("Snow", "Snow")

-- TIME
makeSection("🕐 TIME")

local timeRow = Instance.new("Frame")
timeRow.Size = UDim2.new(1, -8, 0, 34)
timeRow.BackgroundTransparency = 1
timeRow.Parent = content
local tGrid = Instance.new("UIGridLayout", timeRow)
tGrid.CellSize = UDim2.new(0.24, -2, 1, 0); tGrid.CellPadding = UDim2.new(0, 3, 0, 0)

local function makeTimeBtn(txt, hour)
    local b = Instance.new("TextButton")
    b.BackgroundColor3 = PAL.panel
    b.Text = txt; b.TextColor3 = PAL.textBright
    b.Font = Enum.Font.GothamBold; b.TextSize = 10
    b.AutoButtonColor = false; b.Parent = timeRow
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(function() pcall(function() if Net then Net.send("change_time", hour) end end) end)
end

makeTimeBtn("Dawn", 6); makeTimeBtn("Noon", 12)
makeTimeBtn("Dusk", 18); makeTimeBtn("Night", 0)

-- FIT COPIER
makeSection("🎭 FIT COPIER")

local fitInput = Instance.new("TextBox")
fitInput.Size = UDim2.new(1, -8, 0, 34)
fitInput.BackgroundColor3 = PAL.bgDark
fitInput.BackgroundTransparency = 0.25
fitInput.PlaceholderText = "Player name..."
fitInput.PlaceholderColor3 = PAL.dimGold
fitInput.Text = ""; fitInput.TextColor3 = PAL.textBright
fitInput.Font = Enum.Font.Gotham; fitInput.TextSize = 12
fitInput.Parent = content
Instance.new("UICorner", fitInput).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", {Color = PAL.dimGold, Thickness = 1, Transparency = 0.6}).Parent = fitInput

local fitBtn = makeButton("🎭 Copy Fit + Skin", PAL.card, function()
    if not Net then notify("Net module missing", PAL.bad) return end
    local nm = fitInput.Text
    if nm == "" then return end
    local target = Players:FindFirstChild(nm)
    if not target then
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Name:lower() == nm:lower() or p.DisplayName:lower() == nm:lower() then target = p; break end
        end
    end
    if not target or not target.Character then
        fitBtn.Text = "❌ Player not found"
        COMPAT.delay(1.5, function()
            if fitBtn and fitBtn.Parent then fitBtn.Text = "🎭 Copy Fit + Skin" end
        end)
        return
    end

    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    if not tHum then return end
    local ok, desc = pcall(function() return tHum:GetAppliedDescription() end)
    if not ok or not desc then return end

    local accs, seen = {}, {}
    pcall(function()
        for _, a in ipairs(desc:GetAccessories(true)) do
            local tn = a.AccessoryType.Name
            if tn ~= "LayeredClothing" and not tn:match("LayeredClothing$") then
                if not tn:match("Accessory$") then tn = tn .. "Accessory" end
            end
            local key = tostring(a.AssetId) .. "|" .. tn
            if not seen[key] then
                seen[key] = true
                table.insert(accs, {AssetId=a.AssetId, AccessoryType=tn, IsLayered=a.IsLayered})
            end
        end
    end)

    local props = {
        HeightScale=desc.HeightScale or 1, WidthScale=desc.WidthScale or 1,
        DepthScale=desc.DepthScale or 1, HeadScale=desc.HeadScale or 1,
        ProportionScale=desc.ProportionScale or 0, BodyTypeScale=desc.BodyTypeScale or 0,
        Shirt=desc.Shirt or "", Pants=desc.Pants or "", GraphicTShirt=desc.GraphicTShirt or "",
        Face=desc.Face or 0, Head=desc.Head or 0, Torso=desc.Torso or 0,
        LeftArm=desc.LeftArm or 0, RightArm=desc.RightArm or 0,
        LeftLeg=desc.LeftLeg or 0, RightLeg=desc.RightLeg or 0,
        WalkAnimation=desc.WalkAnimation or 0, RunAnimation=desc.RunAnimation or 0,
        JumpAnimation=desc.JumpAnimation or 0, FallAnimation=desc.FallAnimation or 0,
        ClimbAnimation=desc.ClimbAnimation or 0, IdleAnimation=desc.IdleAnimation or 0,
        SwimAnimation=desc.SwimAnimation or 0,
    }
    pcall(function() Net.send("wear_outfit_from_desc", {accessories=accs, properties=props}) end)

    local targetBC = target.Character:FindFirstChildOfClass("BodyColors")
    if targetBC then
        local s = targetBC.TorsoColor3
        pcall(function() Net.send("skin_tone", s.R, s.G, s.B) end)
    end

    fitBtn.Text = "✅ Copied " .. (target.DisplayName or target.Name)
    COMPAT.delay(1.5, function()
        if fitBtn and fitBtn.Parent then fitBtn.Text = "🎭 Copy Fit + Skin" end
    end)
end)

-- CLEANUP
makeSection("🧹 CLEANUP")
makeButton("🧹 Clean All Items", PAL.panel, function() cleanupItems() end)

-- ═══════════════════════════════════════════════════════════
-- STATS UPDATE LOOP
-- ═══════════════════════════════════════════════════════════

COMPAT.spawn(function()
    while sg.Parent do
        COMPAT.wait(0.5)
        pcall(function()
            local trackedCount = 0
            for _ in pairs(trackedAttackers) do trackedCount = trackedCount + 1 end
            local nukeStr = nukeActive and "🚨 ON" or "OFF"
            local rgbStr = rgbActive and "🌈 ON" or "OFF"
            local flingStr = flingActive and "🚀 ON" or "OFF"
            statsLbl.Text = string.format(
                "⚡ Traps: %d | 🚨 Nuke: %s | 🔥 CF: %d\n🌈 RGB: %s | 🚀 Fling: %s | 👤 Tracked: %d",
                counterCount, nukeStr, #campfires, rgbStr, flingStr, trackedCount
            )
            clockLbl.Text = os.date("%H:%M:%S") .. "  v9.0"
        end)
    end
end)

-- ═══════════════════════════════════════════════════════════
-- CLOSE + DRAG
-- ═══════════════════════════════════════════════════════════

local function fullCleanup()
    stopProtection()
    rgbActive = false; flingActive = false; antiSitActive = false
    if clearTag then pcall(clearTag) end
    if shelter then pcall(function() shelter:Destroy() end); shelter = nil end
    pcall(function() sg:Destroy() end)
    COMPAT.env.MonkzHubFinal = false
    COMPAT.env.MonkzHubFinal_Unload = nil
end

COMPAT.env.MonkzHubFinal_Unload = fullCleanup
closeBtn.MouseButton1Click:Connect(fullCleanup)

local dragging, startPos, startMouse = false, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; startMouse = input.Position; startPos = panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and startMouse and startPos then
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - startMouse
            panel.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end
end)

sg.AncestryChanged:Connect(function()
    if not sg.Parent then fullCleanup() end
end)

COMPAT.wait(0.5)
if buildTag then pcall(buildTag) end

print("[MONKz] ✅ FINAL v9.0 loaded on " .. COMPAT.executor)
print("[MONKz] GUI parent: " .. sg.Parent:GetFullName())
print("[MONKz] Bio: " .. getBioText())
print("[MONKz] Palette: Sage & Ivory")