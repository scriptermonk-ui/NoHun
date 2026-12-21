-- ═══════════════════════════════════════════════════════════════════════════
--   🩸 MONKz HUB v11.0 [VANADORA ADAPTER + FALLBACK] 🩸
--   ─────────────────────────────────────────────────────────────────────────
--   🤡 NOT MADE BY AI — FULLY MADE BY MoNkz
--   ✅ Pehle VanadoraHub Bundle load karta hai (auto API detect)
--   ✅ API fail/mismatch ho to Crimson Noir custom GUI fallback
--   ✅ Saare features: Anti-Bang, Nuke, Bio, Shelter, Title, Radar, Fit, RGB, Size
-- ═══════════════════════════════════════════════════════════════════════════

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local LP = Players.LocalPlayer
local ENV = (getgenv and getgenv()) or _G

if ENV.MonkzHubV11_Unload then pcall(ENV.MonkzHubV11_Unload) end
ENV.MonkzHubV11 = true

local spawn, waitT = task.spawn, task.wait

-- ═══════════════════════════════════════════════════════════
-- 1. VANADORA BUNDLE LOAD + API AUTO-DETECT
-- ═══════════════════════════════════════════════════════════
local BUNDLE_URL = "https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/src/Bundle.lua"
local Vanadora, Window, Pages = nil, nil, {}

pcall(function()
    Vanadora = loadstring(game:HttpGet(BUNDLE_URL, true))()
end)

local USE_VANADORA = false
if type(Vanadora) == "table" then
    -- Probe possible window creators
    local creators = {"CreateWindow", "new", "Window", "Create"}
    for _, k in ipairs(creators) do
        if type(Vanadora[k]) == "function" then
            local ok, w = pcall(Vanadora[k], Vanadora, {
                Title = "MONKz HUB v11.0",
                Author = "MoNkz",
                Size = UDim2.fromOffset(380, 520),
                ToggleKey = Enum.KeyCode.RightShift,
            })
            if ok and w then Window = w; USE_VANADORA = true; break end
        end
    end
end
print("[MONKz] Vanadora API detected: " .. tostring(USE_VANADORA))

-- ═══════════════════════════════════════════════════════════
-- 2. UI ADAPTER (Vanadora ya Fallback)
-- ═══════════════════════════════════════════════════════════
local PAL = {
    shellTop=Color3.fromRGB(26,10,13), shellMid=Color3.fromRGB(19,7,9),
    shellBot=Color3.fromRGB(13,4,6), stroke=Color3.fromRGB(94,27,36),
    cardTop=Color3.fromRGB(23,8,11), cardBot=Color3.fromRGB(15,5,7),
    accent=Color3.fromRGB(225,29,72), accentMid=Color3.fromRGB(190,18,60),
    accentDeep=Color3.fromRGB(136,19,55), coral=Color3.fromRGB(244,63,94),
    cream=Color3.fromRGB(253,230,138), violet=Color3.fromRGB(192,132,252),
    textBright=Color3.fromRGB(253,242,244), textDim=Color3.fromRGB(180,150,160),
    ok=Color3.fromRGB(74,222,128), bad=Color3.fromRGB(248,113,113),
}

local function mk(cls, props, parent)
    local o = Instance.new(cls)
    if props then for k,v in pairs(props) do pcall(function() o[k]=v end) end end
    if parent then o.Parent = parent end
    return o
end

-- Generic page/element builders
local function AddPage(name)
    if USE_VANADORA and Window then
        for _, fn in ipairs({"CreateTab","AddTab","Tab","CreatePage"}) do
            if type(Window[fn]) == "function" then
                local ok, p = pcall(Window[fn], Window, name)
                if ok and p then Pages[name] = p; return p end
            end
        end
    end
    -- fallback: return dummy marker
    Pages[name] = {__fallback = true}
    return Pages[name]
end

local function AddToggle(page, text, default, cb)
    if USE_VANADORA and page and not page.__fallback then
        for _, fn in ipairs({"CreateToggle","AddToggle","Toggle"}) do
            if type(page[fn]) == "function" then
                local ok = pcall(page[fn], page, {
                    Name = text, Default = default, Flag = text,
                    Callback = function(v) pcall(cb, v) end,
                })
                if ok then return true end
            end
        end
    end
    return false
