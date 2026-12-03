-- RANHUB | Blade Ball Script
-- Owner: LOLASSR5
-- Executor: Delta (Mobile)

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local RS               = game:GetService("ReplicatedStorage")
local TweenService     = game:GetService("TweenService")
local lp               = Players.LocalPlayer

-- ══════════════════════════════════════════
--  REMOTES
-- ══════════════════════════════════════════
local NET     = RS.Packages._Index["sleitnick_net@0.1.0"].net
local ParryRE = NET.RE["def41c077b174a3cab563e21b5db06fa"]
local BlockRE = NET.RE["BlockPressInput"]

-- ══════════════════════════════════════════
--  FLAGS
-- ══════════════════════════════════════════
local Flags = {
    AutoParry     = false,
    AutoSpam      = false,
    SpamSpeed     = 0.05,
    ParryRange    = 30,
    KillAura      = false,
    KillAuraRange = 25,
    BallESP       = false,
    Chams         = false,
    Fullbright    = false,
    InfJump       = false,
    TeleportBall  = false,
    WalkSpeed     = 16,
    JumpPower     = 100,
}

-- ══════════════════════════════════════════
--  OWNER INFO
-- ══════════════════════════════════════════
local OWNER_NAME   = "LOLASSR5"
local OWNER_USERID = nil
pcall(function() OWNER_USERID = Players:GetUserIdFromNameAsync(OWNER_NAME) end)

-- ══════════════════════════════════════════
--  UI BUILDER
-- ══════════════════════════════════════════
local gui = Instance.new("ScreenGui")
gui.Name           = "RANHUB_UI"
gui.ResetOnSpawn   = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent         = game:GetService("CoreGui")

-- Colors
local C = {
    bg      = Color3.fromRGB(12, 12, 16),
    panel   = Color3.fromRGB(20, 20, 28),
    header  = Color3.fromRGB(16, 16, 22),
    accent  = Color3.fromRGB(0, 220, 130),
    red     = Color3.fromRGB(220, 60, 60),
    text    = Color3.fromRGB(220, 220, 220),
    sub     = Color3.fromRGB(130, 130, 140),
    togOn   = Color3.fromRGB(0, 200, 110),
    togOff  = Color3.fromRGB(50, 50, 60),
    slider  = Color3.fromRGB(30, 30, 42),
}

local function mkCorner(r, p)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,r); c.Parent = p
end
local function mkStroke(col, t, p)
    local s = Instance.new("UIStroke"); s.Color = col; s.Thickness = t; s.Parent = p
end
local function mkPad(t,b,l,r,p)
    local pad = Instance.new("UIPadding")
    pad.PaddingTop=UDim.new(0,t); pad.PaddingBottom=UDim.new(0,b)
    pad.PaddingLeft=UDim.new(0,l); pad.PaddingRight=UDim.new(0,r)
    pad.Parent = p
end

-- ── Main Frame ───────────────────────────
local main = Instance.new("Frame")
main.Size            = UDim2.new(0, 300, 0, 400)
main.Position        = UDim2.new(0.5, -150, 0.5, -200)
main.BackgroundColor3 = C.bg
main.BorderSizePixel = 0
main.ZIndex          = 10
main.Parent          = gui
mkCorner(12, main)
mkStroke(C.accent, 1.2, main)

-- ── Drag ─────────────────────────────────
local dragging, dragStart, startPos = false, nil, nil
local header = Instance.new("Frame")
header.Size            = UDim2.new(1, 0, 0, 36)
header.BackgroundColor3 = C.header
header.BorderSizePixel = 0
header.ZIndex          = 11
header.Parent          = main
mkCorner(12, header)

-- fix bottom corners of header
local headerFix = Instance.new("Frame")
headerFix.Size = UDim2.new(1,0,0,12)
headerFix.Position = UDim2.new(0,0,1,-12)
headerFix.BackgroundColor3 = C.header
headerFix.BorderSizePixel = 0
headerFix.ZIndex = 11
headerFix.Parent = header

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,-80,1,0)
title.Position = UDim2.new(0,12,0,0)
title.BackgroundTransparency = 1
title.Text = "RANHUB"
title.TextColor3 = C.accent
title.TextSize = 15
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 12
title.Parent = header

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(0,120,1,0)
sub.Position = UDim2.new(1,-125,0,0)
sub.BackgroundTransparency = 1
sub.Text = "Blade Ball"
sub.TextColor3 = C.sub
sub.TextSize = 11
sub.Font = Enum.Font.Gotham
sub.TextXAlignment = Enum.TextXAlignment.Right
sub.ZIndex = 12
sub.Parent = header

