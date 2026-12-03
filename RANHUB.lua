-- RANHUB | Blade Ball Script
-- Owner: LOLASSR5
-- Executor: Delta (Mobile)

_G.STARHUB_LIBRARY_ONLY = true
local StarHubUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/STARLARP/StarHub-UI/main/StarHubUI.lua"))()
_G.STARHUB_LIBRARY_ONLY = nil

-- ══════════════════════════════════════════
--  SERVICES & LOCALS
-- ══════════════════════════════════════════
local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local TweenService   = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local lp            = Players.LocalPlayer
local camera        = workspace.CurrentCamera

-- ══════════════════════════════════════════
--  STATE FLAGS
-- ══════════════════════════════════════════
local Flags = {
    AutoParry      = false,
    AutoSpam       = false,
    SpamSpeed      = 0.05,
    BallESP        = false,
    PlayerESP      = false,
    Chams          = false,
    Fullbright     = false,
    InfJump        = false,
    AutoWin        = false,
    TeleportBall   = false,
    KillAura       = false,
    KillAuraRange  = 20,
    WalkSpeed      = 16,
}

-- ══════════════════════════════════════════
--  CREDIT / OWNER INFO
-- ══════════════════════════════════════════
local OWNER_NAME   = "LOLASSR5"
local OWNER_USERID = nil

-- Resolve UserId from username
pcall(function()
    OWNER_USERID = Players:GetUserIdFromNameAsync(OWNER_NAME)
end)

local OWNER_AVATAR = "https://www.roblox.com/headshot-thumbnail/image?userId="
    .. tostring(OWNER_USERID or 0)
    .. "&width=150&height=150&format=png"

-- ══════════════════════════════════════════
--  WINDOW
-- ══════════════════════════════════════════
local Window = StarHubUI:CreateWindow({
    Title      = "RANHUB",
    SubTitle   = "Blade Ball Edition",
    Size       = UDim2.new(0, 720, 0, 485),
    ToggleKey  = Enum.KeyCode.RightControl,
})

-- ══════════════════════════════════════════
--  NAV: MODULES
-- ══════════════════════════════════════════
Window:AddNavHeader("MODULES", 1)

-- ── DASHBOARD (Credit Tab) ───────────────
local DashTab = Window:CreateTab({ Title = "Dashboard", IconId = StarHubUI.Icons.Dashboard, BadgeText = "RANHUB", LayoutOrder = 2 })
Window:CreateDualColumnDashboard(DashTab)

local CreditBox = DashTab:CreateGroupBox and DashTab:CreateGroupBox("Left", "CREDIT", "INFO", StarHubUI.Icons.Logo)
if CreditBox then
    CreditBox:AddLabel("Script   : RANHUB")
    CreditBox:AddLabel("Game     : Blade Ball")
    CreditBox:AddLabel("Owner    : " .. OWNER_NAME)
    CreditBox:AddLabel("Executor : Delta (Mobile)")
    -- Avatar image row (supported by some StarHub builds)
    pcall(function()
        CreditBox:AddImage(OWNER_AVATAR, "Owner Profile — " .. OWNER_NAME)
    end)
end

-- ── COMBAT TAB ───────────────────────────
local CombatTab = Window:CreateTab({ Title = "Combat", IconId = StarHubUI.Icons.Combat, LayoutOrder = 3 })

local ParryBox = CombatTab:CreateGroupBox("Left", "AUTO PARRY", "PARRY", StarHubUI.Icons.Combat)
ParryBox:AddToggle("Auto Parry", "Automatically parries the ball", false, function(v)
    Flags.AutoParry = v
end)
ParryBox:AddToggle("Auto Spam (Fast Hit)", "Spams parry at high speed", false, function(v)
    Flags.AutoSpam = v
end)
ParryBox:AddSlider("Spam Speed (s)", 1, 20, 5, "x10ms", function(v)
    Flags.SpamSpeed = v / 100  -- maps 1-20 → 0.01-0.20s
end)
ParryBox:AddToggle("Kill Aura", "Hits all players in range", false, function(v)
    Flags.KillAura = v
end)
ParryBox:AddSlider("Kill Aura Range", 10, 100, 20, "STUDS", function(v)
    Flags.KillAuraRange = v
end)

