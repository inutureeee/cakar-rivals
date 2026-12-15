--// ÇAKAR CHEATS (hafif) | Rakipler | Xeno
--// Aimbot + FOV + ESP. Sağ Shift: gizle/göster • End: kapat

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local genv = (getgenv and getgenv()) or _G
if genv.CakarCleanup then pcall(genv.CakarCleanup) end

local lp = Players.LocalPlayer
local S = { aim = false, esp = false, show = true, team = true, wall = true, fov = 160, smooth = 60, part = "Head" }
local WHITE, ACCENT = Color3.new(1, 1, 1), Color3.fromRGB(255, 120, 40)
local ON, OFF = Color3.fromRGB(230, 95, 20), Color3.fromRGB(35, 35, 48)

local function mk(class, props, par)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = par
    return o
end

----------------------------------------------------------------
-- MENÜ (tek pencere, elle yerleşim)
----------------------------------------------------------------
local ok, root = pcall(function() return (gethui and gethui()) or game:GetService("CoreGui") end)
if not ok or not root then root = lp:WaitForChild("PlayerGui") end

local gui = mk("ScreenGui", { Name = "CakarLite", ResetOnSpawn = false, IgnoreGuiInset = true }, root)
local main = mk("Frame", {
    Size = UDim2.new(0, 230, 0, 324), Position = UDim2.new(0, 20, 0.3, 0),
    BackgroundColor3 = Color3.fromRGB(10, 10, 14), BorderSizePixel = 0, Active = true,
}, gui)
pcall(function() main.Draggable = true end)

mk("TextLabel", {
    Size = UDim2.new(1, -40, 0, 30), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1,
    Text = "◆ ÇAKAR CHEATS", TextColor3 = ACCENT, Font = Enum.Font.GothamBlack, TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
}, main)
local closeBtn = mk("TextButton", {
    Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -30, 0, 3),
    BackgroundColor3 = Color3.fromRGB(200, 60, 60), Text = "X", TextColor3 = WHITE,
    Font = Enum.Font.GothamBold, TextSize = 12,
}, main)

local function tog(label, key, y)
    local b = mk("TextButton", {
        Size = UDim2.new(1, -16, 0, 28), Position = UDim2.new(0, 8, 0, y), BackgroundColor3 = OFF,
        Text = "", TextColor3 = WHITE, Font = Enum.Font.GothamMedium, TextSize = 13,
    }, main)
    local function r()
        b.Text = label .. ": " .. (S[key] and "AÇIK" or "KAPALI")
        b.BackgroundColor3 = S[key] and ON or OFF
    end
    r()
    b.MouseButton1Click:Connect(function()
        S[key] = not S[key]
        r()
    end)
end

local function stepper(label, key, y, d, lo, hi)
    local t = mk("TextLabel", {
        Size = UDim2.new(1, -16, 0, 28), Position = UDim2.new(0, 8, 0, y), BackgroundTransparency = 1,
        TextColor3 = WHITE, Font = Enum.Font.Gotham, TextSize = 13,
    }, main)
    local function r() t.Text = label .. ": " .. S[key] end
    r()
    local function side(txt, x, sgn)
        local b = mk("TextButton", {
            Size = UDim2.new(0, 30, 0, 24), Position = x, BackgroundColor3 = OFF, Text = txt,
            TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 14,
        }, main)
        b.Position = UDim2.new(x.X.Scale, x.X.Offset, 0, y + 2)
        b.MouseButton1Click:Connect(function()
            S[key] = math.clamp(S[key] + sgn * d, lo, hi)
            r()
        end)
    end
    side("-", UDim2.new(0, 8, 0, 0), -1)
    side("+", UDim2.new(1, -38, 0, 0), 1)
end

tog("Aimbot", "aim", 34)
tog("FOV çemberi", "show", 66)
tog("ESP", "esp", 98)
tog("Takım kontrolü", "team", 130)
tog("Duvar kontrolü", "wall", 162)
stepper("Aimbot FOV", "fov", 194, 20, 30, 500)
stepper("Hız (100 = anında)", "smooth", 226, 10, 10, 100)
local partBtn = mk("TextButton", {
    Size = UDim2.new(1, -16, 0, 26), Position = UDim2.new(0, 8, 0, 262), BackgroundColor3 = OFF,
    Text = "Hedef: Head", TextColor3 = WHITE, Font = Enum.Font.GothamMedium, TextSize = 13,
}, main)
partBtn.MouseButton1Click:Connect(function()
    S.part = (S.part == "Head") and "Torso" or "Head"
    partBtn.Text = "Hedef: " .. ((S.part == "Head") and "Head" or "Gövde")
end)