-- Close btn
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0,24,0,24)
closeBtn.Position = UDim2.new(1,-30,0,6)
closeBtn.BackgroundColor3 = C.red
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.TextSize = 11
closeBtn.Font = Enum.Font.GothamBold
closeBtn.ZIndex = 13
closeBtn.Parent = header
mkCorner(6, closeBtn)
closeBtn.MouseButton1Click:Connect(function() main.Visible = false end)

-- Drag logic
header.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = inp.Position; startPos = main.Position
    end
end)
header.InputChanged:Connect(function(inp)
    if dragging and inp.UserInputType == Enum.UserInputType.Touch then
        local d = inp.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset+d.X, startPos.Y.Scale, startPos.Y.Offset+d.Y)
    end
end)
header.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)

-- ── Tab Bar ──────────────────────────────
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1,0,0,30)
tabBar.Position = UDim2.new(0,0,0,36)
tabBar.BackgroundColor3 = C.panel
tabBar.BorderSizePixel = 0
tabBar.ZIndex = 11
tabBar.Parent = main

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Padding = UDim.new(0,2)
tabLayout.Parent = tabBar
mkPad(3,3,4,4,tabBar)

-- ── Content Area ─────────────────────────
local content = Instance.new("Frame")
content.Size = UDim2.new(1,-8,1,-74)
content.Position = UDim2.new(0,4,0,70)
content.BackgroundTransparency = 1
content.ZIndex = 10
content.Parent = main

-- ── Credit Bar ───────────────────────────
local creditBar = Instance.new("Frame")
creditBar.Size = UDim2.new(1,0,0,22)
creditBar.Position = UDim2.new(0,0,1,-22)
creditBar.BackgroundColor3 = C.header
creditBar.BorderSizePixel = 0
creditBar.ZIndex = 11
creditBar.Parent = main
mkCorner(12, creditBar)

local creditFix = Instance.new("Frame")
creditFix.Size = UDim2.new(1,0,0,12)
creditFix.BackgroundColor3 = C.header
creditFix.BorderSizePixel = 0
creditFix.ZIndex = 11
creditFix.Parent = creditBar

-- Avatar image
local avatarImg = Instance.new("ImageLabel")
avatarImg.Size = UDim2.new(0,16,0,16)
avatarImg.Position = UDim2.new(0,6,0,3)
avatarImg.BackgroundTransparency = 1
avatarImg.Image = "https://www.roblox.com/headshot-thumbnail/image?userId="..tostring(OWNER_USERID or 0).."&width=48&height=48&format=png"
avatarImg.ZIndex = 12
avatarImg.Parent = creditBar
mkCorner(8, avatarImg)

local creditLbl = Instance.new("TextLabel")
creditLbl.Size = UDim2.new(1,-30,1,0)
creditLbl.Position = UDim2.new(0,26,0,0)
creditLbl.BackgroundTransparency = 1
creditLbl.Text = "Owner: "..OWNER_NAME.."  •  RANHUB"
creditLbl.TextColor3 = C.sub
creditLbl.TextSize = 10
creditLbl.Font = Enum.Font.Gotham
creditLbl.TextXAlignment = Enum.TextXAlignment.Left
creditLbl.ZIndex = 12
creditLbl.Parent = creditBar

-- ══════════════════════════════════════════
--  TAB SYSTEM
-- ══════════════════════════════════════════
local tabs = {}
local activeTab = nil

local function createTab(name, icon)
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1,0,1,0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 2
    page.ScrollBarImageColor3 = C.accent
    page.CanvasSize = UDim2.new(0,0,0,0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.ZIndex = 10
    page.Parent = content

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0,4)
    layout.Parent = page

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0,66,1,0)
    btn.BackgroundColor3 = C.panel
    btn.Text = icon.." "..name
    btn.TextColor3 = C.sub
    btn.TextSize = 10
    btn.Font = Enum.Font.GothamBold
    btn.ZIndex = 12
    btn.Parent = tabBar
    mkCorner(6, btn)

    local t = {page=page, btn=btn, name=name}
    table.insert(tabs, t)

    btn.MouseButton1Click:Connect(function()
        for _, tab in ipairs(tabs) do
            tab.page.Visible = false
            tab.btn.BackgroundColor3 = C.panel
            tab.btn.TextColor3 = C.sub
        end
        page.Visible = true
        btn.BackgroundColor3 = C.accent
        btn.TextColor3 = Color3.new(0,0,0)
        activeTab = t
    end)

    return page