end

local function AddButton(page, text, cb)
    if USE_VANADORA and page and not page.__fallback then
        for _, fn in ipairs({"CreateButton","AddButton","Button"}) do
            if type(page[fn]) == "function" then
                local ok = pcall(page[fn], page, {Name = text, Callback = function() pcall(cb) end})
                if ok then return true end
            end
        end
    end
    return false
end

local function AddSlider(page, text, min, max, default, cb)
    if USE_VANADORA and page and not page.__fallback then
        for _, fn in ipairs({"CreateSlider","AddSlider","Slider"}) do
            if type(page[fn]) == "function" then
                local ok = pcall(page[fn], page, {
                    Name = text, Min = min, Max = max, Default = default,
                    Callback = function(v) pcall(cb, v) end,
                })
                if ok then return true end
            end
        end
    end
    return false
end

-- ═══════════════════════════════════════════════════════════
-- 3. FALLBACK CRIMSON NOIR GUI (agar Vanadora API fail ho)
-- ═══════════════════════════════════════════════════════════
local FALLBACK = not USE_VANADORA
local notify = function(msg, col) print("[MONKz] " .. tostring(msg)) end
local content, addSection, addButton, addToggle, addSlider

if FALLBACK then
    local playerGui = LP:WaitForChild("PlayerGui", 10)
    local old = playerGui:FindFirstChild("MonkzHubV11")
    if old then pcall(function() old:Destroy() end) end

    local sg = mk("ScreenGui", {Name="MonkzHubV11", ResetOnSpawn=false, IgnoreGuiInset=true, DisplayOrder=999}, playerGui)
    local panel = mk("Frame", {Size=UDim2.new(0,380,0,520), Position=UDim2.new(0.5,-190,0.5,-260), BackgroundColor3=PAL.shellTop, BackgroundTransparency=0.05, Active=true}, sg)
    mk("UICorner", {CornerRadius=UDim.new(0,18)}, panel)
    mk("UIGradient", {Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,PAL.shellTop), ColorSequenceKeypoint.new(0.5,PAL.shellMid), ColorSequenceKeypoint.new(1,PAL.shellBot),
    }), Rotation=135}, panel)

    local uiScale = mk("UIScale", {Scale=1}, panel)
    local function fit()
        local cam = workspace.CurrentCamera
        if cam then
            local vp = cam.ViewportSize
            uiScale.Scale = math.clamp(math.min((vp.X-20)/380,(vp.Y-20)/520),0.5,1)
        end
    end
    fit()
    pcall(function() workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit) end)

    mk("UIStroke", {Color=PAL.stroke, Thickness=2, Transparency=0.2}, panel)

    local header = mk("Frame", {Size=UDim2.new(1,0,0,46), BackgroundColor3=PAL.shellMid, BackgroundTransparency=0.1, Active=true}, panel)
    mk("UICorner", {CornerRadius=UDim.new(0,18)}, header)
    mk("TextLabel", {Size=UDim2.new(1,-100,1,0), Position=UDim2.new(0,16,0,0), BackgroundTransparency=1,
        Text="🩸 MONKz HUB v11.0", TextColor3=PAL.textBright, Font=Enum.Font.GothamBlack, TextSize=15, TextXAlignment=Enum.TextXAlignment.Left}, header)
    local closeBtn = mk("TextButton", {Size=UDim2.new(0,28,0,28), Position=UDim2.new(1,-34,0,9),
        BackgroundColor3=PAL.cardTop, Text="✕", TextColor3=PAL.textBright, Font=Enum.Font.GothamBold, TextSize=13, AutoButtonColor=false}, header)
    mk("UICorner", {CornerRadius=UDim.new(0,7)}, closeBtn)

    local drag = mk("TextButton", {Size=UDim2.new(1,-40,1,0), BackgroundTransparency=1, Text="", AutoButtonColor=false}, header)

    content = mk("ScrollingFrame", {Size=UDim2.new(1,-20,1,-56), Position=UDim2.new(0,10,0,50),
        BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=4, ScrollBarImageColor3=PAL.coral,
        CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y, ScrollingDirection=Enum.ScrollingDirection.Y}, panel)
    mk("UIListLayout", {Padding=UDim.new(0,7), SortOrder=Enum.SortOrder.LayoutOrder}, content)
    mk("UIPadding", {PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,6), PaddingLeft=UDim.new(0,4), PaddingRight=UDim.new(0,8)}, content)

    addSection = function(textStr)
        local sec = mk("Frame", {Size=UDim2.new(1,-8,0,22), BackgroundColor3=PAL.cardTop, BackgroundTransparency=0.15}, content)
        mk("UICorner", {CornerRadius=UDim.new(0,6)}, sec)
        mk("TextLabel", {Size=UDim2.new(1,-12,1,0), Position=UDim2.new(0,8,0,0), BackgroundTransparency=1,
            Text=textStr, TextColor3=PAL.accent, Font=Enum.Font.GothamBold, TextSize=11, TextXAlignment=Enum.TextXAlignment.Left}, sec)
    end

    addButton = function(textStr, cb)
        local btn = mk("TextButton", {Size=UDim2.new(1,-8,0,38), BackgroundColor3=PAL.cardTop, Text=textStr,
            TextColor3=PAL.textBright, Font=Enum.Font.GothamBold, TextSize=12, AutoButtonColor=false}, content)
        mk("UICorner", {CornerRadius=UDim.new(0,8)}, btn)
        mk("UIStroke", {Color=PAL.stroke, Thickness=1, Transparency=0.4}, btn)
        btn.MouseButton1Click:Connect(cb)
        return btn
    end

    addToggle = function(textStr, default, cb)
        local row = mk("Frame", {Size=UDim2.new(1,-8,0,36), BackgroundColor3=PAL.cardTop, BackgroundTransparency=0.2}, content)
        mk("UICorner", {CornerRadius=UDim.new(0,8)}, row)
        mk("TextLabel", {Size=UDim2.new(1,-70,1,0), Position=UDim2.new(0,10,0,0), BackgroundTransparency=1,
            Text=textStr, TextColor3=PAL.textBright, Font=Enum.Font.GothamBold, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left}, row)
        local pill = mk("Frame", {Size=UDim2.new(0,48,0,24), Position=UDim2.new(1,-56,0.5,-12), BackgroundColor3=PAL.cardBot}, row)
        mk("UICorner", {CornerRadius=UDim.new(1,0)}, pill)
        local knob = mk("Frame", {Size=UDim2.new(0,20,0,20), Position=UDim2.new(0,2,0.5,-10), BackgroundColor3=PAL.textBright}, pill)
        mk("UICorner", {CornerRadius=UDim.new(1,0)}, knob)
        local on = default and true or false
        local function set(v)
            on = v
            knob.Position = on and UDim2.new(0,26,0.5,-10) or UDim2.new(0,2,0.5,-10)
            pill.BackgroundColor3 = on and PAL.accent or PAL.cardBot
            pcall(cb, on)
        end
        local hit = mk("TextButton", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""}, row)
        hit.MouseButton1Click:Connect(function() set(not on) end)
        return row, set
    end

    -- drag
    local dragging, startPos, startMouse = false, nil, nil
    drag.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            dragging=true; startMouse=i.Position; startPos=panel.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
            local d=i.Position-startMouse
            panel.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end
    end)

    closeBtn.MouseButton1Click:Connect(function()
        pcall(function() sg:Destroy() end)
        ENV.MonkzHubV11 = false
        if ENV.MonkzHubV11_Unload then pcall(ENV.MonkzHubV11_Unload) end
    end)
