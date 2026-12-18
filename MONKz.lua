-- ═══════════════════════════════════════════════════════════════════════════
--   💀 MONKz ANTI-BANG [EXECUTOR-PROOF v2.0] 💀
--   ─────────────────────────────────────────────────────────────────────────
--   🤡 NOT MADE BY AI
--   ✍️  FULLY MADE BY MoNkz
--   ─────────────────────────────────────────────────────────────────────────
--   ✅ pcalls everywhere — no crash on missing functions
--   ✅ Fallback for task.spawn (if executor lacks it)
--   ✅ Net module check before use
--   ✅ Void Safe + Campfire Trap (FE)
--   ✅ Chat Announcement + Player List (DisplayName)
-- ═══════════════════════════════════════════════════════════════════════════

-- Global pcall to catch ANY error
local ok, err = pcall(function()
    if _G.MonkzAntiBangFinalLoaded then return end
    _G.MonkzAntiBangFinalLoaded = true

    -- Fallback for task.spawn if missing
    local spawnFunc = (task and task.spawn) or spawn or function(f) coroutine.wrap(f)() end

    local Players           = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local UserInputService  = game:GetService("UserInputService")
    local RunService        = game:GetService("RunService")
    local TweenService      = game:GetService("TweenService")
    local LP = Players.LocalPlayer

    -- Wait for character
    if not LP.Character then
        LP.CharacterAdded:Wait()
    end

    -- Load Net module safely
    local Net
    pcall(function()
        Net = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Core"):WaitForChild("Net"))
    end)
    if not Net then
        warn("[MONKz] ❌ Net module not found — script cannot run")
        return
    end

    -- Chat announce
    local function sendChat(msg)
        pcall(function()
            local tcs = game:GetService("TextChatService")
            if tcs and tcs.ChatVersion == Enum.ChatVersion.TextChatService then
                local ch = tcs.TextChannels:FindFirstChild("RBXGeneral")
                if ch then ch:SendAsync(msg) return end
            end
        end)
        pcall(function()
            local ev = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
            local req = ev and ev:FindFirstChild("SayMessageRequest")
            if req and req:IsA("RemoteEvent") then
                req:FireServer(msg, "All")
            end
        end)
    end

    spawnFunc(function()
        task.wait(0.5)
        local dn = LP.DisplayName or LP.Name
        sendChat("▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬")
        task.wait(0.3)
        sendChat("🔥💀 MONKz ANTI-BANG LOADED 💀🔥")
        task.wait(0.3)
        sendChat("👑 BY: " .. dn .. " 👑")
        task.wait(0.3)
        sendChat("🛡️ Campfire Trap + Void Safe ACTIVE 🛡️")
        task.wait(0.3)
        sendChat("▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬")
    end)

    print("╔══════════════════════════════════════════╗")
    print("║  💀 MONKz ANTI-BANG [EXECUTOR-PROOF] 💀  ║")
    print("║  🤡 NOT MADE BY AI — MADE BY MoNkz        ║")
    print("╚══════════════════════════════════════════╝")

    -- Load placeables
    local allPlaceables = {}
    local campfireItems = {}
    pcall(function()
        local f = ReplicatedStorage:FindFirstChild("LargePlaceables")
        if f then
            for _, item in pairs(f:GetChildren()) do
                table.insert(allPlaceables, item)
                local n = item.Name:lower()
                if n:find("campfire") or n:find("fire") or n:find("bonfire") or n:find("firepit") then
                    table.insert(campfireItems, item)
                end
            end
        end
    end)

    local trapItems = campfireItems
    if #trapItems == 0 then
        trapItems = allPlaceables
        print("[MONKz] ⚠️ No campfire found, using any item")
    end
    print("[MONKz] Campfires: " .. #campfireItems .. " | Total: " .. #allPlaceables)

    -- FPDH
    local FPDH = workspace.FallenPartsDestroyHeight
    if not FPDH or FPDH >= 0 then FPDH = -500 end
    local SAFE_Y = FPDH + 50

    -- State
    local active = false
    local threads = {}
    local savedCFrame = nil
    local SAFE_CFRAME = nil
    local originalHealth = 100
    local originalMaxHealth = 100
    local counterCount = 0
    local trackedAttackers = {}

    pcall(function()
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then savedCFrame = hrp.CFrame end
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            originalHealth = hum.Health
            originalMaxHealth = hum.MaxHealth
        end
    end)

    -- Anti-sit
    local function applyAntiSit(char)
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
                hum.Sit = false
            end)
        end
    end
    LP.CharacterAdded:Connect(function(c)
        task.wait(0.5)
        applyAntiSit(c)
    end)
    if LP.Character then applyAntiSit(LP.Character) end

    -- Campfire circle
    local CIRCLE_COUNT = 8
    local CIRCLE_RADIUS = 7
    local BELOW_OFFSET = -3
    local ABOVE_OFFSET = 8

    local function spawnCampfireCircle(centerPos, radius, count, yOffset)
        if not Net or #trapItems == 0 then return end
        for i = 1, count do
            local angle = (i / count) * math.pi * 2
            local offset = Vector3.new(
                math.cos(angle) * radius,
                yOffset,
                math.sin(angle) * radius
            )
            local pos = centerPos + offset
            local item = trapItems[math.random(1, #trapItems)]
            spawnFunc(function()
                pcall(function()
                    Net.get("large_place", item, CFrame.new(pos))
                end)
            end)
        end
    end

    local function spawnDualCircles(centerPos)
        spawnCampfireCircle(centerPos, CIRCLE_RADIUS, CIRCLE_COUNT, BELOW_OFFSET)
        spawnCampfireCircle(centerPos, CIRCLE_RADIUS, CIRCLE_COUNT, ABOVE_OFFSET)
    end

    local function triggerCampfireTrap(attacker)
        if attacker == LP then return end
        counterCount = counterCount + 1
        trackedAttackers[attacker] = {
            until = tick() + 8,
            lastFollowed = 0,
        }
        spawnFunc(function()
            for i = 1, 3 do
                local char = attacker.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    spawnDualCircles(hrp.Position)
                end
                task.wait(0.15)
            end
        end)
        print("[MONKz] 🔥 Trap: " .. (attacker.DisplayName or attacker.Name))
    end

    -- Follower loop
    local function startFollowerLoop()
        threads[#threads+1] = spawnFunc(function()
            while active do
                local now = tick()
                for attacker, state in pairs(trackedAttackers) do
                    if now > state.until then
                        trackedAttackers[attacker] = nil
                    elseif now - state.lastFollowed > 0.4 then
                        local char = attacker.Character
                        local hrp = char and char:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            spawnDualCircles(hrp.Position)
                        end
                        state.lastFollowed = now
                    end
                end
                task.wait(0.1)
            end
        end)
    end

    -- Detection
    local lastCF = nil
    local function startDetection()
        threads[#threads+1] = spawnFunc(function()
            while active do
                local char = LP.Character
                if char then
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local curVel = hrp.AssemblyLinearVelocity
                        local curPos = hrp.Position

                        if curVel.Magnitude > 500 then
                            local detected = nil
                            local nearest = math.huge
                            for _, p in ipairs(Players:GetPlayers()) do
                                if p ~= LP and p.Character then
                                    local pHrp = p.Character:FindFirstChild("HumanoidRootPart")
                                    if pHrp then
                                        local d = (pHrp.Position - curPos).Magnitude
                                        if d < nearest then
                                            nearest = d
                                            detected = p
                                        end
                                    end
                                end
                            end
                            if detected then
                                triggerCampfireTrap(detected)
                            end
                        end

                        if lastCF and (curPos - lastCF).Magnitude > 50 then
                            pcall(function() hrp.CFrame = SAFE_CFRAME end)
                            for _, p in ipairs(Players:GetPlayers()) do
                                if p ~= LP and p.Character then
                                    local pHrp = p.Character:FindFirstChild("HumanoidRootPart")
                                    if pHrp and (pHrp.Position - lastCF).Magnitude < 100 then
                                        triggerCampfireTrap(p)
                                    end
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
                task.wait(0.02)
            end
        end)
    end

    -- Cleanup
    local function cleanupItems()
        local folder = workspace:FindFirstChild("PlacedModels")
        if not folder then return end
        local items = {}
        for _, o in ipairs(folder:GetDescendants()) do
            if o:IsA("Model") or o:IsA("Part") then table.insert(items, o) end
        end
        if #items > 120 then
            for i = 1, (#items - 120) do
                local cd = items[i]:FindFirstChildWhichIsA("ClickDetector", true)
                if cd then pcall(function() Net.send("cd", cd:GetFullName()) end) end
                pcall(function() Net.send("remove_placeable", items[i]) end)
            end
        end
    end

    local function startCleanup()
        threads[#threads+1] = spawnFunc(function()
            while active do
                cleanupItems()
                task.wait(0.2)
            end
        end)
    end

    -- Position lock
    local function applyPositionLock(char)
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        for _, c in ipairs(hrp:GetChildren()) do
            if c.Name:find("MonkzLock_") then
                pcall(function() c:Destroy() end)
            end
        end

        local bv = Instance.new("BodyVelocity")
        bv.Name = "MonkzLock_BV"
        bv.Velocity = Vector3.new(0, 0, 0)
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.P = 1250
        bv.Parent = hrp

        local bg = Instance.new("BodyGyro")
        bg.Name = "MonkzLock_BG"
        bg.CFrame = SAFE_CFRAME
        bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        bg.P = 30000
        bg.D = 500
        bg.Parent = hrp

        local bav = Instance.new("BodyAngularVelocity")
        bav.Name = "MonkzLock_BAV"
        bav.AngularVelocity = Vector3.new(0, 0, 0)
        bav.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        bav.Parent = hrp

        pcall(function() hrp.Anchored = true end)

        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                hum:ChangeState(Enum.HumanoidStateType.Physics)
            end)
        end
    end

    local function removePositionLock(char)
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        for _, c in ipairs(hrp:GetChildren()) do
            if c.Name:find("MonkzLock_") then
                pcall(function() c:Destroy() end)
            end
        end
        pcall(function() hrp.Anchored = false end)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
        end
    end

    local function applyHealthLock(char)
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                hum.MaxHealth = math.huge
                hum.Health = math.huge
            end)
        end
    end

    local function restoreHealth(char)
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                hum.MaxHealth = originalMaxHealth
                hum.Health = originalHealth
            end)
        end
    end

    -- Start / Stop
    local function startAntiBang()
        if active then return end
        active = true
        counterCount = 0
        trackedAttackers = {}

        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then active = false return end

        savedCFrame = hrp.CFrame
        SAFE_CFRAME = CFrame.new(savedCFrame.Position.X, SAFE_Y, savedCFrame.Position.Z)

        pcall(function() hrp.CFrame = SAFE_CFRAME end)
        task.wait(0.1)

        applyPositionLock(char)
        applyHealthLock(char)

        startDetection()
        startFollowerLoop()
        startCleanup()

        print("[MONKz] 🛡️ Active at Y = " .. SAFE_Y)
    end

    local function stopAntiBang()
        active = false
        for _, t in ipairs(threads) do pcall(function() task.cancel(t) end) end
        threads = {}
        trackedAttackers = {}

        local char = LP.Character
        if char then
            removePositionLock(char)
            restoreHealth(char)
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp and savedCFrame then
                pcall(function() hrp.CFrame = savedCFrame end)
            end
        end
    end

    LP.CharacterAdded:Connect(function(newChar)
        task.wait(0.5)
        applyAntiSit(newChar)
        if active then
            task.wait(0.5)
            if active then
                applyPositionLock(newChar)
                applyHealthLock(newChar)
            end
        end
    end)

    -- GUI (same as before, but we need to ensure all UI functions exist)
    local function createUI()
        local sg = Instance.new("ScreenGui")
        sg.Name = "MonkzAntiBangExecutorProof"
        sg.ResetOnSpawn = false
        sg.IgnoreGuiInset = true
        sg.DisplayOrder = 999
        sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        sg.Parent = LP:WaitForChild("PlayerGui")

        local panel = Instance.new("Frame")
        panel.Size = UDim2.new(0, 310, 0, 480)
        panel.Position = UDim2.new(0.5, -155, 0.5, -240)
        panel.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
        panel.BackgroundTransparency = 0.35
        panel.BorderSizePixel = 0
        panel.Active = true
        panel.ClipsDescendants = true
        panel.Parent = sg
        Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 18)

        local grad = Instance.new("UIGradient")
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 45, 25)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(35, 25, 30)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 10, 10)),
        })
        grad.Rotation = 135
        grad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.4),
            NumberSequenceKeypoint.new(0.5, 0.7),
            NumberSequenceKeypoint.new(1, 0.85),
        })
        grad.Parent = panel

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(255, 180, 80)
        stroke.Thickness = 1.5
        stroke.Transparency = 0.4
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Parent = panel

        local highlight = Instance.new("Frame")
        highlight.Size = UDim2.new(1, -20, 0, 1)
        highlight.Position = UDim2.new(0, 10, 0, 2)
        highlight.BackgroundColor3 = Color3.fromRGB(255, 220, 150)
        highlight.BackgroundTransparency = 0.7
        highlight.BorderSizePixel = 0
        highlight.Parent = panel

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -30, 0, 24)
        title.Position = UDim2.new(0, 14, 0, 10)
        title.BackgroundTransparency = 1
        title.Text = "🔥 ANTI-BANG ULTIMATE"
        title.TextColor3 = Color3.fromRGB(255, 220, 150)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 15
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Parent = panel

        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0, 9, 0, 9)
        dot.Position = UDim2.new(1, -22, 0, 17)
        dot.BackgroundColor3 = Color3.fromRGB(160, 160, 170)
        dot.BorderSizePixel = 0
        dot.Parent = panel
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

        local sub = Instance.new("TextLabel")
        sub.Size = UDim2.new(1, -30, 0, 14)
        sub.Position = UDim2.new(0, 14, 0, 30)
        sub.BackgroundTransparency = 1
        sub.Text = "🤡 Made by MoNkz • Void + Campfire"
        sub.TextColor3 = Color3.fromRGB(180, 150, 130)
        sub.Font = Enum.Font.Gotham
        sub.TextSize = 9
        sub.TextXAlignment = Enum.TextXAlignment.Left
        sub.Parent = panel

        local infoBox = Instance.new("Frame")
        infoBox.Size = UDim2.new(1, -28, 0, 65)
        infoBox.Position = UDim2.new(0, 14, 0, 50)
        infoBox.BackgroundColor3 = Color3.fromRGB(15, 10, 10)
        infoBox.BackgroundTransparency = 0.5
        infoBox.Parent = panel
        Instance.new("UICorner", infoBox).CornerRadius = UDim.new(0, 8)

        local infoLabel = Instance.new("TextLabel")
        infoLabel.Size = UDim2.new(1, -20, 1, 0)
        infoLabel.Position = UDim2.new(0, 10, 0, 0)
        infoLabel.BackgroundTransparency = 1
        infoLabel.Text = string.format(
            "🔥 Campfires: %d | 🕳️ Safe Y: %d\n⚡ Traps: 0 | 👤 Tracked: 0",
            #campfireItems, SAFE_Y
        )
        infoLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
        infoLabel.Font = Enum.Font.Code
        infoLabel.TextSize = 10
        infoLabel.TextXAlignment = Enum.TextXAlignment.Left
        infoLabel.TextYAlignment = Enum.TextYAlignment.Center
        infoLabel.Parent = infoBox

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -28, 0, 50)
        btn.Position = UDim2.new(0, 14, 0, 122)
        btn.BackgroundColor3 = Color3.fromRGB(60, 40, 25)
        btn.BackgroundTransparency = 0.2
        btn.Text = "🔥  ACTIVATE ANTI-BANG"
        btn.TextColor3 = Color3.fromRGB(255, 230, 180)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 14
        btn.AutoButtonColor = false
        btn.Parent = panel
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)

        local btnStroke = Instance.new("UIStroke")
        btnStroke.Color = Color3.fromRGB(255, 180, 80)
        btnStroke.Thickness = 1
        btnStroke.Transparency = 0.5
        btnStroke.Parent = btn

        local listHeader = Instance.new("TextLabel")
        listHeader.Size = UDim2.new(1, -28, 0, 18)
        listHeader.Position = UDim2.new(0, 14, 0, 180)
        listHeader.BackgroundTransparency = 1
        listHeader.Text = "👥 MANUAL TRAP (Tap to attack)"
        listHeader.TextColor3 = Color3.fromRGB(255, 200, 100)
        listHeader.Font = Enum.Font.GothamBold
        listHeader.TextSize = 11
        listHeader.TextXAlignment = Enum.TextXAlignment.Left
        listHeader.Parent = panel

        local refreshBtn = Instance.new("TextButton")
        refreshBtn.Size = UDim2.new(0, 65, 0, 18)
        refreshBtn.Position = UDim2.new(1, -79, 0, 180)
        refreshBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
        refreshBtn.BackgroundTransparency = 0.3
        refreshBtn.Text = "🔄 Refresh"
        refreshBtn.TextColor3 = Color3.fromRGB(220, 220, 235)
        refreshBtn.Font = Enum.Font.Gotham
        refreshBtn.TextSize = 9
        refreshBtn.AutoButtonColor = false
        refreshBtn.Parent = panel
        Instance.new("UICorner", refreshBtn).CornerRadius = UDim.new(0, 6)

        local scroll = Instance.new("ScrollingFrame")
        scroll.Size = UDim2.new(1, -28, 1, -230)
        scroll.Position = UDim2.new(0, 14, 0, 205)
        scroll.BackgroundColor3 = Color3.fromRGB(15, 10, 10)
        scroll.BackgroundTransparency = 0.5
        scroll.BorderSizePixel = 0
        scroll.ScrollBarThickness = 3
        scroll.ScrollBarImageColor3 = Color3.fromRGB(255, 180, 80)
        scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroll.Parent = panel
        Instance.new("UICorner", scroll).CornerRadius = UDim.new(0, 10)

        local listLayout = Instance.new("UIListLayout")
        listLayout.Padding = UDim.new(0, 5)
        listLayout.SortOrder = Enum.SortOrder.Name
        listLayout.Parent = scroll

        local listPad = Instance.new("UIPadding")
        listPad.PaddingTop = UDim.new(0, 6)
        listPad.PaddingBottom = UDim.new(0, 6)
        listPad.PaddingLeft = UDim.new(0, 6)
        listPad.PaddingRight = UDim.new(0, 6)
        listPad.Parent = scroll

        local status = Instance.new("TextLabel")
        status.Size = UDim2.new(1, -28, 0, 14)
        status.Position = UDim2.new(0, 14, 1, -20)
        status.BackgroundTransparency = 1
        status.Text = "Ready"
        status.TextColor3 = Color3.fromRGB(180, 150, 130)
        status.Font = Enum.Font.Gotham
        status.TextSize = 9
        status.TextXAlignment = Enum.TextXAlignment.Center
        status.Parent = panel

        local function refreshList()
            for _, child in ipairs(scroll:GetChildren()) do
                if child:IsA("Frame") then child:Destroy() end
            end

            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP then
                    local row = Instance.new("Frame")
                    row.Size = UDim2.new(1, 0, 0, 40)
                    row.BackgroundColor3 = Color3.fromRGB(35, 25, 20)
                    row.BackgroundTransparency = 0.3
                    row.BorderSizePixel = 0
                    row.Parent = scroll
                    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

                    local nameLbl = Instance.new("TextLabel")
                    nameLbl.Size = UDim2.new(1, -80, 1, 0)
                    nameLbl.Position = UDim2.new(0, 10, 0, 0)
                    nameLbl.BackgroundTransparency = 1
                    nameLbl.Text = "👤 " .. (p.DisplayName or p.Name)
                    nameLbl.TextColor3 = Color3.fromRGB(255, 220, 150)
                    nameLbl.Font = Enum.Font.GothamMedium
                    nameLbl.TextSize = 12
                    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
                    nameLbl.Parent = row

                    local trapBtn = Instance.new("TextButton")
                    trapBtn.Size = UDim2.new(0, 65, 0, 26)
                    trapBtn.Position = UDim2.new(1, -72, 0.5, -13)
                    trapBtn.BackgroundColor3 = Color3.fromRGB(140, 40, 20)
                    trapBtn.Text = "🔥 TRAP"
                    trapBtn.TextColor3 = Color3.fromRGB(255, 220, 150)
                    trapBtn.Font = Enum.Font.GothamBold
                    trapBtn.TextSize = 10
                    trapBtn.AutoButtonColor = false
                    trapBtn.Parent = row
                    Instance.new("UICorner", trapBtn).CornerRadius = UDim.new(0, 6)

                    trapBtn.MouseButton1Click:Connect(function()
                        if not active then
                            status.Text = "⚠️ Activate Anti-Bang first!"
                            status.TextColor3 = Color3.fromRGB(255, 120, 120)
                            return
                        end
                        status.Text = "🔥 Trapping " .. (p.DisplayName or p.Name) .. "..."
                        status.TextColor3 = Color3.fromRGB(255, 200, 100)
                        triggerCampfireTrap(p)
                        trapBtn.Text = "DONE ✓"
                        trapBtn.BackgroundColor3 = Color3.fromRGB(80, 200, 100)
                        task.wait(1)
                        trapBtn.Text = "🔥 TRAP"
                        trapBtn.BackgroundColor3 = Color3.fromRGB(140, 40, 20)
                    end)
                end
            end
        end

        refreshBtn.MouseButton1Click:Connect(function()
            refreshList()
            status.Text = "🔄 List refreshed"
            status.TextColor3 = Color3.fromRGB(180, 150, 130)
        end)

        Players.PlayerAdded:Connect(function()
            task.wait(1)
            refreshList()
        end)
        Players.PlayerRemoving:Connect(function()
            task.wait(0.5)
            refreshList()
        end)

        local statsConn
        local function startStatsDisplay()
            if statsConn then statsConn:Disconnect() end
            statsConn = RunService.Heartbeat:Connect(function()
                if active then
                    local trackedCount = 0
                    for _ in pairs(trackedAttackers) do trackedCount = trackedCount + 1 end
                    infoLabel.Text = string.format(
                        "🔥 Campfires: %d | 🕳️ Safe Y: %d\n⚡ Traps: %d | 👤 Tracked: %d",
                        #campfireItems, SAFE_Y, counterCount, trackedCount
                    )
                end
            end)
        end

        btn.MouseButton1Click:Connect(function()
            if not active then
                startAntiBang()
                startStatsDisplay()
                btn.Text = "🛑  STOP ANTI-BANG"
                btn.BackgroundColor3 = Color3.fromRGB(140, 30, 30)
                btn.TextColor3 = Color3.fromRGB(255, 230, 230)
                btnStroke.Color = Color3.fromRGB(255, 90, 90)
                btnStroke.Transparency = 0.3
                dot.BackgroundColor3 = Color3.fromRGB(255, 180, 80)
                status.Text = "🛡️ Anti-Bang active"
                status.TextColor3 = Color3.fromRGB(255, 200, 100)
            else
                stopAntiBang()
                if statsConn then statsConn:Disconnect() statsConn = nil end
                btn.Text = "🔥  ACTIVATE ANTI-BANG"
                btn.BackgroundColor3 = Color3.fromRGB(60, 40, 25)
                btn.TextColor3 = Color3.fromRGB(255, 230, 180)
                btnStroke.Color = Color3.fromRGB(255, 180, 80)
                btnStroke.Transparency = 0.5
                dot.BackgroundColor3 = Color3.fromRGB(160, 160, 170)
                status.Text = "Stopped"
                status.TextColor3 = Color3.fromRGB(180, 150, 130)
            end
        end)

        -- Draggable
        local dragging, startPos, startMouse = false, nil, nil
        panel.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                startMouse = input.Position
                startPos = panel.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then dragging = false end
                end)
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - startMouse
                panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)

        sg.AncestryChanged:Connect(function()
            if not sg.Parent then stopAntiBang() end
        end)

        task.wait(0.5)
        refreshList()
    end

    -- Run UI creation in a separate thread
    spawnFunc(createUI)

    print("[MONKz] ✅ Script loaded successfully (executor-proof)")
end)

if not ok then
    warn("[MONKz] ❌ Script failed to load: " .. tostring(err))
end