local hintLabel = mk("TextLabel", {
    Size = UDim2.new(1, -16, 0, 26), Position = UDim2.new(0, 8, 0, 296), BackgroundTransparency = 1,
    Text = "Sağ Shift: gizle • End: kapat", TextColor3 = Color3.fromRGB(150, 150, 170),
    Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true,
}, main)

----------------------------------------------------------------
-- AIMBOT (FOV çemberi ekran ortasında)
----------------------------------------------------------------
local circle = mk("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.fromOffset(S.fov * 2, S.fov * 2), BackgroundTransparency = 1, Visible = false,
}, gui)
mk("UICorner", { CornerRadius = UDim.new(1, 0) }, circle)
mk("UIStroke", { Color = ACCENT, Thickness = 1.5 }, circle)

local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
pcall(function() rp.RespectCanCollide = true end) -- çarpışmasız/görünmez parçalar engel sayılmasın

local function enemy(plr)
    return plr ~= lp and not (S.team and lp.Team ~= nil and plr.Team == lp.Team)
end

local function alive(char)
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local function bodyParts(char)
    local head = char:FindFirstChild("Head")
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    local root = char:FindFirstChild("HumanoidRootPart")
    if S.part == "Head" then return { head, torso, root } end
    return { torso, root, head }
end

-- Kamera (silah/kol modeli) ve kendi karakterin ışını engellemesin
local function rayClear(cam, part, char)
    rp.FilterDescendantsInstances = { char, cam, lp.Character }
    local o = cam.CFrame.Position
    return workspace:Raycast(o, part.Position - o, rp) == nil
end

-- Önce kafa, kafa görünmüyorsa gövde: FOV içindeki ve görünen ilk parça
local function pickPart(cam, char, limit)
    local center = cam.ViewportSize / 2
    local parts = bodyParts(char)
    for i = 1, 3 do
        local p = parts[i]
        if p then
            local v, on = cam:WorldToViewportPoint(p.Position)
            if on and (Vector2.new(v.X, v.Y) - center).Magnitude <= limit
                and (not S.wall or rayClear(cam, p, char)) then
                return p
            end
        end
    end
    return nil
end

local locked, lockedPart, lastGood = nil, nil, 0

local function findTarget(cam)
    -- 1) Kilitli hedef hâlâ uygunsa bırakma (FOV'u %30 geniş tutuyoruz)
    if locked and locked.Parent and alive(locked) then
        local p = pickPart(cam, locked, S.fov * 1.3)
        if p then return locked, p end
    end
    -- 2) Yeni hedef: ekran ortasına en yakın uygun düşman
    local center = cam.ViewportSize / 2
    local cands = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        local char = plr.Character
        if enemy(plr) and alive(char) then
            local r = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
            if r then
                local v, on = cam:WorldToViewportPoint(r.Position)
                if on then
                    cands[#cands + 1] = { char, (Vector2.new(v.X, v.Y) - center).Magnitude }
                end
            end
        end
    end
    table.sort(cands, function(a, b) return a[2] < b[2] end)
    for _, c in ipairs(cands) do
        local p = pickPart(cam, c[1], S.fov)
        if p then return c[1], p end
    end
    return nil
end

pcall(function() RunService:UnbindFromRenderStep("CakarAim") end)
-- Oyunun kamera kodundan SONRA çalışsın diye en son öncelikte
RunService:BindToRenderStep("CakarAim", Enum.RenderPriority.Last.Value, function()
    circle.Visible = S.aim and S.show
    if not S.aim then
        locked, lockedPart = nil, nil
        return
    end
    circle.Size = UDim2.fromOffset(S.fov * 2, S.fov * 2)
    local cam = workspace.CurrentCamera
    if not cam then return end

    local okT, char, part = pcall(findTarget, cam)
    if okT and char and part then
        locked, lockedPart, lastGood = char, part, tick()
    elseif lockedPart and lockedPart.Parent and tick() - lastGood < 0.12 then
        -- görünürlük kısa süreli kesilirse kilidi hemen bırakma
    else
        locked, lockedPart = nil, nil
        return
    end
    cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, lockedPart.Position), S.smooth / 100)