end

-- ═══════════════════════════════════════════════════════════
-- 4. CORE FEATURES (same as v10.0 — compact)
-- ═══════════════════════════════════════════════════════════
local Net
spawn(function()
    pcall(function()
        local mod=ReplicatedStorage:WaitForChild("Modules",5)
        local core=mod and mod:WaitForChild("Core",3)
        local net=core and core:WaitForChild("Net",3)
        if net then Net=require(net) end
    end)
end)

local function sendChat(msg)
    pcall(function()
        local tcs=game:GetService("TextChatService")
        if tcs and tcs.ChatVersion==Enum.ChatVersion.TextChatService then
            local ch=tcs.TextChannels:FindFirstChild("RBXGeneral")
            if ch then ch:SendAsync(msg); return end
        end
        local ev=ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
        local req=ev and ev:FindFirstChild("SayMessageRequest")
        if req and req:IsA("RemoteEvent") then req:FireServer(msg,"All") end
    end)
end

-- Bio
local function getBioText()
    local tags={"AG","VS","ZM","CS","CT","LW","GT"}
    local c=((LP.DisplayName or "").." "..(LP.Name or "")):upper()
    for _,t in ipairs(tags) do if c:find("%f[%w]"..t.."%f[%W]") then return t.."•PROTECTION ENABLED" end end
    return "MONKz•PROTECTION ENABLED"
