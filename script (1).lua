-- ═══════════════════════════════════════════════════════════════════════════
--   🌿 MONKz HUB v9.1 [FINAL FIXED] — SAGE & IVORY 🌿
--   ─────────────────────────────────────────────────────────────────────────
--   🤡 NOT MADE BY AI — FULLY MADE BY MoNkz
--   ✅ FIXED: Instance.new table-parent crash (GUI now fully renders)
--   ✅ FIXED: Mobile responsive UIScale fit
--   ✅ Net optional • Anti-Bang • Nuke • Bio • Shelter • Title • Radar • Fit
-- ═══════════════════════════════════════════════════════════════════════════

local COMPAT = {}
COMPAT.executor = "Unknown"
COMPAT.env = _G
pcall(function()
    if getgenv then local ok, e = pcall(getgenv); if ok and e then COMPAT.env = e end end
end)

if COMPAT.env.MonkzHubFinal_Unload then pcall(COMPAT.env.MonkzHubFinal_Unload) end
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

print("[MONKz] v9.1 loading on: " .. COMPAT.executor)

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
if not LP then return end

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
-- PROPER INSTANCE HELPER (NO TABLE-AS-PARENT BUG)
-- ═══════════════════════════════════════════════════════════
local function mk(cls, props, parent)
    local o = Instance.new(cls)
    if props then
        for k, v in pairs(props) do
            o[k] = v
        end
    end
    if parent then o.Parent = parent end
    return o
end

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
    if not Net then warn("[MONKz] Net module missing — FE disabled, GUI still works") end
end)

-- ═══════════════════════════════════════════════════════════
-- CHAT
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
    sendChat("🌿 MONKz HUB v9.1 FINAL LOADED 🌿")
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
    local b = updateBio()
    if b then print("[MONKz] Bio: " .. b) end
end)

-- ═══════════════════════════════════════════════════════════
-- PLACEABLES & STATE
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
-- CORE FE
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
    local bv = mk("BodyVelocity", {Name="MonkzLock_BV", Velocity=Vector3.new(0,0,0), MaxForce=Vector3.new(math.huge,math.huge,math.huge)}, hrp)
    local bg = mk("BodyGyro", {Name="MonkzLock_BG", CFrame=SAFE_CFRAME or CFrame.new(hrp.Position), MaxTorque=Vector3.new(math.huge,math.huge,math.huge)}, hrp)
    mk("BodyAngularVelocity", {Name="MonkzLock_BAV", AngularVelocity=Vector3.new(0,0,0), MaxTorque=Vector3.new(math.huge,math.huge,math.huge)}, hrp)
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
    if not Net then warn("[MONKz] Nuke needs Net"); return false end
    nukeActive = true
    COMPAT.spawn(function()
        local dn = LP.DisplayName or LP.Name
        sendChat("▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬")
        COMPAT.wait(0.3); sendChat("🌿⚡ STORM PROTOCOL ACTIVATED ⚡🌿")
        COMPAT.wait(0.3); sendChat("👑 BY: " .. dn .. " 👑")
        COMPAT.wait(0.3); sendChat("🔥 CHAOS UNLEASHED 🔥")
        COMPAT.wait(0.3); sendChat("▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬")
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
                        spawnItemAt(hrp.CFrame * CFrame.new(math.random(-800,800), math.random(-100,500), math.random(-800,800)))
                    end)
                end
            end
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local pHrp = p.Character:FindFirstChild("HumanoidRootPart")
                    if pHrp then
                        for i = 1, 5 do
                            spawnItemAt(CFrame.new(pHrp.Position + Vector3.new(math.random(-3,3), math.random(-3,3), math.random(-3,3))))
                        end
                    end
                end
            end
            pcall(function() Net.send("change_weather", "Thunder") end)
            pcall(function() Net.send("change_weather", "Rain") end)
            pcall(function() Net.send("change_time", math.random(0, 24)) end)
            setRGB((tickCount * 0.1) % 1)
            if tickCount % 3 == 0 then cleanupItems() end
            COMPAT.wait(0.05)
        end
    end)
    return true