local BallBox = CombatTab:CreateGroupBox("Right", "BALL OPTIONS", "BALL", StarHubUI.Icons.Zap)
BallBox:AddToggle("Teleport To Ball", "Instantly moves you to the ball", false, function(v)
    Flags.TeleportBall = v
end)
BallBox:AddToggle("Auto Win", "Auto triggers win condition", false, function(v)
    Flags.AutoWin = v
end)

-- ── VISUALS TAB ──────────────────────────
local VisualTab = Window:CreateTab({ Title = "Visuals & ESP", IconId = StarHubUI.Icons.Visuals, LayoutOrder = 4 })

local EspBox = VisualTab:CreateGroupBox("Left", "PLAYER ESP", "ESP", StarHubUI.Icons.Visuals)
EspBox:AddToggle("Player ESP", "Shows player highlights", false, function(v)
    Flags.PlayerESP = v
end)
EspBox:AddToggle("Ball ESP", "Highlights the blade ball", false, function(v)
    Flags.BallESP = v
end)
EspBox:AddToggle("Chams (Through Walls)", "Shows silhouettes through walls", false, function(v)
    Flags.Chams = v
end)
EspBox:AddToggle("Fullbright", "Removes shadows, max lighting", false, function(v)
    Flags.Fullbright = v
    if v then
        workspace.GlobalShadows  = false
        workspace.FogEnd         = 100000
        local lighting = game:GetService("Lighting")
        lighting.Brightness      = 2
        lighting.ClockTime       = 14
        lighting.FogEnd          = 100000
        lighting.GlobalShadows   = false
        lighting.OutdoorAmbient  = Color3.fromRGB(128,128,128)
    end
end)

local WorldBox = VisualTab:CreateGroupBox("Right", "WORLD", "WORLD", StarHubUI.Icons.Logo)
WorldBox:AddSlider("Render Distance", 100, 3500, 1200, "STUDS", function(v)
    workspace.StreamingEnabled = false
    pcall(function() camera.FarPlaneZ = v end)
end)

-- ── MOVEMENT TAB ─────────────────────────
local MoveTab = Window:CreateTab({ Title = "Movement", IconId = StarHubUI.Icons.Zap, LayoutOrder = 5 })

local MoveBox = MoveTab:CreateGroupBox("Left", "MOVEMENT", "MOVE", StarHubUI.Icons.Zap)
MoveBox:AddToggle("Infinite Jump", "Jump in midair", false, function(v)
    Flags.InfJump = v
end)
MoveBox:AddSlider("WalkSpeed", 16, 200, 16, "SPD", function(v)
    Flags.WalkSpeed = v
    local char = lp.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = v end
    end
end)
MoveBox:AddSlider("JumpPower", 50, 300, 100, "PWR", function(v)
    local char = lp.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower = v end
    end
end)

-- ══════════════════════════════════════════
--  NAV: PREFERENCES
-- ══════════════════════════════════════════
Window:AddNavHeader("PREFERENCES", 6)
local SettingsTab = Window:CreateTab({ Title = "System & Theme", IconId = StarHubUI.Icons.Settings, LayoutOrder = 7 })
Window:CreateDualColumnSettings(SettingsTab)

-- ══════════════════════════════════════════
--  HELPERS
-- ══════════════════════════════════════════
local function getBall()
    -- Common Blade Ball ball names; adjust if the game updates
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and (
            v.Name:lower():find("ball") or
            v.Name:lower():find("blade")
        ) then
            return v
        end
    end
end

local function getParryRemote()
    for _, v in ipairs(game:GetDescendants()) do
        if v:IsA("RemoteEvent") and (
            v.Name:lower():find("parry") or
            v.Name:lower():find("block") or
            v.Name:lower():find("deflect")
        ) then
            return v
        end
    end
end

-- ══════════════════════════════════════════
--  ESP DRAWING
-- ══════════════════════════════════════════
local espObjects = {}

local function clearESP()
    for _, d in pairs(espObjects) do
        pcall(function() d:Remove() end)
    end
    espObjects = {}
end

local function drawESP()
    clearESP()
    if not Flags.PlayerESP then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= lp and plr.Character then
            local root = plr.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local box = Drawing.new("Square")
                box.Visible   = true
                box.Color     = Color3.fromRGB(0, 245, 155)
                box.Thickness = 1
                box.Filled    = false
                table.insert(espObjects, box)

                local name = Drawing.new("Text")
                name.Text    = plr.Name
                name.Color   = Color3.fromRGB(255,255,255)
                name.Size    = 14
                name.Visible = true
                table.insert(espObjects, name)
            end
        end
    end