end
local function updateBio()
    if not Net then return nil end
    local b=getBioText()
    for _,r in ipairs({"update_bio","set_bio","change_bio","save_bio","update_profile","set_profile","bio_update","profile_update","set_description","update_description"}) do
        pcall(function() Net.send(r,b) end)
        pcall(function() Net.send(r,{bio=b}) end)
    end
    return b
end
spawn(function() waitT(2); updateBio() end)

-- Placeables
local placeables, campfires = {}, {}
pcall(function()
    local f=ReplicatedStorage:FindFirstChild("LargePlaceables")
    if f then for _,it in ipairs(f:GetChildren()) do
        table.insert(placeables,it)
        local n=it.Name:lower()
        if n:find("campfire") or n:find("fire") or n:find("bonfire") then table.insert(campfires,it) end
    end end
end)
local trapItems = #campfires>0 and campfires or placeables
local FPDH = workspace.FallenPartsDestroyHeight
if not FPDH or FPDH>=0 then FPDH=-500 end
local SAFE_Y=FPDH+50

local active, threads, savedCFrame, SAFE_CFRAME = false, {}, nil, nil
local originalHealth, originalMaxHealth = 100,100
local originalSize = {h=1,w=1,d=1}
local counterCount, trackedAttackers = 0, {}
local nukeActive, rgbActive, flingActive = false, false, false
local antiSitActive, antiVoidActive = false, true
local antiCollideActive, alertActive = false, false
local titleVisible, titleStyle, titleText = true, "crimson", "🩸 CRIMSON GUARD 🩸"
local lastSafePos, shelter, shelterReturn = nil,nil,nil
local alertCooldown, stats = 0, {blocked=0,voids=0,alerts=0}

pcall(function()
    local ch=LP.Character; local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
    if hrp then savedCFrame=hrp.CFrame; lastSafePos=hrp.CFrame end
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    if hum then
        originalHealth=hum.Health; originalMaxHealth=hum.MaxHealth
        local ok,desc=pcall(function() return hum:GetAppliedDescription() end)
        if ok and desc then originalSize={h=desc.HeightScale or 1,w=desc.WidthScale or 1,d=desc.DepthScale or 1} end
    end
end)

local function applySize(h,w,d)
    if not Net then return end
    local hum=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid"); if not hum then return end
    local ok,desc=pcall(function() return hum:GetAppliedDescription() end); if not ok or not desc then return end
    local props={HeightScale=h,WidthScale=w,DepthScale=d,HeadScale=math.clamp(h,0.5,3),ProportionScale=0,BodyTypeScale=0,Shirt=0,Pants=0,GraphicTShirt=0,
        Face=desc.Face,Head=desc.Head,Torso=desc.Torso,LeftArm=desc.LeftArm,RightArm=desc.RightArm,LeftLeg=desc.LeftLeg,RightLeg=desc.RightLeg,
        WalkAnimation=0,RunAnimation=0,JumpAnimation=0,FallAnimation=0,ClimbAnimation=0,IdleAnimation=0,SwimAnimation=0}
    pcall(function() Net.send("wear_outfit_from_desc",{accessories={},properties=props}) end)
end
local function setRGB(hue)
    if not Net then return end
    local c=Color3.fromHSV(hue,1,1)
    pcall(function() Net.send("skin_tone",c.R,c.G,c.B) end)