end)

----------------------------------------------------------------
-- ESP: Highlight + altında can yazısı, yeşil can barı ve eldeki silah
----------------------------------------------------------------
local esp = {}
local alive = true

local function dropHl(plr)
    local o = esp[plr]
    if o then
        pcall(function() o.hl:Destroy() end)
        pcall(function() o.bb:Destroy() end)
        esp[plr] = nil
    end
end

-- Eldeki silah tespiti
local STD = {}
for _, n in ipairs({
    "Head", "Torso", "UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand",
    "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
    "RightUpperLeg", "RightLowerLeg", "RightFoot", "Left Arm", "Right Arm", "Left Leg", "Right Leg",
    "HumanoidRootPart", "Humanoid", "Animate", "Health", "Shirt", "Pants", "ShirtGraphic",
    "BodyColors", "Accessory", "Highlight", "HumanoidDescription",
}) do STD[n] = true end

local GENERIC = { weapon = true, item = true, gun = true, tool = true, equipped = true, held = true, handle = true }
local KEYS = { "weap", "equip", "gun", "tool", "item", "held", "knife", "sword" }

local function matchKey(name)
    local l = name:lower()
    for _, k in ipairs(KEYS) do
        if l:find(k, 1, true) then return true end
    end
    return false
end

-- "Weapon" gibi genel bir isimse içindeki gerçek isme bak
local function deepName(inst)
    if not GENERIC[inst.Name:lower()] then return inst.Name end
    for _, c in ipairs(inst:GetChildren()) do
        if (c:IsA("Model") or c:IsA("BasePart") or c:IsA("Tool")) and not GENERIC[c.Name:lower()] then
            return c.Name
        end
    end
    return inst.Name
end

local function heldGuess(char)
    for _, c in ipairs(char:GetChildren()) do
        if (c:IsA("Model") or c:IsA("Tool")) and not STD[c.Name] then return deepName(c) end
    end
    for _, handName in ipairs({ "RightHand", "Right Arm", "RightLowerArm" }) do
        local hand = char:FindFirstChild(handName)
        if hand then
            for _, c in ipairs(hand:GetChildren()) do
                if (c:IsA("Model") or c:IsA("Tool") or c:IsA("BasePart")) and not STD[c.Name] then
                    return deepName(c)
                end
            end
        end
    end
    return nil
end