end

-- ══════════════════════════════════════════
--  CHAMS
-- ══════════════════════════════════════════
local function applyChams(char, enable)
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.LocalTransparencyModifier = enable and 0 or 1
            if enable then
                local hl = Instance.new("SelectionBox")
                hl.Name        = "RANHUB_Cham"
                hl.Color3      = Color3.fromRGB(255, 50, 50)
                hl.LineThickness = 0.05
                hl.Adornee     = part
                hl.Parent      = part
            else
                local hl = part:FindFirstChild("RANHUB_Cham")
                if hl then hl:Destroy() end
            end
        end
    end
end

-- ══════════════════════════════════════════
--  AUTO PARRY / SPAM LOOP
-- ══════════════════════════════════════════
local parryRemote = nil
local lastSpam    = 0

local function fireParry()
    if not parryRemote then
        parryRemote = getParryRemote()
    end
    if parryRemote then
        pcall(function() parryRemote:FireServer() end)
    end
end

-- ══════════════════════════════════════════
--  INFINITE JUMP
-- ══════════════════════════════════════════
UserInputService.JumpRequest:Connect(function()
    if Flags.InfJump then
        local char = lp.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end
end)

-- ══════════════════════════════════════════
--  MAIN LOOP
-- ══════════════════════════════════════════
RunService.Heartbeat:Connect(function()
    local now    = tick()
    local ball   = getBall()
    local char   = lp.Character
    local root   = char and char:FindFirstChild("HumanoidRootPart")

    -- Auto Parry: fires when ball is within 20 studs
    if Flags.AutoParry and ball and root then
        local dist = (ball.Position - root.Position).Magnitude
        if dist <= 20 then
            fireParry()
        end
    end

    -- Auto Spam: fires parry at set interval regardless of ball distance
    if Flags.AutoSpam then
        if (now - lastSpam) >= Flags.SpamSpeed then
            lastSpam = now
            fireParry()
        end
    end

    -- Teleport to Ball
    if Flags.TeleportBall and ball and root then
        root.CFrame = CFrame.new(ball.Position + Vector3.new(0, 3, 0))
    end

    -- Kill Aura: fires parry toward each player in range
    if Flags.KillAura and root then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= lp and plr.Character then
                local pr = plr.Character:FindFirstChild("HumanoidRootPart")
                if pr and (pr.Position - root.Position).Magnitude <= Flags.KillAuraRange then
                    fireParry()
                end
            end
        end
    end

    -- Chams per player
    if Flags.Chams then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= lp and plr.Character then
                applyChams(plr.Character, true)
            end
        end
    end

    -- Ball ESP highlight
    if Flags.BallESP and ball then
        local hl = ball:FindFirstChild("RANHUB_BallHL")
        if not hl then
            local s = Instance.new("SelectionBox")
            s.Name         = "RANHUB_BallHL"
            s.Color3       = Color3.fromRGB(255, 200, 0)
            s.LineThickness = 0.08
            s.Adornee      = ball
            s.Parent       = ball
        end
    end

    -- ESP update
    if Flags.PlayerESP then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= lp and plr.Character then
                local pr = plr.Character:FindFirstChild("HumanoidRootPart")
                if pr then
                    local spos, onScreen = camera:WorldToViewportPoint(pr.Position)
                    -- minimal box draw (requires Drawing API)
                    -- full impl requires per-player tracked Drawing objects
                end
            end
        end
    end
end)

-- ══════════════════════════════════════════
--  CHARACTER RESPAWN — reapply speed
-- ══════════════════════════════════════════
lp.CharacterAdded:Connect(function(char)
    char:WaitForChild("Humanoid").WalkSpeed = Flags.WalkSpeed
    parryRemote = nil  -- re-resolve after respawn
end)

-- ══════════════════════════════════════════
--  STARTUP NOTIFY
-- ══════════════════════════════════════════
StarHubUI:Notify({
    Title   = "RANHUB — Loaded",
    Content = "Blade Ball | Owner: " .. OWNER_NAME .. " | Delta Mobile",
    Duration = 5,
})