end
local function spawnItemAt(cf,useCF)
    if not Net then return end
    local list=useCF and trapItems or placeables; if #list==0 then return end
    local it=list[math.random(1,#list)]
    pcall(function() Net.get("large_place",it,cf) end)
end
local function cleanupItems()
    if not Net then return 0 end
    local folder=workspace:FindFirstChild("PlacedModels"); if not folder then return 0 end
    local items={}; for _,o in ipairs(folder:GetDescendants()) do if o:IsA("Model") or o:IsA("Part") then table.insert(items,o) end end
    local del=0
    if #items>100 then for i=1,(#items-100) do
        local obj=items[i]; local cd=obj:FindFirstChildWhichIsA("ClickDetector",true)
        if cd then pcall(function() Net.send("cd",cd:GetFullName()) end) end
        pcall(function() Net.send("remove_placeable",obj) end); del+=1
    end end
    return del
end

local function buildCage(attacker)
    if not attacker or not attacker.Character then return end
    local char=attacker.Character; local hrp=char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    local ok,cf,size=pcall(function() return char:GetBoundingBox() end)
    if not ok or not cf or not size then cf=hrp.CFrame; size=Vector3.new(4,5,2) end
    local w=math.max(size.X,size.Z); local h=size.Y
    local r=math.clamp(w/2+4,5,28); local c=math.clamp(math.ceil(r*1.4),8,20); local l=math.clamp(math.ceil(h/3),2,5)
    local cp,hh=cf.Position,h/2
    for i=1,c do local a=(i/c)*math.pi*2; spawnItemAt(CFrame.new(cp+Vector3.new(math.cos(a)*r,-hh-1,math.sin(a)*r)),true) end
    for ly=1,l do local y=-hh+(h/l)*ly; for i=1,c do local a=(i/c)*math.pi*2; spawnItemAt(CFrame.new(cp+Vector3.new(math.cos(a)*r,y,math.sin(a)*r)),true) end end
    for i=1,c do local a=(i/c)*math.pi*2; spawnItemAt(CFrame.new(cp+Vector3.new(math.cos(a)*r,hh+2,math.sin(a)*r)),true) end
end
local function trapPlayer(attacker)
    if not attacker or attacker==LP then return end
    counterCount+=1; trackedAttackers[attacker]={untilTime=tick()+10,lastFollowed=0}
    spawn(function() for i=1,3 do if not attacker.Parent or not attacker.Character then break end buildCage(attacker); waitT(0.15) end end)
end
local function flingAllPlayers()
    for _,p in ipairs(Players:GetPlayers()) do if p~=LP and p.Character then
        local h=p.Character:FindFirstChild("HumanoidRootPart")
        if h then for i=1,5 do spawnItemAt(CFrame.new(h.Position+Vector3.new(math.random(-3,3),math.random(-3,3),math.random(-3,3)))) end end
    end end
end
local function applyAntiSit(char)
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Seated,false); hum.Sit=false end) end
end
local function applyPositionLock(char)
    if not char then return end
    local hrp=char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    for _,c in ipairs(hrp:GetChildren()) do if c.Name:find("MonkzLock_") then pcall(function() c:Destroy() end) end end
    mk("BodyVelocity",{Name="MonkzLock_BV",Velocity=Vector3.new(),MaxForce=Vector3.new(math.huge,math.huge,math.huge)},hrp)
    mk("BodyGyro",{Name="MonkzLock_BG",CFrame=SAFE_CFRAME or CFrame.new(hrp.Position),MaxTorque=Vector3.new(math.huge,math.huge,math.huge)},hrp)
    mk("BodyAngularVelocity",{Name="MonkzLock_BAV",AngularVelocity=Vector3.new(),MaxTorque=Vector3.new(math.huge,math.huge,math.huge)},hrp)
    pcall(function() hrp.Anchored=true end)
    local hum=char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum.MaxHealth=math.huge; hum.Health=math.huge; hum:ChangeState(Enum.HumanoidStateType.Physics) end) end
end
local function removePositionLock(char)
    if not char then return end
    local hrp=char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    for _,c in ipairs(hrp:GetChildren()) do if c.Name:find("MonkzLock_") then pcall(function() c:Destroy() end) end end
    pcall(function() hrp.Anchored=false end)
    local hum=char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum.MaxHealth=originalMaxHealth; hum.Health=originalHealth; hum:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
end