end

-- ══════════════════════════════════════════
--  WIDGET BUILDERS
-- ══════════════════════════════════════════
local function addSection(page, lbl, order)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1,0,0,20)
    f.BackgroundTransparency = 1
    f.LayoutOrder = order or 0
    f.ZIndex = 10
    f.Parent = page
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1,0,1,0)
    t.BackgroundTransparency = 1
    t.Text = "── "..lbl.." ──"
    t.TextColor3 = C.accent
    t.TextSize = 10
    t.Font = Enum.Font.GothamBold
    t.ZIndex = 11
    t.Parent = f
    mkPad(0,0,6,0,f)
end

local function addToggle(page, label, desc, default, order, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1,0,0,38)
    row.BackgroundColor3 = C.panel
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.ZIndex = 10
    row.Parent = page
    mkCorner(8, row)
    mkPad(0,0,8,8,row)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1,-52,0,20)
    lbl.Position = UDim2.new(0,0,0,4)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = C.text
    lbl.TextSize = 12
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 11
    lbl.Parent = row

    if desc ~= "" then
        local d = Instance.new("TextLabel")
        d.Size = UDim2.new(1,-52,0,14)
        d.Position = UDim2.new(0,0,0,22)
        d.BackgroundTransparency = 1
        d.Text = desc
        d.TextColor3 = C.sub
        d.TextSize = 9
        d.Font = Enum.Font.Gotham
        d.TextXAlignment = Enum.TextXAlignment.Left
        d.ZIndex = 11
        d.Parent = row
    end

    local togBg = Instance.new("Frame")
    togBg.Size = UDim2.new(0,38,0,20)
    togBg.Position = UDim2.new(1,-46,0.5,-10)
    togBg.BackgroundColor3 = default and C.togOn or C.togOff
    togBg.BorderSizePixel = 0
    togBg.ZIndex = 11
    togBg.Parent = row
    mkCorner(10, togBg)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0,16,0,16)
    knob.Position = default and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8)
    knob.BackgroundColor3 = Color3.new(1,1,1)
    knob.BorderSizePixel = 0
    knob.ZIndex = 12
    knob.Parent = togBg
    mkCorner(8, knob)

    local state = default
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1,0,1,0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.ZIndex = 13
    btn.Parent = row

    btn.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(togBg, TweenInfo.new(0.15), {BackgroundColor3 = state and C.togOn or C.togOff}):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {Position = state and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8)}):Play()
        callback(state)
    end)
end

local function addSlider(page, label, min, max, default, suffix, order, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1,0,0,46)
    row.BackgroundColor3 = C.panel
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.ZIndex = 10
    row.Parent = page
    mkCorner(8, row)
    mkPad(0,0,8,8,row)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1,-60,0,18)
    lbl.Position = UDim2.new(0,0,0,4)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = C.text
    lbl.TextSize = 11
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 11
    lbl.Parent = row

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0,55,0,18)
    valLbl.Position = UDim2.new(1,-55,0,4)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = tostring(default).." "..suffix
    valLbl.TextColor3 = C.accent
    valLbl.TextSize = 11
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.ZIndex = 11
    valLbl.Parent = row

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1,0,0,6)
    track.Position = UDim2.new(0,0,0,30)
    track.BackgroundColor3 = C.slider
    track.BorderSizePixel = 0
    track.ZIndex = 11
    track.Parent = row
    mkCorner(3, track)

    local pct = (default - min) / (max - min)
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(pct,0,1,0)
    fill.BackgroundColor3 = C.accent
    fill.BorderSizePixel = 0
    fill.ZIndex = 12
    fill.Parent = track
    mkCorner(3, fill)

    local draggingSlider = false
    local function update(x)
        local abs = track.AbsolutePosition.X
        local w   = track.AbsoluteSize.X
        local t   = math.clamp((x - abs)/w, 0, 1)
        local val = math.floor(min + t*(max-min))
        fill.Size = UDim2.new(t,0,1,0)
        valLbl.Text = tostring(val).." "..suffix
        callback(val)
    end

    local sliderBtn = Instance.new("TextButton")
    sliderBtn.Size = UDim2.new(1,0,0,20)
    sliderBtn.Position = UDim2.new(0,0,0,24)
    sliderBtn.BackgroundTransparency = 1
    sliderBtn.Text = ""
    sliderBtn.ZIndex = 13
    sliderBtn.Parent = row

    sliderBtn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true; update(inp.Position.X)
        end
    end)
    sliderBtn.InputChanged:Connect(function(inp)
        if draggingSlider and inp.UserInputType == Enum.UserInputType.Touch then
            update(inp.Position.X)
        end
    end)
    sliderBtn.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch then draggingSlider = false end
    end)