-- Silah bulunamazsa karakter bilgisini bir kez panoya kopyalar ve konsola (F9) yazar
local dumped = false
local function dumpOnce(plr, char)
    if dumped then return end
    dumped = true
    local lines = { "[ÇAKAR] silah bulunamadı: " .. plr.Name }
    for k, v in pairs(char:GetAttributes()) do lines[#lines + 1] = "char attr: " .. k .. " = " .. tostring(v) end
    for k, v in pairs(plr:GetAttributes()) do lines[#lines + 1] = "plr attr: " .. k .. " = " .. tostring(v) end
    for _, c in ipairs(char:GetChildren()) do lines[#lines + 1] = "char: " .. c.ClassName .. " " .. c.Name end
    for _, hn in ipairs({ "RightHand", "Right Arm" }) do
        local h = char:FindFirstChild(hn)
        if h then
            for _, c in ipairs(h:GetChildren()) do lines[#lines + 1] = hn .. ": " .. c.ClassName .. " " .. c.Name end
        end
    end
    for _, c in ipairs(plr:GetChildren()) do lines[#lines + 1] = "plr: " .. c.ClassName .. " " .. c.Name end
    local text = table.concat(lines, "\n")
    print(text)
    local copied = false
    pcall(function()
        if setclipboard then
            setclipboard(text)
            copied = true
        end
    end)
    hintLabel.Text = copied and "Silah bulunamadı: bilgi panoya kopyalandı, bana yapıştır"
        or "Silah bulunamadı: F9 konsolundaki bilgiyi bana yapıştır"
end

local function weaponName(plr, char)
    local tool = char:FindFirstChildWhichIsA("Tool", true)
    if tool then return tool.Name end

    for _, holder in ipairs({ char, plr }) do
        for k, v in pairs(holder:GetAttributes()) do
            if matchKey(k) and v ~= nil and tostring(v) ~= "" then return tostring(v) end
        end
        for _, c in ipairs(holder:GetChildren()) do
            if matchKey(c.Name) then
                if c:IsA("ValueBase") then
                    if tostring(c.Value) ~= "" then return tostring(c.Value) end
                elseif c:IsA("Model") or c:IsA("Tool") then
                    return deepName(c)
                end
            end
        end
    end

    local g = heldGuess(char)
    if g then return g end
    dumpOnce(plr, char)
    return "—"
end

local function createEsp(plr, char, root)
    local hl = mk("Highlight", {
        Adornee = char, FillColor = Color3.fromRGB(255, 70, 40),
        OutlineColor = WHITE, FillTransparency = 0.55,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
    }, gui)

    -- Oyuncunun ayaklarının altında: [can yazısı] / [yeşil bar] / [silah]
    local bb = mk("BillboardGui", {
        Adornee = root, AlwaysOnTop = true,
        Size = UDim2.fromOffset(110, 44), StudsOffset = Vector3.new(0, -3.5, 0),
    }, gui)
    local hp = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1,
        TextColor3 = Color3.fromRGB(80, 255, 110), Font = Enum.Font.GothamBold, TextSize = 13,
        TextStrokeTransparency = 0.4,
    }, bb)
    local barBg = mk("Frame", {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 17),
        Size = UDim2.fromOffset(90, 6), BackgroundColor3 = Color3.fromRGB(20, 20, 20),
        BorderSizePixel = 0,
    }, bb)
    local fill = mk("Frame", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(60, 255, 90),
        BorderSizePixel = 0,
    }, barBg)
    local wpn = mk("TextLabel", {
        Position = UDim2.new(0, 0, 0, 26), Size = UDim2.new(1, 0, 0, 14),
        BackgroundTransparency = 1, TextColor3 = WHITE, Font = Enum.Font.GothamMedium,
        TextSize = 12, TextStrokeTransparency = 0.4,
    }, bb)

    local o = { char = char, hl = hl, bb = bb, hp = hp, fill = fill, wpn = wpn }
    esp[plr] = o
    return o
end

task.spawn(function()
    while alive do
        pcall(function()
            for _, plr in ipairs(Players:GetPlayers()) do
                local char = plr.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if S.esp and hum and root and hum.Health > 0 and enemy(plr) then
                    local o = esp[plr]
                    if o and o.char ~= char then
                        dropHl(plr)
                        o = nil
                    end
                    if not o then o = createEsp(plr, char, root) end
                    local hp = math.max(hum.Health, 0)
                    local maxHp = math.max(hum.MaxHealth, 1)
                    o.hp.Text = tostring(math.floor(hp + 0.5))
                    o.fill.Size = UDim2.new(math.clamp(hp / maxHp, 0, 1), 0, 1, 0)
                    o.wpn.Text = weaponName(plr, char)
                else
                    dropHl(plr)
                end
            end
        end)
        task.wait(0.15)
    end
end)
local remConn = Players.PlayerRemoving:Connect(dropHl)

----------------------------------------------------------------
-- KAPAT / GİZLE
----------------------------------------------------------------
local inputConn
local function cleanup()
    alive = false
    S.aim, S.esp = false, false
    pcall(function() RunService:UnbindFromRenderStep("CakarAim") end)
    remConn:Disconnect()
    if inputConn then inputConn:Disconnect() end
    for plr in pairs(esp) do dropHl(plr) end
    pcall(function() gui:Destroy() end)
    genv.CakarCleanup = nil
end
genv.CakarCleanup = cleanup

closeBtn.MouseButton1Click:Connect(cleanup)
inputConn = UIS.InputBegan:Connect(function(input)
    if UIS:GetFocusedTextBox() then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
    elseif input.KeyCode == Enum.KeyCode.End then
        cleanup()
    end
end)