local function startNuke()
    if nukeActive or not Net then return false end
    nukeActive=true
    spawn(function()
        sendChat("▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬")
        waitT(0.3); sendChat("🩸⚡ CRIMSON STORM ACTIVATED ⚡🩸")
        waitT(0.3); sendChat("👑 BY: "..(LP.DisplayName or LP.Name).." 👑")
        waitT(0.3); sendChat("🔥 CHAOS UNLEASHED 🔥")
        waitT(0.3); sendChat("▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬")
    end)
    local tc=0
    spawn(function() while nukeActive do
        tc+=1
        pcall(function() local ph=tc%4
            if ph==1 then applySize(50000,50000,50000) elseif ph==2 then applySize(0.01,50000,50000)
            elseif ph==3 then applySize(50000,0.01,0.01) else applySize(10000,10000,10000) end end)
        local hrp=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if hrp and #placeables>0 then for i=1,50 do spawn(function()
            spawnItemAt(hrp.CFrame*CFrame.new(math.random(-800,800),math.random(-100,500),math.random(-800,800))) end) end end
        for _,p in ipairs(Players:GetPlayers()) do if p~=LP and p.Character then
            local h=p.Character:FindFirstChild("HumanoidRootPart")
            if h then for i=1,5 do spawnItemAt(CFrame.new(h.Position+Vector3.new(math.random(-3,3),math.random(-3,3),math.random(-3,3)))) end end
        end end
        pcall(function() Net.send("change_weather","Thunder") end)
        pcall(function() Net.send("change_weather","Rain") end)
        pcall(function() Net.send("change_time",math.random(0,24)) end)
        setRGB((tc*0.1)%1)
        if tc%3==0 then cleanupItems() end
        waitT(0.05)
    end end)
    return true
end
local function stopNuke() nukeActive=false end

local function openShelter()
    local hrp=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    if not shelter then
        shelter=mk("Part",{Name="MonkzShelter",Anchored=true,Size=Vector3.new(80,2,80),Material=Enum.Material.Neon,Color=PAL.accentMid,Transparency=0.35,CanCollide=true},workspace)
        mk("Part",{Name="Glow",Anchored=true,CanCollide=false,Size=Vector3.new(76,0.2,76),Material=Enum.Material.Neon,Color=PAL.coral,Transparency=0.6,CFrame=CFrame.new()},shelter)
    end
    shelterReturn=hrp.CFrame
    local b=hrp.Position+Vector3.new(0,900,0)
    shelter.CFrame=CFrame.new(b.X,b.Y-4,b.Z)
    local g=shelter:FindFirstChild("Glow"); if g then g.CFrame=shelter.CFrame*CFrame.new(0,1.1,0) end
    hrp.CFrame=CFrame.new(b.X,b.Y+4,b.Z)
end
local function closeShelter()
    local hrp=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if hrp and shelterReturn then hrp.CFrame=shelterReturn; shelterReturn=nil end
    if shelter then pcall(function() shelter:Destroy() end); shelter=nil end
end

-- Background loops
spawn(function() while ENV.MonkzHubV11 do waitT(0.1)
    if antiCollideActive then for _,p in ipairs(Players:GetPlayers()) do if p~=LP and p.Character then
        for _,pt in ipairs(p.Character:GetDescendants()) do if pt:IsA("BasePart") and pt.CanCollide then pt.CanCollide=false end end
    end end end
end end)

spawn(function() while ENV.MonkzHubV11 do waitT(0.15)
    local ch=LP.Character; local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    if hrp and hum and not shelterReturn then
        if hum.FloorMaterial~=Enum.Material.Air and hrp.AssemblyLinearVelocity.Magnitude<40 then lastSafePos=hrp.CFrame end
        if active and antiVoidActive then
            local fy=FPDH+80
            if hrp.Position.Y<fy and lastSafePos then
                hrp.AssemblyLinearVelocity=Vector3.new(); hrp.CFrame=lastSafePos+Vector3.new(0,4,0); stats.voids+=1
            end
        end
    end
end end)