end

local function stopNuke() nukeActive = false end

-- ═══════════════════════════════════════════════════════════
-- SKY SHELTER
-- ═══════════════════════════════════════════════════════════
local function openShelter()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if not shelter then
        shelter = mk("Part", {Name="MonkzShelter", Anchored=true, Size=Vector3.new(80,2,80), Material=Enum.Material.Neon, Color=PAL.dimGold, Transparency=0.35, CanCollide=true}, workspace)
        mk("Part", {Name="Glow", Anchored=true, CanCollide=false, Size=Vector3.new(76,0.2,76), Material=Enum.Material.Neon, Color=PAL.accent, Transparency=0.6, CFrame=CFrame.new(0,0,0)}, shelter)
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
-- LOOPS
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
                    hrp.AssemblyLinearVelocity = Vector3.new(0,0,0)
                    hrp.CFrame = lastSafePos + Vector3.new(0,4,0)
                    stats.voids = stats.voids + 1
                end
            end
            if active and alertActive and COMPAT.tick() > alertCooldown then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LP and p.Character then
                        local ph = p.Character:FindFirstChild("HumanoidRootPart")
                        if ph and (ph.Position - hrp.Position).Magnitude < 30 and ph.AssemblyLinearVelocity.Magnitude > 160 then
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
    startDetection(); startFollowerLoop(); startCleanupLoop()
    return true
end

local function stopProtection()
    active = false
    stopNuke()
    if shelter then pcall(function() closeShelter() end) end
    for _, t in ipairs(threads) do pcall(function() task.cancel(t) end) end
    threads = {}; trackedAttackers = {}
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
-- TITLE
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

    tagGui = mk("BillboardGui", {Name="MonkzTag", Adornee=head, Size=UDim2.new(0,220,0,40), StudsOffset=Vector3.new(0,3.1,0), AlwaysOnTop=false, LightInfluence=0, MaxDistance=150}, head)
    local pill = mk("Frame", {Size=UDim2.new(1,-20,0,30), Position=UDim2.new(0,10,0,5), BackgroundColor3=PAL.bgDark, BackgroundTransparency=0.12}, tagGui)
    mk("UICorner", {CornerRadius=UDim.new(0,15)}, pill)
    local stStroke = mk("UIStroke", {Color=st.c1, Thickness=2, Transparency=0.1}, pill)
    tagGrad = mk("UIGradient", {Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0, st.c1), ColorSequenceKeypoint.new(0.5, st.c2), ColorSequenceKeypoint.new(1, st.c1)
    })}, stStroke)
    mk("TextLabel", {BackgroundTransparency=1, Size=UDim2.new(1,0,1,0), Text=text, Font=Enum.Font.GothamBlack, TextSize=14, TextColor3=PAL.textBright}, pill)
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
        if active then COMPAT.wait(0.5); if active then applyPositionLock(newChar) end end
        COMPAT.wait(0.5)
        if buildTag then pcall(buildTag) end
    end)
end)

-- ═══════════════════════════════════════════════════════════
-- GUI (PROPERLY BUILT WITH mk() — NO TABLE-PARENT CRASH)
-- ═══════════════════════════════════════════════════════════
local playerGui = LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui", 10)
if not playerGui then return end

local oldGui = playerGui:FindFirstChild("MonkzHubFinal")
if oldGui then pcall(function() oldGui:Destroy() end) end

local sg = mk("ScreenGui", {Name="MonkzHubFinal", ResetOnSpawn=false, IgnoreGuiInset=true, DisplayOrder=999, ZIndexBehavior=Enum.ZIndexBehavior.Sibling}, playerGui)

local panel = mk("Frame", {Size=UDim2.new(0,340,0,500), Position=UDim2.new(0.5,-170,0.5,-250), BackgroundColor3=PAL.bgDark, BackgroundTransparency=0.08, BorderSizePixel=0, Active=true}, sg)
mk("UICorner", {CornerRadius=UDim.new(0,18)}, panel)