end

-- ══════════════════════════════════════════
--  BUILD TABS
-- ══════════════════════════════════════════

-- COMBAT
local combatPage = createTab("Combat", "⚔")
addSection(combatPage, "AUTO PARRY", 1)
addToggle(combatPage, "Auto Parry", "รับลูกอัตโนมัติ", false, 2, function(v) Flags.AutoParry = v end)
addSlider(combatPage, "Parry Range", 10, 100, 30, "STD", 3, function(v) Flags.ParryRange = v end)
addToggle(combatPage, "Auto Spam", "ตีเร็วต่อเนื่อง", false, 4, function(v) Flags.AutoSpam = v end)
addSlider(combatPage, "Spam Speed", 1, 20, 5, "x10ms", 5, function(v) Flags.SpamSpeed = v/100 end)
addSection(combatPage, "KILL AURA", 6)
addToggle(combatPage, "Kill Aura", "โจมตีรอบตัว", false, 7, function(v) Flags.KillAura = v end)
addSlider(combatPage, "Aura Range", 10, 100, 25, "STD", 8, function(v) Flags.KillAuraRange = v end)

-- BALL
local ballPage = createTab("Ball", "🔴")
addSection(ballPage, "BALL OPTIONS", 1)
addToggle(ballPage, "Teleport to Ball", "เทเลพอร์ตหาบอล", false, 2, function(v) Flags.TeleportBall = v end)
addToggle(ballPage, "Ball ESP", "ไฮไลต์บอลสีทอง", false, 3, function(v)
    Flags.BallESP = v
    if not v then for _,o in ipairs(workspace:GetDescendants()) do if o.Name=="RANHUB_BallHL" then o:Destroy() end end end
end)

-- VISUALS
local visualPage = createTab("ESP", "👁")
addSection(visualPage, "VISUALS", 1)
addToggle(visualPage, "Chams", "เห็นผ่านกำแพง", false, 2, function(v)
    Flags.Chams = v
    if not v then
        for _,plr in ipairs(Players:GetPlayers()) do
            if plr~=lp and plr.Character then
                for _,p in ipairs(plr.Character:GetDescendants()) do
                    if p:IsA("BasePart") then local h=p:FindFirstChild("RANHUB_Cham"); if h then h:Destroy() end end
                end
            end
        end
    end
end)
addToggle(visualPage, "Fullbright", "สว่างทั้งแมพ", false, 3, function(v)
    local L = game:GetService("Lighting")
    if v then L.Brightness=2;L.ClockTime=14;L.FogEnd=100000;L.GlobalShadows=false
    else L.Brightness=1;L.ClockTime=14;L.FogEnd=10000;L.GlobalShadows=true end
end)

-- MOVE
local movePage = createTab("Move", "🏃")
addSection(movePage, "MOVEMENT", 1)
addToggle(movePage, "Infinite Jump", "กระโดดในอากาศ", false, 2, function(v) Flags.InfJump = v end)
addSlider(movePage, "WalkSpeed", 16, 200, 16, "SPD", 3, function(v)
    Flags.WalkSpeed = v
    local c=lp.Character; if c then local h=c:FindFirstChildOfClass("Humanoid"); if h then h.WalkSpeed=v end end
end)
addSlider(movePage, "JumpPower", 50, 300, 100, "PWR", 4, function(v)
    Flags.JumpPower = v
    local c=lp.Character; if c then local h=c:FindFirstChildOfClass("Humanoid"); if h then h.JumpPower=v end end
end)

-- activate first tab
tabs[1].btn.MouseButton1Click:Fire()

-- ══════════════════════════════════════════
--  TOGGLE BUTTON (ลากได้)
-- ══════════════════════════════════════════
local togBtn = Instance.new("TextButton")
togBtn.Size = UDim2.new(0,56,0,56)
togBtn.Position = UDim2.new(0,10,0.5,-28)
togBtn.BackgroundColor3 = C.bg
togBtn.Text = "RAN\nHUB"
togBtn.TextColor3 = C.accent
togBtn.TextSize = 11
togBtn.Font = Enum.Font.GothamBold
togBtn.ZIndex = 999
togBtn.Parent = gui
mkCorner(12, togBtn)
mkStroke(C.accent, 1.5, togBtn)