local lastCF=nil
local function startDetection()
    threads[#threads+1]=spawn(function() while active do
        local ch=LP.Character; local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
        if hrp then
            local v=hrp.AssemblyLinearVelocity; local p=hrp.Position
            if v.Magnitude>300 then
                local d,near=nil,math.huge
                for _,pl in ipairs(Players:GetPlayers()) do if pl~=LP and pl.Character then
                    local ph=pl.Character:FindFirstChild("HumanoidRootPart")
                    if ph then local dd=(ph.Position-p).Magnitude; if dd<near then near=dd; d=pl end end
                end end
                if d then trapPlayer(d) end
            end
            if lastCF and (p-lastCF).Magnitude>30 then
                if SAFE_CFRAME then pcall(function() hrp.CFrame=SAFE_CFRAME end) end
                for _,pl in ipairs(Players:GetPlayers()) do if pl~=LP and pl.Character then
                    local ph=pl.Character:FindFirstChild("HumanoidRootPart")
                    if ph and (ph.Position-lastCF).Magnitude<100 then trapPlayer(pl) end
                end end
            end
            if v.Magnitude>0.1 then pcall(function() hrp.AssemblyLinearVelocity=Vector3.new(); hrp.AssemblyAngularVelocity=Vector3.new() end) end
            lastCF=p
        end
        waitT(0.02)
    end end)
end
local function startFollowerLoop()
    threads[#threads+1]=spawn(function() while active do
        local now=tick()
        for att,st in pairs(trackedAttackers) do
            if not att or not att.Parent then trackedAttackers[att]=nil
            elseif now>st.untilTime then trackedAttackers[att]=nil
            elseif now-st.lastFollowed>0.2 then if att.Character then pcall(function() buildCage(att) end) end; st.lastFollowed=now end
        end
        waitT(0.1)
    end end)