local uiScale = mk("UIScale", {Scale=1}, panel)
local function updateScale()
    local cam = workspace.CurrentCamera
    if cam then
        local vp = cam.ViewportSize
        local s = math.min((vp.X - 20) / 340, (vp.Y - 20) / 500)
        uiScale.Scale = math.clamp(s, 0.55, 1)
    end
end
updateScale()
pcall(function()
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end)

local stroke = mk("UIStroke", {Color=PAL.accent, Thickness=2, Transparency=0.25}, panel)
local rimGrad = mk("UIGradient", {Color=ColorSequence.new({
    ColorSequenceKeypoint.new(0, PAL.card),
    ColorSequenceKeypoint.new(0.5, PAL.accent),
    ColorSequenceKeypoint.new(1, PAL.card),
})}, stroke)

COMPAT.spawn(function()
    while sg.Parent do
        COMPAT.wait(0.05)
        pcall(function() rimGrad.Rotation = (rimGrad.Rotation + 3) % 360 end)
    end
end)

-- Header
local header = mk("Frame", {Size=UDim2.new(1,0,0,42), BackgroundColor3=PAL.panel, BackgroundTransparency=0.1}, panel)
mk("UICorner", {CornerRadius=UDim.new(0,18)}, header)

local title = mk("TextLabel", {Size=UDim2.new(1,-80,1,0), Position=UDim2.new(0,14,0,0), BackgroundTransparency=1, Text="🌿 MONKz HUB v9.1", TextColor3=PAL.textBright, Font=Enum.Font.GothamBlack, TextSize=15, TextXAlignment=Enum.TextXAlignment.Left}, header)
mk("UIGradient", {Color=ColorSequence.new({
    ColorSequenceKeypoint.new(0, PAL.accent),
    ColorSequenceKeypoint.new(0.5, PAL.textBright),
    ColorSequenceKeypoint.new(1, PAL.accent),
})}, title)

local dot = mk("Frame", {Size=UDim2.new(0,9,0,9), Position=UDim2.new(1,-66,0,16), BackgroundColor3=PAL.dimGold}, header)
mk("UICorner", {CornerRadius=UDim.new(1,0)}, dot)

local closeBtn = mk("TextButton", {Size=UDim2.new(0,28,0,28), Position=UDim2.new(1,-34,0,7), BackgroundColor3=PAL.card, Text="✕", TextColor3=PAL.textBright, Font=Enum.Font.GothamBold, TextSize=13, AutoButtonColor=false}, header)
mk("UICorner", {CornerRadius=UDim.new(0,7)}, closeBtn)

-- Banner
local infoBanner = mk("Frame", {Size=UDim2.new(1,-20,0,26), Position=UDim2.new(0,10,0,46), BackgroundColor3=PAL.panel, BackgroundTransparency=0.25}, panel)
mk("UICorner", {CornerRadius=UDim.new(0,6)}, infoBanner)
mk("TextLabel", {Size=UDim2.new(1,-12,1,0), Position=UDim2.new(0,6,0,0), BackgroundTransparency=1, Text="✨ SAGE & IVORY • NOOB ACCOUNT ONLY ✨", TextColor3=PAL.accent, Font=Enum.Font.GothamBold, TextSize=10, TextAlignment=Enum.TextAlignment.Center}, infoBanner)