local tDrag, tStart, tPos = false, nil, nil
togBtn.InputBegan:Connect(function(inp)
    if inp.UserInputType==Enum.UserInputType.Touch then tDrag=true;tStart=inp.Position;tPos=togBtn.Position end
end)
togBtn.InputChanged:Connect(function(inp)
    if tDrag and inp.UserInputType==Enum.UserInputType.Touch then
        local d=inp.Position-tStart
        togBtn.Position=UDim2.new(tPos.X.Scale,tPos.X.Offset+d.X,tPos.Y.Scale,tPos.Y.Offset+d.Y)
    end
end)
togBtn.InputEnded:Connect(function(inp)
    if inp.UserInputType==Enum.UserInputType.Touch then tDrag=false end
end)
togBtn.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
    togBtn.TextColor3 = main.Visible and C.accent or C.sub
end)

-- ══════════════════════════════════════════
--  LOGIC HELPERS
-- ══════════════════════════════════════════
local function getBall()
    for _,v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and v.Name:lower():find("ball") then return v end
    end
end

local function fireParry()
    pcall(function() ParryRE:FireServer() end)
    pcall(function() BlockRE:FireServer() end)
end

UserInputService.JumpRequest:Connect(function()
    if Flags.InfJump then
        local c=lp.Character; if c then local h=c:FindFirstChildOfClass("Humanoid"); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end
    end
end)

-- ══════════════════════════════════════════
--  MAIN LOOP
-- ══════════════════════════════════════════
local lastSpam = 0
RunService.Heartbeat:Connect(function()
    local now  = tick()
    local ball = getBall()
    local char = lp.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")

    if Flags.AutoParry and ball and root then
        if (ball.Position-root.Position).Magnitude <= Flags.ParryRange then fireParry() end
    end
    if Flags.AutoSpam and (now-lastSpam) >= Flags.SpamSpeed then lastSpam=now; fireParry() end
    if Flags.TeleportBall and ball and root then root.CFrame=CFrame.new(ball.Position+Vector3.new(0,4,0)) end
    if Flags.KillAura and root then
        for _,plr in ipairs(Players:GetPlayers()) do
            if plr~=lp and plr.Character then
                local pr=plr.Character:FindFirstChild("HumanoidRootPart")
                if pr and (pr.Position-root.Position).Magnitude<=Flags.KillAuraRange then fireParry() end
            end
        end
    end
    if Flags.Chams then
        for _,plr in ipairs(Players:GetPlayers()) do
            if plr~=lp and plr.Character then
                for _,part in ipairs(plr.Character:GetDescendants()) do
                    if part:IsA("BasePart") and not part:FindFirstChild("RANHUB_Cham") then
                        local hl=Instance.new("SelectionBox")
                        hl.Name="RANHUB_Cham"; hl.Color3=Color3.fromRGB(255,50,50)
                        hl.LineThickness=0.05; hl.Adornee=part; hl.Parent=part
                    end
                end
            end
        end
    end
    if Flags.BallESP and ball and not ball:FindFirstChild("RANHUB_BallHL") then
        local s=Instance.new("SelectionBox")
        s.Name="RANHUB_BallHL"; s.Color3=Color3.fromRGB(255,200,0)
        s.LineThickness=0.08; s.Adornee=ball; s.Parent=ball
    end
end)

lp.CharacterAdded:Connect(function(char)
    char:WaitForChild("Humanoid").WalkSpeed = Flags.WalkSpeed
    char:WaitForChild("Humanoid").JumpPower = Flags.JumpPower
end)

-- Notify
local notif = Instance.new("Frame")
notif.Size = UDim2.new(0,220,0,44)
notif.Position = UDim2.new(0.5,-110,0,10)
notif.BackgroundColor3 = C.bg
notif.BorderSizePixel = 0
notif.ZIndex = 999
notif.Parent = gui
mkCorner(10, notif)
mkStroke(C.accent, 1, notif)

local notifTxt = Instance.new("TextLabel")
notifTxt.Size = UDim2.new(1,0,1,0)
notifTxt.BackgroundTransparency = 1
notifTxt.Text = "✓  RANHUB Loaded  |  Owner: "..OWNER_NAME
notifTxt.TextColor3 = C.accent
notifTxt.TextSize = 11
notifTxt.Font = Enum.Font.GothamBold
notifTxt.ZIndex = 1000
notifTxt.Parent = notif

task.delay(3, function()
    TweenService:Create(notif, TweenInfo.new(0.5), {BackgroundTransparency=1}):Play()
    TweenService:Create(notifTxt, TweenInfo.new(0.5), {TextTransparency=1}):Play()
    task.delay(0.6, function() notif:Destroy() end)
end)