end
local function startCleanupLoop()
    threads[#threads+1]=spawn(function() while active do cleanupItems(); waitT(0.25) end end)
end
local function startRGBLoop()
    if not rgbActive then return end
    spawn(function() local h=0; while rgbActive do h=(h+0.15)%1; setRGB(h); waitT(0.03) end end)
end
local function startFlingLoop()
    if not flingActive then return end
    spawn(function() while flingActive do flingAllPlayers(); waitT(0.1) end end)
end
local function startProtection()
    if active then return false end
    active=true; counterCount=0; trackedAttackers={}
    local ch=LP.Character; local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp then active=false; return false end
    savedCFrame=hrp.CFrame; SAFE_CFRAME=CFrame.new(savedCFrame.Position.X,SAFE_Y,savedCFrame.Position.Z)
    pcall(function() hrp.CFrame=SAFE_CFRAME end); waitT(0.1)
    applyPositionLock(ch); startDetection(); startFollowerLoop(); startCleanupLoop()
    return true
end
local function stopProtection()
    active=false; stopNuke()
    if shelter then pcall(function() closeShelter() end) end
    for _,t in ipairs(threads) do pcall(function() task.cancel(t) end) end
    threads={}; trackedAttackers={}; pcall(cleanupItems)
    local ch=LP.Character
    if ch then removePositionLock(ch)
        pcall(function() applySize(originalSize.h,originalSize.w,originalSize.d); if Net then Net.send("skin_tone",0.8,0.6,0.5) end end)
        local hrp=ch:FindFirstChild("HumanoidRootPart"); if hrp and savedCFrame then pcall(function() hrp.CFrame=savedCFrame end) end
    end
end

pcall(function()
    LP.CharacterAdded:Connect(function(c)
        waitT(0.5); applyAntiSit(c)
        if antiSitActive then applyAntiSit(c) end
        if active then waitT(0.5); if active then applyPositionLock(c) end end
    end)
end)

-- ═══════════════════════════════════════════════════════════
-- 5. BUILD PAGES via Adapter (Vanadora ya Fallback)
-- ═══════════════════════════════════════════════════════════
local function buildUI()
    if USE_VANADORA then
        local pMain = AddPage("🛡️ Protection")
        local pDanger = AddPage("🚨 Danger Zone")
        local pBio = AddPage("📝 Bio")
        local pShelter = AddPage("🕊️ Sky Shelter")
        local pMisc = AddPage("🎨 Misc")

        AddButton(pMain, "🛡️ ACTIVATE PROTECTION", function()
            if not active then startProtection() else stopProtection() end
        end)
        AddToggle(pMain, "Anti-Sit", false, function(v)
            antiSitActive=v
            if v then applyAntiSit(LP.Character); spawn(function() while antiSitActive do applyAntiSit(LP.Character); waitT(0.5) end end) end
        end)
        AddToggle(pMain, "Anti-Void", true, function(v) antiVoidActive=v end)

        AddButton(pDanger, "🚨 DANGER — NUKE SERVER", function()
            if not active then sendChat("⚠️ Activate protection first") return end
            if not nukeActive then startNuke() else stopNuke() end
        end)

        AddButton(pBio, "📝 REFRESH BIO", function() local b=updateBio(); if b then sendChat("Bio: "..b) end end)

        AddButton(pShelter, "🕊️ OPEN SKY SHELTER", openShelter)
        AddButton(pShelter, "↩️ RETURN TO NORMAL", closeShelter)

        AddToggle(pMisc, "Rainbow Skin", false, function(v) rgbActive=v; if v then startRGBLoop() end end)
        AddToggle(pMisc, "Fling All Players", false, function(v) flingActive=v; if v then startFlingLoop() end end)
        AddButton(pMisc, "🌊 Water Carpet", function() applySize(0.01,50000,50000) end)
        AddButton(pMisc, "🏔️ Sky Pillar", function() applySize(50000,0.01,0.01) end)
        AddButton(pMisc, "🧊 Giant Cube", function() applySize(10000,10000,10000) end)
        AddButton(pMisc, "↺ Reset Size", function() applySize(1,1,1) end)
        AddButton(pMisc, "🧹 Clean All Items", cleanupItems)
    else
        addSection("🛡️ PROTECTION")
        addButton("🛡️ ACTIVATE / STOP PROTECTION", function()
            if not active then if startProtection() then sendChat("🛡️ Protection ON") end
            else stopProtection(); sendChat("🛑 Protection OFF") end
        end)
        addToggle("Anti-Sit", false, function(v)
            antiSitActive=v
            if v then applyAntiSit(LP.Character); spawn(function() while antiSitActive do applyAntiSit(LP.Character); waitT(0.5) end end) end
        end)
        addToggle("Anti-Void", true, function(v) antiVoidActive=v end)
        addToggle("Anti-Collision", false, function(v) antiCollideActive=v end)
        addToggle("Fast-Mover Alert", false, function(v) alertActive=v end)

        addSection("🚨 DANGER ZONE")
        addButton("🚨 DANGER — NUKE SERVER", function()
            if not active then sendChat("⚠️ Activate protection first") return end
            if not nukeActive then startNuke() else stopNuke() end
        end)

        addSection("📝 BIO")
        addButton("📝 REFRESH BIO", function() local b=updateBio(); if b then sendChat("Bio: "..b) end end)

        addSection("🕊️ SKY SHELTER")
        addButton("🕊️ OPEN SKY SHELTER", openShelter)
        addButton("↩️ RETURN TO NORMAL", closeShelter)

        addSection("🚀 FLING & RGB")
        addToggle("Fling All Players", false, function(v) flingActive=v; if v then startFlingLoop() end end)
        addToggle("Rainbow Skin", false, function(v) rgbActive=v; if v then startRGBLoop() else pcall(function() if Net then Net.send("skin_tone",0.8,0.6,0.5) end end) end end)

        addSection("📏 SIZE")
        addButton("🌊 Water Carpet", function() applySize(0.01,50000,50000) end)
        addButton("🏔️ Sky Pillar", function() applySize(50000,0.01,0.01) end)
        addButton("🧊 Giant Cube", function() applySize(10000,10000,10000) end)
        addButton("↺ Reset Size", function() applySize(1,1,1) end)

        addSection("🧹 CLEANUP")
        addButton("🧹 Clean All Items", cleanupItems)
    end
end

buildUI()

-- Startup
spawn(function()
    waitT(0.5)
    sendChat("▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬")
    waitT(0.3); sendChat("🩸 MONKz HUB v11.0 LOADED 🩸")
    waitT(0.3); sendChat("👑 BY: "..(LP.DisplayName or LP.Name).." 👑")
    waitT(0.3); sendChat("🎨 "..(USE_VANADORA and "Vanadora UI" or "Crimson Noir Fallback").." 🎨")
    waitT(0.3); sendChat("▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬")
end)

ENV.MonkzHubV11_Unload = function()
    stopProtection()
    rgbActive=false; flingActive=false; antiSitActive=false
    ENV.MonkzHubV11=false
end

print("[MONKz] ✅ v11.0 loaded — Vanadora="..tostring(USE_VANADORA).." · Fallback="..tostring(FALLBACK))