-- Stats
local statsLbl = mk("TextLabel", {Size=UDim2.new(1,-20,0,20), Position=UDim2.new(0,10,0,76), BackgroundTransparency=1, Text="⚡ Traps: 0 | 🚨 Nuke: OFF | 🔥 Campfires: "..#campfires, TextColor3=PAL.accent, Font=Enum.Font.Code, TextSize=10, TextXAlignment=Enum.TextXAlignment.Center}, panel)

-- Toast
local toastHolder = mk("Frame", {BackgroundTransparency=1, Size=UDim2.new(0,300,1,-20), Position=UDim2.new(1,-310,0,10), ZIndex=50}, sg)
mk("UIListLayout", {Padding=UDim.new(0,6), VerticalAlignment=Enum.VerticalAlignment.Top, SortOrder=Enum.SortOrder.LayoutOrder}, toastHolder)

local function notify(msg, col)
    if not sg.Parent then return end
    local f = mk("Frame", {Size=UDim2.new(1,0,0,34), BackgroundColor3=PAL.panel, BackgroundTransparency=0.12, ZIndex=51}, toastHolder)
    mk("UICorner", {CornerRadius=UDim.new(0,10)}, f)
    mk("UIStroke", {Color=col or PAL.accent, Thickness=1, Transparency=0.3}, f)
    mk("TextLabel", {BackgroundTransparency=1, Size=UDim2.new(1,-16,1,0), Position=UDim2.new(0,8,0,0), Text=msg, TextColor3=PAL.textBright, Font=Enum.Font.GothamBold, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=52}, f)
    COMPAT.delay(3, function()
        if f.Parent then
            pcall(function()
                local tw = TweenService:Create(f, TweenInfo.new(0.3), {BackgroundTransparency=1})
                tw:Play()
            end)
            COMPAT.wait(0.35)
            pcall(function() f:Destroy() end)
        end
    end)
end

-- Content scroll
local content = mk("ScrollingFrame", {Size=UDim2.new(1,-16,1,-104), Position=UDim2.new(0,8,0,96), BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=4, ScrollBarImageColor3=PAL.accent, CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y, ScrollingDirection=Enum.ScrollingDirection.Y}, panel)
mk("UIListLayout", {Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder}, content)
mk("UIPadding", {PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,6), PaddingLeft=UDim.new(0,4), PaddingRight=UDim.new(0,8)}, content)

local function makeSection(textStr)
    local sec = mk("Frame", {Size=UDim2.new(1,-8,0,20), BackgroundColor3=PAL.panel, BackgroundTransparency=0.25}, content)
    mk("UICorner", {CornerRadius=UDim.new(0,5)}, sec)
    mk("TextLabel", {Size=UDim2.new(1,-12,1,0), Position=UDim2.new(0,8,0,0), BackgroundTransparency=1, Text=textStr, TextColor3=PAL.accent, Font=Enum.Font.GothamBold, TextSize=11, TextXAlignment=Enum.TextXAlignment.Left}, sec)
end

local function makeButton(textStr, color, onClick)
    local btn = mk("TextButton", {Size=UDim2.new(1,-8,0,38), BackgroundColor3=color or PAL.panel, Text=textStr, TextColor3=PAL.textBright, Font=Enum.Font.GothamBold, TextSize=12, AutoButtonColor=false}, content)
    mk("UICorner", {CornerRadius=UDim.new(0,8)}, btn)
    mk("UIStroke", {Color=color or PAL.dimGold, Thickness=1, Transparency=0.4}, btn)
    btn.MouseButton1Click:Connect(onClick)
    return btn
end

local function makeToggle(textStr, default, onChange)
    local row = mk("Frame", {Size=UDim2.new(1,-8,0,36), BackgroundColor3=PAL.panel, BackgroundTransparency=0.2}, content)
    mk("UICorner", {CornerRadius=UDim.new(0,8)}, row)
    mk("TextLabel", {Size=UDim2.new(1,-70,1,0), Position=UDim2.new(0,10,0,0), BackgroundTransparency=1, Text=textStr, TextColor3=PAL.textBright, Font=Enum.Font.GothamBold, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left}, row)

    local pill = mk("Frame", {Size=UDim2.new(0,48,0,24), Position=UDim2.new(1,-56,0.5,-12), BackgroundColor3=PAL.card}, row)
    mk("UICorner", {CornerRadius=UDim.new(1,0)}, pill)
    local knob = mk("Frame", {Size=UDim2.new(0,20,0,20), Position=UDim2.new(0,2,0.5,-10), BackgroundColor3=PAL.textBright}, pill)
    mk("UICorner", {CornerRadius=UDim.new(1,0)}, knob)

    local on = default and true or false
    local function set(v, silent)
        on = v and true or false
        knob.Position = on and UDim2.new(0,26,0.5,-10) or UDim2.new(0,2,0.5,-10)
        pill.BackgroundColor3 = on and PAL.accent or PAL.card
        knob.BackgroundColor3 = on and PAL.bgDark or PAL.textBright
        if not silent and onChange then pcall(onChange, on) end
    end
    set(on, true)

    local hit = mk("TextButton", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""}, row)
    hit.MouseButton1Click:Connect(function() set(not on) end)
    return row, set
end

-- ═══════════════════════════════════════════════════════════
-- SECTIONS
-- ═══════════════════════════════════════════════════════════
makeSection("🏠 STATUS")
local homeCard = mk("Frame", {Size=UDim2.new(1,-8,0,130), BackgroundColor3=PAL.panel, BackgroundTransparency=0.2}, content)
mk("UICorner", {CornerRadius=UDim.new(0,10)}, homeCard)

local av = mk("ImageLabel", {Size=UDim2.new(0,54,0,54), Position=UDim2.new(0,10,0,10), BackgroundColor3=PAL.bgDark}, homeCard)
mk("UICorner", {CornerRadius=UDim.new(1,0)}, av)
mk("UIStroke", {Color=PAL.accent, Thickness=1.5, Transparency=0.1}, av)
COMPAT.spawn(function()
    local ok, img = pcall(function()
        return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    if ok and img and av.Parent then av.Image = img end
end)

mk("TextLabel", {BackgroundTransparency=1, Position=UDim2.new(0,72,0,10), Size=UDim2.new(1,-220,0,18), Text="Welcome, "..(LP.DisplayName or LP.Name), TextColor3=PAL.textBright, Font=Enum.Font.GothamBold, TextSize=13, TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd}, homeCard)
mk("TextLabel", {BackgroundTransparency=1, Position=UDim2.new(0,72,0,30), Size=UDim2.new(1,-220,0,14), Text="@"..LP.Name, TextColor3=PAL.dimGold, Font=Enum.Font.Gotham, TextSize=10, TextXAlignment=Enum.TextXAlignment.Left}, homeCard)
local bioPreviewLbl = mk("TextLabel", {BackgroundTransparency=1, Position=UDim2.new(0,72,0,50), Size=UDim2.new(1,-220,0,14), Text="BIO: "..getBioText(), TextColor3=PAL.accent, Font=Enum.Font.GothamBold, TextSize=10, TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd}, homeCard)
local nearLbl = mk("TextLabel", {BackgroundTransparency=1, Position=UDim2.new(0,72,0,70), Size=UDim2.new(1,-220,0,14), Text="Nearby: 0", TextColor3=PAL.textBright, Font=Enum.Font.GothamBold, TextSize=10, TextXAlignment=Enum.TextXAlignment.Left}, homeCard)
local clockLbl = mk("TextLabel", {BackgroundTransparency=1, Position=UDim2.new(0,72,0,90), Size=UDim2.new(1,-220,0,14), Text=os.date("%H:%M:%S"), TextColor3=PAL.dimGold, Font=Enum.Font.Code, TextSize=10, TextXAlignment=Enum.TextXAlignment.Left}, homeCard)

-- Radar
local radar = mk("Frame", {Size=UDim2.new(0,100,0,100), Position=UDim2.new(1,-110,0,15), BackgroundColor3=PAL.bgDark, BackgroundTransparency=0.1, ClipsDescendants=true}, homeCard)
mk("UICorner", {CornerRadius=UDim.new(1,0)}, radar)
mk("UIStroke", {Color=PAL.accent, Thickness=1.5, Transparency=0.2}, radar)
for _, f in ipairs({0.66, 0.33}) do
    local rg = mk("Frame", {Size=UDim2.new(f,0,f,0), Position=UDim2.new((1-f)/2,0,(1-f)/2,0), BackgroundTransparency=1}, radar)
    mk("UICorner", {CornerRadius=UDim.new(1,0)}, rg)
    mk("UIStroke", {Color=PAL.card, Thickness=1, Transparency=0.4}, rg)
end
local selfDot = mk("Frame", {Size=UDim2.new(0,8,0,8), Position=UDim2.new(0.5,-4,0.5,-4), BackgroundColor3=PAL.accent}, radar)
mk("UICorner", {CornerRadius=UDim.new(1,0)}, selfDot)

local radarDots = {}
for i = 1, 10 do
    local d = mk("Frame", {Size=UDim2.new(0,6,0,6), BackgroundColor3=PAL.ok, Visible=false}, radar)
    mk("UICorner", {CornerRadius=UDim.new(1,0)}, d)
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
        COMPAT.spawn(function() while antiSitActive do applyAntiSit(LP.Character); COMPAT.wait(0.5) end end)
    end
end)
makeToggle("Anti-Void", true, function(v) antiVoidActive = v end)
makeToggle("Anti-Collision", false, function(v) antiCollideActive = v; if v then notify("Anti-Collision ON", PAL.accent) end end)
makeToggle("Fast-Mover Alert", false, function(v) alertActive = v end)

-- DANGER ZONE
makeSection("🚨 DANGER ZONE")
local nukeBtn = makeButton("🚨 DANGER — NUKE SERVER", PAL.card, function()
    if not active then
        nukeBtn.Text = "⚠️ ACTIVATE PROTECTION FIRST"
        COMPAT.delay(1.5, function() if nukeBtn and nukeBtn.Parent then nukeBtn.Text = "🚨 DANGER — NUKE SERVER" end end)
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
local bioInfo = mk("TextLabel", {Size=UDim2.new(1,-8,0,36), BackgroundColor3=PAL.panel, BackgroundTransparency=0.2, Text="Auto Bio: "..getBioText(), TextColor3=PAL.accent, Font=Enum.Font.GothamBold, TextSize=11, TextXAlignment=Enum.TextXAlignment.Center}, content)
mk("UICorner", {CornerRadius=UDim.new(0,8)}, bioInfo)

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
    if hrp and lastSafePos then hrp.CFrame = lastSafePos + Vector3.new(0,3,0); notify("Returned to safe spot", PAL.accent) end
end)

-- TITLES
makeSection("👑 TITLES")
makeToggle("Show Title", true, function(v) titleVisible = v; if v then if buildTag then pcall(buildTag) end else if clearTag then pcall(clearTag) end end end)
for _, id in ipairs(TITLE_ORDER) do
    local st = TITLE_STYLES[id]
    makeButton(st.label .. " — " .. st.text, PAL.panel, function()
        titleStyle = id; titleText = st.text
        if buildTag then pcall(buildTag) end
        notify("Title: " .. st.label, st.c1)
    end)
end
local titleBox = mk("TextBox", {Size=UDim2.new(1,-8,0,34), BackgroundColor3=PAL.bgDark, BackgroundTransparency=0.25, PlaceholderText="Custom title (max 24)...", PlaceholderColor3=PAL.dimGold, Text="", TextColor3=PAL.textBright, Font=Enum.Font.GothamBold, TextSize=12, ClearTextOnFocus=false}, content)
mk("UICorner", {CornerRadius=UDim.new(0,8)}, titleBox)
mk("UIStroke", {Color=PAL.dimGold, Thickness=1, Transparency=0.6}, titleBox)
titleBox.FocusLost:Connect(function()
    local s = titleBox.Text:gsub("[^%w _%-%.%[%]]", ""):sub(1,24)
    if s ~= "" then titleText = s; if buildTag then pcall(buildTag) end; notify("Title: " .. s, PAL.accent) end
end)

-- FLING & RGB & SIZE
makeSection("🚀 FLING")
makeToggle("Fling All Players", false, function(v) flingActive = v; if v then startFlingLoop() end end)

makeSection("🎨 RGB SKIN")
makeToggle("Rainbow Skin", false, function(v)
    rgbActive = v
    if v then startRGBLoop() else pcall(function() if Net then Net.send("skin_tone", 0.8, 0.6, 0.5) end end) end
end)

makeSection("📏 SIZE")
local sizeRow = mk("Frame", {Size=UDim2.new(1,-8,0,38), BackgroundTransparency=1}, content)
mk("UIGridLayout", {CellSize=UDim2.new(0.48,-2,1,0), CellPadding=UDim.new(0,4,0,0)}, sizeRow)
local function makeSizeBtn(txt, color, cb)
    local b = mk("TextButton", {BackgroundColor3=color, Text=txt, TextColor3=PAL.textBright, Font=Enum.Font.GothamBold, TextSize=11, AutoButtonColor=false}, sizeRow)
    mk("UICorner", {CornerRadius=UDim.new(0,8)}, b)
    b.MouseButton1Click:Connect(cb)
    return b
end
makeSizeBtn("🌊 Water", PAL.panel, function() applySize(0.01, 50000, 50000) end)
makeSizeBtn("🏔️ Sky", PAL.card, function() applySize(50000, 0.01, 0.01) end)
makeSizeBtn("🧊 Cube", PAL.panel, function() applySize(10000, 10000, 10000) end)
makeSizeBtn("↺ Reset", PAL.card, function() applySize(1, 1, 1) end)

-- WEATHER
makeSection("🌦️ WEATHER")
local weatherRow = mk("Frame", {Size=UDim2.new(1,-8,0,34), BackgroundTransparency=1}, content)
mk("UIGridLayout", {CellSize=UDim2.new(0.24,-2,1,0), CellPadding=UDim.new(0,3,0,0)}, weatherRow)
local function makeWeatherBtn(txt, w)
    local b = mk("TextButton", {BackgroundColor3=PAL.panel, Text=txt, TextColor3=PAL.textBright, Font=Enum.Font.GothamBold, TextSize=10, AutoButtonColor=false}, weatherRow)
    mk("UICorner", {CornerRadius=UDim.new(0,6)}, b)
    b.MouseButton1Click:Connect(function()
        pcall(function() if Net then Net.send("change_weather", w) end end)
        pcall(function() if Net then Net.send("change_weather", {Weather = w}) end end)
    end)
end
makeWeatherBtn("Clear","Clear"); makeWeatherBtn("Rain","Rain"); makeWeatherBtn("Thunder","Thunder"); makeWeatherBtn("Snow","Snow")

-- TIME
makeSection("🕐 TIME")
local timeRow = mk("Frame", {Size=UDim2.new(1,-8,0,34), BackgroundTransparency=1}, content)
mk("UIGridLayout", {CellSize=UDim2.new(0.24,-2,1,0), CellPadding=UDim.new(0,3,0,0)}, timeRow)
local function makeTimeBtn(txt, hour)
    local b = mk("TextButton", {BackgroundColor3=PAL.panel, Text=txt, TextColor3=PAL.textBright, Font=Enum.Font.GothamBold, TextSize=10, AutoButtonColor=false}, timeRow)
    mk("UICorner", {CornerRadius=UDim.new(0,6)}, b)
    b.MouseButton1Click:Connect(function() pcall(function() if Net then Net.send("change_time", hour) end end) end)
end
makeTimeBtn("Dawn",6); makeTimeBtn("Noon",12); makeTimeBtn("Dusk",18); makeTimeBtn("Night",0)

-- FIT COPIER
makeSection("🎭 FIT COPIER")
local fitInput = mk("TextBox", {Size=UDim2.new(1,-8,0,34), BackgroundColor3=PAL.bgDark, BackgroundTransparency=0.25, PlaceholderText="Player name...", PlaceholderColor3=PAL.dimGold, Text="", TextColor3=PAL.textBright, Font=Enum.Font.Gotham, TextSize=12}, content)
mk("UICorner", {CornerRadius=UDim.new(0,8)}, fitInput)
mk("UIStroke", {Color=PAL.dimGold, Thickness=1, Transparency=0.6}, fitInput)

local fitBtn = makeButton("🎭 Copy Fit + Skin", PAL.card, function()
    if not Net then notify("Net missing", PAL.bad) return end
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
        COMPAT.delay(1.5, function() if fitBtn and fitBtn.Parent then fitBtn.Text = "🎭 Copy Fit + Skin" end end)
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
            local key = tostring(a.AssetId).."|"..tn
            if not seen[key] then
                seen[key] = true
                table.insert(accs, {AssetId=a.AssetId, AccessoryType=tn, IsLayered=a.IsLayered})
            end
        end
    end)
    local props = {
        HeightScale=desc.HeightScale or 1, WidthScale=desc.WidthScale or 1, DepthScale=desc.DepthScale or 1, HeadScale=desc.HeadScale or 1,
        ProportionScale=desc.ProportionScale or 0, BodyTypeScale=desc.BodyTypeScale or 0,
        Shirt=desc.Shirt or "", Pants=desc.Pants or "", GraphicTShirt=desc.GraphicTShirt or "",
        Face=desc.Face or 0, Head=desc.Head or 0, Torso=desc.Torso or 0,
        LeftArm=desc.LeftArm or 0, RightArm=desc.RightArm or 0, LeftLeg=desc.LeftLeg or 0, RightLeg=desc.RightLeg or 0,
        WalkAnimation=desc.WalkAnimation or 0, RunAnimation=desc.RunAnimation or 0, JumpAnimation=desc.JumpAnimation or 0,
        FallAnimation=desc.FallAnimation or 0, ClimbAnimation=desc.ClimbAnimation or 0, IdleAnimation=desc.IdleAnimation or 0, SwimAnimation=desc.SwimAnimation or 0,
    }
    pcall(function() Net.send("wear_outfit_from_desc", {accessories=accs, properties=props}) end)
    local targetBC = target.Character:FindFirstChildOfClass("BodyColors")
    if targetBC then
        local s = targetBC.TorsoColor3
        pcall(function() Net.send("skin_tone", s.R, s.G, s.B) end)
    end
    fitBtn.Text = "✅ Copied " .. (target.DisplayName or target.Name)
    COMPAT.delay(1.5, function() if fitBtn and fitBtn.Parent then fitBtn.Text = "🎭 Copy Fit + Skin" end end)
end)

makeSection("🧹 CLEANUP")
makeButton("🧹 Clean All Items", PAL.panel, function() cleanupItems() end)

-- STATS UPDATE
COMPAT.spawn(function()
    while sg.Parent do
        COMPAT.wait(0.5)
        pcall(function()
            local trackedCount = 0
            for _ in pairs(trackedAttackers) do trackedCount = trackedCount + 1 end
            statsLbl.Text = string.format(
                "⚡ Traps: %d | 🚨 Nuke: %s | 🔥 CF: %d\n🌈 RGB: %s | 🚀 Fling: %s | 👤 Tracked: %d",
                counterCount, nukeActive and "ON" or "OFF", #campfires,
                rgbActive and "ON" or "OFF", flingActive and "ON" or "OFF", trackedCount
            )
            clockLbl.Text = os.date("%H:%M:%S") .. "  v9.1"
        end)
    end
end)

-- CLOSE + DRAG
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
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; startMouse = input.Position; startPos = panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and startMouse and startPos then
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - startMouse
            panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end
end)

sg.AncestryChanged:Connect(function()
    if not sg.Parent then fullCleanup() end
end)

COMPAT.wait(0.5)
if buildTag then pcall(buildTag) end
print("[MONKz] ✅ v9.1 GUI FIXED loaded on " .. COMPAT.executor)