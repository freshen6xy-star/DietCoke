-- DietCoke Hub | Final No-Admin Build (JAMUN-Style Layout + Full Client Features)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local DISCORD_INVITE = "https://discord.gg/AJkXtHgY9v"
local BRAND = "DietCoke"
local VERSION = "v3.0"

-- Safe GUI Parent
local GuiParent = (pcall(function() return CoreGui.Name end) and CoreGui) or LocalPlayer:WaitForChild("PlayerGui")
if GuiParent:FindFirstChild("DietCoke_Final") then
    GuiParent:FindFirstChild("DietCoke_Final"):Destroy()
end

-- Themes (Monochrome default + JAMUN-style presets)
local Themes = {
    Monochrome = {Bg = Color3.fromRGB(12,12,14), Bar = Color3.fromRGB(18,18,22), Card = Color3.fromRGB(25,25,30), Accent = Color3.fromRGB(240,240,246), Text = Color3.fromRGB(246,246,250), Muted = Color3.fromRGB(145,145,158), Border = Color3.fromRGB(52,52,60)},
    Obsidian   = {Bg = Color3.fromRGB(8,9,12),   Bar = Color3.fromRGB(13,15,20), Card = Color3.fromRGB(19,22,29), Accent = Color3.fromRGB(185,200,225), Text = Color3.fromRGB(238,242,248), Muted = Color3.fromRGB(125,135,155), Border = Color3.fromRGB(40,46,60)},
    Midnight   = {Bg = Color3.fromRGB(9,12,20),  Bar = Color3.fromRGB(14,19,32), Card = Color3.fromRGB(20,27,44), Accent = Color3.fromRGB(120,165,255), Text = Color3.fromRGB(238,244,255), Muted = Color3.fromRGB(130,145,180), Border = Color3.fromRGB(44,58,92)},
    Sakura     = {Bg = Color3.fromRGB(20,12,17), Bar = Color3.fromRGB(28,17,24), Card = Color3.fromRGB(38,24,33), Accent = Color3.fromRGB(255,155,200), Text = Color3.fromRGB(255,242,248), Muted = Color3.fromRGB(185,135,158), Border = Color3.fromRGB(78,45,64)},
    Neon       = {Bg = Color3.fromRGB(10,12,16), Bar = Color3.fromRGB(14,18,24), Card = Color3.fromRGB(20,26,34), Accent = Color3.fromRGB(80,255,190),  Text = Color3.fromRGB(236,255,248), Muted = Color3.fromRGB(125,175,155), Border = Color3.fromRGB(38,85,68)},
    Crimson    = {Bg = Color3.fromRGB(18,10,12), Bar = Color3.fromRGB(26,14,17), Card = Color3.fromRGB(36,20,24), Accent = Color3.fromRGB(255,85,105),  Text = Color3.fromRGB(255,240,242), Muted = Color3.fromRGB(180,125,132), Border = Color3.fromRGB(82,38,46)},
    Ice        = {Bg = Color3.fromRGB(12,16,22), Bar = Color3.fromRGB(18,24,32), Card = Color3.fromRGB(24,33,44), Accent = Color3.fromRGB(150,220,255), Text = Color3.fromRGB(240,249,255), Muted = Color3.fromRGB(135,165,185), Border = Color3.fromRGB(48,72,92)},
}
local CurrentTheme = Themes.Monochrome

-- State
local State = {
    Prefix = ";",
    TargetName = "",
    SavedTargets = {},
    AlignMode = nil,
    AlignOffset = Vector3.new(0, 0, -3.2),
    AlignSpeed = 0,
    CopySync = false,
    CopyDirection = "Right",
    CopyDistance = 3.5,
    OrbitTarget = nil,
    OrbitRadius = 6,
    OrbitSpeed = 3,
    FollowTarget = nil,
    SpinSpeed = 0,
    Noclip = false,
    Fly = false,
    FlySpeed = 60,
    AntiAFK = true,
    AntiSit = false,
    SpamRunning = false,
    SpamText = "DietCoke on top",
    SpamDelay = 2.5,
    NearMode = "Orbit",
    FlingActive = false,
    FlingPower = 9000,
    ShaderMode = "Off",
}

-- Helpers
local function notify(msg)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {Title = BRAND, Text = msg, Duration = 2.2})
    end)
end

local function getRoot(plr)
    local c = plr and plr.Character
    return c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
end

local function findPlayer(q)
    if not q or q == "" then return nil end
    q = q:lower()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and (p.Name:lower():sub(1, #q) == q or p.DisplayName:lower():sub(1, #q) == q) then
            return p
        end
    end
end

local function getNearestPlayer()
    local root = getRoot(LocalPlayer)
    if not root then return nil end
    local best, dist = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local pr = getRoot(p)
            if pr then
                local d = (pr.Position - root.Position).Magnitude
                if d < dist then dist = d; best = p end
            end
        end
    end
    return best
end

local function copyText(txt, label)
    if setclipboard then
        setclipboard(txt)
        notify((label or "Text") .. " copied!")
    else
        notify(txt)
    end
end

local function sendChatMessage(msg)
    if not msg or msg == "" then return end
    local ok = pcall(function()
        local channels = TextChatService:FindFirstChild("TextChannels")
        local rbx = channels and channels:FindFirstChild("RBXGeneral")
        if rbx then rbx:SendAsync(msg) end
    end)
    if not ok then
        pcall(function()
            local sys = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
            local say = sys and sys:FindFirstChild("SayMessageRequest")
            if say then say:FireServer(msg, "All") end
        end)
    end
end

local function applyShader(mode)
    State.ShaderMode = mode
    local old = Lighting:FindFirstChild("DC_Color")
    if old then old:Destroy() end
    local oldBloom = Lighting:FindFirstChild("DC_Bloom")
    if oldBloom then oldBloom:Destroy() end
    if mode == "Off" then
        Lighting.Brightness = 2
        Lighting.EnvironmentDiffuseScale = 1
        Lighting.EnvironmentSpecularScale = 1
        return
    end
    local cc = Instance.new("ColorCorrectionEffect")
    cc.Name = "DC_Color"
    local bl = Instance.new("BloomEffect")
    bl.Name = "DC_Bloom"
    if mode == "Realistic" then
        cc.Contrast = 0.12; cc.Saturation = 0.1; bl.Intensity = 0.35; bl.Size = 18
        Lighting.Brightness = 2.4
    elseif mode == "Cinematic" then
        cc.Contrast = 0.22; cc.Saturation = -0.15; cc.TintColor = Color3.fromRGB(238, 240, 250)
        bl.Intensity = 0.45; bl.Size = 24
        Lighting.Brightness = 2.1
    elseif mode == "Super" then
        cc.Contrast = 0.25; cc.Saturation = 0.28; bl.Intensity = 0.6; bl.Size = 28
        Lighting.Brightness = 2.7
    end
    cc.Parent = Lighting; bl.Parent = Lighting
    notify("Shader: " .. mode)
end

-- Command Registry (No Admin Commands)
local Commands, CommandDocs = {}, {}
local function regCmd(syntax, desc, fn)
    local key = syntax:match("^;([%w_]+)")
    if key then
        Commands[key:lower()] = fn
        table.insert(CommandDocs, {Syntax = syntax, Desc = desc})
    end
end

regCmd(";tp <t>", "Teleport to player", function(a)
    local t = findPlayer(a[1] or State.TargetName)
    local r, tr = getRoot(LocalPlayer), t and getRoot(t)
    if r and tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, -3.5); notify("TP -> " .. t.Name) end
end)
regCmd(";ws <n>", "Set WalkSpeed", function(a)
    local _, h = getRoot(LocalPlayer)
    if h and tonumber(a[1]) then h.WalkSpeed = tonumber(a[1]) end
end)
regCmd(";jp <n>", "Set JumpPower", function(a)
    local _, h = getRoot(LocalPlayer)
    if h and tonumber(a[1]) then h.UseJumpPower = true; h.JumpPower = tonumber(a[1]) end
end)
regCmd(";hh <n>", "Set HipHeight", function(a)
    local _, h = getRoot(LocalPlayer)
    if h and tonumber(a[1]) then h.HipHeight = tonumber(a[1]) end
end)
regCmd(";gravity <n>", "Set workspace gravity", function(a)
    if tonumber(a[1]) then workspace.Gravity = tonumber(a[1]) end
end)
regCmd(";fly / ;unfly", "Toggle Fly", function(a)
    State.Fly = (a[0] ~= "unfly") and not State.Fly or false
    notify("Fly: " .. (State.Fly and "ON" or "OFF"))
end)
regCmd(";noclip / ;clip", "Toggle Noclip", function(a)
    State.Noclip = (a[0] ~= "clip") and not State.Noclip or false
    notify("Noclip: " .. (State.Noclip and "ON" or "OFF"))
end)
regCmd(";spin <spd>", "Spin character", function(a)
    State.SpinSpeed = tonumber(a[1]) or 12
end)
regCmd(";orbit <t> [rad]", "Orbit around player", function(a)
    if not a[1] then State.OrbitTarget = nil; return end
    State.OrbitTarget = findPlayer(a[1]) or getNearestPlayer()
    if tonumber(a[2]) then State.OrbitRadius = tonumber(a[2]) end
end)
regCmd(";unorbit", "Stop orbit", function() State.OrbitTarget = nil end)
regCmd(";follow <t>", "Follow player", function(a)
    State.FollowTarget = a[1] and findPlayer(a[1]) or getNearestPlayer()
end)
regCmd(";unfollow", "Stop follow", function() State.FollowTarget = nil end)
regCmd(";facebang <t>", "Front align pulse (client)", function(a)
    local t = findPlayer(a[1] or State.TargetName) or getNearestPlayer()
    if t then State.AlignMode = "Face"; State.FollowTarget = t; State.AlignOffset = Vector3.new(0, 0, -2.1) end
end)
regCmd(";backshots <t>", "Back align pulse (client)", function(a)
    local t = findPlayer(a[1] or State.TargetName) or getNearestPlayer()
    if t then State.AlignMode = "Back"; State.FollowTarget = t; State.AlignOffset = Vector3.new(0, 0, 2.1) end
end)
regCmd(";backpack <t>", "Backpack align (client)", function(a)
    local t = findPlayer(a[1] or State.TargetName) or getNearestPlayer()
    if t then State.AlignMode = "Static"; State.FollowTarget = t; State.AlignOffset = Vector3.new(0, 1.3, 1.6) end
end)
regCmd(";unweld", "Stop align / orbit / follow", function()
    State.AlignMode = nil; State.FollowTarget = nil; State.OrbitTarget = nil; State.CopySync = false
end)
regCmd(";blur <n>", "Camera blur", function(a)
    local b = Lighting:FindFirstChild("DCBlur") or Instance.new("BlurEffect")
    b.Name = "DCBlur"; b.Size = tonumber(a[1]) or 16; b.Parent = Lighting
end)
regCmd(";unblur", "Remove blur", function()
    local b = Lighting:FindFirstChild("DCBlur"); if b then b:Destroy() end
end)
regCmd(";say <msg>", "Send chat message", function(a)
    sendChatMessage(table.concat(a, " "))
end)
regCmd(";rejoin", "Rejoin current server", function()
    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end)
regCmd(";hop", "Server hop", function()
    pcall(function()
        local res = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
        for _, s in ipairs(res.data or {}) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
                return
            end
        end
    end)
end)
regCmd(";stopall", "Reset all active effects", function()
    State.Noclip, State.Fly, State.SpinSpeed, State.FlingActive = false, false, 0, false
    State.OrbitTarget, State.FollowTarget, State.CopySync, State.AlignMode = nil, nil, false, nil
    State.SpamRunning = false
    workspace.Gravity = 196.2
    local _, h = getRoot(LocalPlayer)
    if h then h.WalkSpeed = 16; h.JumpPower = 50; h.HipHeight = 0 end
    local b = Lighting:FindFirstChild("DCBlur"); if b then b:Destroy() end
    applyShader("Off")
    notify("All effects reset")
end)

local function runCmd(raw)
    local s = raw:gsub("^%s+", "")
    if s == "" then return end
    if s:sub(1, #State.Prefix) == State.Prefix then s = s:sub(#State.Prefix + 1) end
    local parts = string.split(s, " ")
    local name = (parts[1] or ""):lower()
    table.remove(parts, 1)
    parts[0] = name
    local fn = Commands[name]
    if fn then task.spawn(fn, parts) else notify("Unknown cmd: " .. name) end
end

-- Anti-AFK
LocalPlayer.Idled:Connect(function()
    if State.AntiAFK then
        pcall(function()
            local vu = game:GetService("VirtualUser")
            vu:CaptureController(); vu:ClickButton2(Vector2.new())
        end)
    end
end)

-- UI Helpers
local Gui = Instance.new("ScreenGui")
Gui.Name = "DietCoke_Final"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = GuiParent

local function corner(o, r) local c = Instance.new("UICorner", o); c.CornerRadius = UDim.new(0, r); return c end
local function stroke(o, col) local s = Instance.new("UIStroke", o); s.Color = col or CurrentTheme.Border; s.Thickness = 1; return s end

-- Floating NEAR Pill
local NearPill = Instance.new("TextButton")
NearPill.Size = UDim2.new(0, 152, 0, 32)
NearPill.Position = UDim2.new(1, -170, 0.5, -16)
NearPill.BackgroundColor3 = CurrentTheme.Bar
NearPill.Font = Enum.Font.GothamBold
NearPill.TextSize = 11
NearPill.TextColor3 = CurrentTheme.Text
NearPill.Text = "NEAR  •  " .. State.NearMode
NearPill.Active = true; NearPill.Draggable = true
NearPill.Parent = Gui
corner(NearPill, 8); local nearStroke = stroke(NearPill)
NearPill.MouseButton1Click:Connect(function()
    local best = getNearestPlayer()
    if not best then notify("No nearby player"); return end
    State.TargetName = best.Name
    if State.NearMode == "Orbit" then
        State.OrbitTarget = (State.OrbitTarget == best) and nil or best
        notify((State.OrbitTarget and "Orbiting " or "Stopped ") .. best.Name)
    elseif State.NearMode == "Face" then
        State.AlignMode = "Face"; State.FollowTarget = best; State.AlignOffset = Vector3.new(0, 0, -2.1)
        notify("Face Align -> " .. best.Name)
    else
        State.AlignMode = "Back"; State.FollowTarget = best; State.AlignOffset = Vector3.new(0, 0, 2.1)
        notify("Back Align -> " .. best.Name)
    end
end)

-- Main Window
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 640, 0, 410)
Main.Position = UDim2.new(0.5, -320, 0.5, -205)
Main.BackgroundColor3 = CurrentTheme.Bg
Main.BorderSizePixel = 0
Main.Active = true; Main.Draggable = true
Main.Parent = Gui
corner(Main, 12); local mainStroke = stroke(Main)

-- Header Bar
local Top = Instance.new("Frame")
Top.Size = UDim2.new(1, 0, 0, 44)
Top.BackgroundColor3 = CurrentTheme.Bar
Top.BorderSizePixel = 0
Top.Parent = Main
corner(Top, 12)

local BrandLbl = Instance.new("TextLabel")
BrandLbl.Size = UDim2.new(0, 120, 1, 0); BrandLbl.Position = UDim2.new(0, 12, 0, 0)
BrandLbl.BackgroundTransparency = 1; BrandLbl.Font = Enum.Font.GothamBold; BrandLbl.TextSize = 13
BrandLbl.TextXAlignment = Enum.TextXAlignment.Left; BrandLbl.TextColor3 = CurrentTheme.Text
BrandLbl.Text = BRAND .. "  " .. VERSION; BrandLbl.Parent = Top

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -210, 1, -10); TabBar.Position = UDim2.new(0, 126, 0, 5)
TabBar.BackgroundTransparency = 1; TabBar.Parent = Top
local tabLayout = Instance.new("UIListLayout", TabBar)
tabLayout.FillDirection = Enum.FillDirection.Horizontal; tabLayout.Padding = UDim.new(0, 4)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28); MinBtn.Position = UDim2.new(1, -66, 0.5, -14)
MinBtn.BackgroundColor3 = CurrentTheme.Card; MinBtn.Font = Enum.Font.GothamBold; MinBtn.TextColor3 = CurrentTheme.Text; MinBtn.Text = "-"
MinBtn.Parent = Top; corner(MinBtn, 7)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28); CloseBtn.Position = UDim2.new(1, -34, 0.5, -14)
CloseBtn.BackgroundColor3 = CurrentTheme.Card; CloseBtn.Font = Enum.Font.GothamBold; CloseBtn.TextColor3 = CurrentTheme.Text; CloseBtn.Text = "×"
CloseBtn.Parent = Top; corner(CloseBtn, 7)

-- Sub-Tab Strip
local SubBar = Instance.new("Frame")
SubBar.Size = UDim2.new(1, -16, 0, 32); SubBar.Position = UDim2.new(0, 8, 0, 50)
SubBar.BackgroundColor3 = CurrentTheme.Bar; SubBar.Parent = Main
corner(SubBar, 8); local subStroke = stroke(SubBar)
local subLayout = Instance.new("UIListLayout", SubBar)
subLayout.FillDirection = Enum.FillDirection.Horizontal; subLayout.Padding = UDim.new(0, 6)
local subPad = Instance.new("UIPadding", SubBar); subPad.PaddingLeft = UDim.new(0, 6); subPad.PaddingTop = UDim.new(0, 4)

-- Body Area
local Body = Instance.new("ScrollingFrame")
Body.Size = UDim2.new(1, -16, 1, -138); Body.Position = UDim2.new(0, 8, 0, 88)
Body.BackgroundTransparency = 1; Body.ScrollBarThickness = 4
Body.AutomaticCanvasSize = Enum.AutomaticSize.Y; Body.CanvasSize = UDim2.new(0,0,0,0)
Body.Parent = Main
local bodyLayout = Instance.new("UIListLayout", Body); bodyLayout.Padding = UDim.new(0, 8)

-- Bottom Command Bar
local CmdBar = Instance.new("Frame")
CmdBar.Size = UDim2.new(1, -16, 0, 38); CmdBar.Position = UDim2.new(0, 8, 1, -44)
CmdBar.BackgroundColor3 = CurrentTheme.Bar; CmdBar.Parent = Main
corner(CmdBar, 8); local cmdStroke = stroke(CmdBar)

local CmdBox = Instance.new("TextBox")
CmdBox.Size = UDim2.new(1, -86, 1, -8); CmdBox.Position = UDim2.new(0, 6, 0, 4)
CmdBox.BackgroundColor3 = CurrentTheme.Card; CmdBox.PlaceholderText = "Run command (;ws 32, ;orbit name, ;facebang, ;stopall)"
CmdBox.PlaceholderColor3 = CurrentTheme.Muted; CmdBox.Text = ""; CmdBox.ClearTextOnFocus = true
CmdBox.Font = Enum.Font.Gotham; CmdBox.TextSize = 12; CmdBox.TextColor3 = CurrentTheme.Text; CmdBox.Parent = CmdBar
corner(CmdBox, 6)

local RunBtn = Instance.new("TextButton")
RunBtn.Size = UDim2.new(0, 72, 1, -8); RunBtn.Position = UDim2.new(1, -78, 0, 4)
RunBtn.BackgroundColor3 = CurrentTheme.Accent; RunBtn.Font = Enum.Font.GothamBold; RunBtn.TextSize = 12
RunBtn.TextColor3 = CurrentTheme.Bg; RunBtn.Text = "RUN"; RunBtn.Parent = CmdBar
corner(RunBtn, 6)
RunBtn.MouseButton1Click:Connect(function() runCmd(CmdBox.Text) end)
CmdBox.FocusLost:Connect(function(e) if e then runCmd(CmdBox.Text) end end)

-- Component Builders
local StatsLblRef = nil
local function clearBody()
    StatsLblRef = nil
    for _, ch in ipairs(Body:GetChildren()) do
        if not ch:IsA("UIListLayout") then ch:Destroy() end
    end
end
local function clearSub()
    for _, ch in ipairs(SubBar:GetChildren()) do
        if ch:IsA("TextButton") then ch:Destroy() end
    end
end
local function card(title)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -6, 0, 0); f.AutomaticSize = Enum.AutomaticSize.Y
    f.BackgroundColor3 = CurrentTheme.Card; f.Parent = Body
    corner(f, 8); stroke(f)
    local p = Instance.new("UIPadding", f); p.PaddingTop = UDim.new(0,10); p.PaddingBottom = UDim.new(0,10); p.PaddingLeft = UDim.new(0,10); p.PaddingRight = UDim.new(0,10)
    local l = Instance.new("UIListLayout", f); l.Padding = UDim.new(0,6)
    local t = Instance.new("TextLabel"); t.Size = UDim2.new(1,0,0,18); t.BackgroundTransparency = 1
    t.Font = Enum.Font.GothamBold; t.TextSize = 12; t.TextXAlignment = Enum.TextXAlignment.Left
    t.TextColor3 = CurrentTheme.Text; t.Text = title; t.Parent = f
    return f
end
local function btn(parent, txt, cb)
    local b = Instance.new("TextButton"); b.Size = UDim2.new(1,0,0,30)
    b.BackgroundColor3 = CurrentTheme.Bg; b.Font = Enum.Font.GothamMedium; b.TextSize = 12
    b.TextColor3 = CurrentTheme.Text; b.Text = txt; b.Parent = parent
    corner(b, 6); stroke(b); b.MouseButton1Click:Connect(cb); return b
end
local function slider(parent, label, minV, maxV, defV, cb)
    local h = Instance.new("Frame"); h.Size = UDim2.new(1,0,0,38); h.BackgroundTransparency = 1; h.Parent = parent
    local tl = Instance.new("TextLabel"); tl.Size = UDim2.new(1,0,0,16); tl.BackgroundTransparency = 1
    tl.Font = Enum.Font.GothamMedium; tl.TextSize = 11; tl.TextXAlignment = Enum.TextXAlignment.Left
    tl.TextColor3 = CurrentTheme.Muted; tl.Text = label .. ": " .. tostring(defV); tl.Parent = h
    local bar = Instance.new("Frame"); bar.Size = UDim2.new(1,0,0,9); bar.Position = UDim2.new(0,0,0,22)
    bar.BackgroundColor3 = CurrentTheme.Bg; bar.Parent = h; corner(bar, 9)
    local fill = Instance.new("Frame"); fill.Size = UDim2.new(math.clamp((defV-minV)/(maxV-minV),0,1),0,1,0)
    fill.BackgroundColor3 = CurrentTheme.Accent; fill.Parent = bar; corner(fill, 9)
    local drag = false
    local function upd(x)
        local r = math.clamp((x - bar.AbsolutePosition.X)/math.max(bar.AbsoluteSize.X,1),0,1)
        fill.Size = UDim2.new(r,0,1,0)
        local v = math.floor((minV + (maxV-minV)*r)*10)/10
        tl.Text = label .. ": " .. tostring(v); cb(v)
    end
    bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = true; upd(i.Position.X) end end)
    UserInputService.InputChanged:Connect(function(i) if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i.Position.X) end end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end end)
end

-- Sections (No Admin Tab)
local Sections = {
    Home = {
        Overview = function()
            local sCard = card("Live Server Stats")
            local sl = Instance.new("TextLabel"); sl.Size = UDim2.new(1,0,0,20); sl.BackgroundTransparency = 1
            sl.Font = Enum.Font.GothamMedium; sl.TextSize = 12; sl.TextXAlignment = Enum.TextXAlignment.Left
            sl.TextColor3 = CurrentTheme.Accent; sl.Text = "FPS: --  |  Ping: -- ms  |  Players: " .. #Players:GetPlayers()
            sl.Parent = sCard; StatsLblRef = sl

            local c = card("DietCoke  •  Discord & Quick Actions")
            btn(c, "Copy Discord (" .. DISCORD_INVITE .. ")", function() copyText(DISCORD_INVITE, "Discord") end)
            btn(c, "Rejoin Server", function() runCmd(";rejoin") end)
            btn(c, "Server Hop", function() runCmd(";hop") end)
            btn(c, "Copy JobId", function() copyText(tostring(game.JobId), "JobId") end)
            btn(c, "Stop All / Reset", function() runCmd(";stopall") end)
        end,
    },
    Social = {
        Targets = function()
            local c = card("Target Actions & Saved List")
            local tb = Instance.new("TextBox"); tb.Size = UDim2.new(1,0,0,30); tb.BackgroundColor3 = CurrentTheme.Bg
            tb.PlaceholderText = "Username / DisplayName..."; tb.Text = State.TargetName
            tb.TextColor3 = CurrentTheme.Text; tb.Font = Enum.Font.Gotham; tb.TextSize = 12; tb.Parent = c; corner(tb,6)
            tb.FocusLost:Connect(function() State.TargetName = tb.Text end)

            btn(c, "Face Bang (Align)", function() runCmd(";facebang " .. tb.Text) end)
            btn(c, "Backshots (Align)", function() runCmd(";backshots " .. tb.Text) end)
            btn(c, "Backpack (Align)", function() runCmd(";backpack " .. tb.Text) end)
            btn(c, "Orbit Target", function() runCmd(";orbit " .. tb.Text) end)
            btn(c, "Follow Target", function() runCmd(";follow " .. tb.Text) end)
            btn(c, "Teleport To Target", function() runCmd(";tp " .. tb.Text) end)
            btn(c, "Save Current Target", function()
                local p = findPlayer(tb.Text)
                if p and not table.find(State.SavedTargets, p.Name) then
                    table.insert(State.SavedTargets, p.Name); notify("Saved " .. p.Name)
                end
            end)
            btn(c, "Stop All Target Actions", function() runCmd(";unweld") end)
        end,
        CopyActions = function()
            local c = card("Copy / Mimic Position")
            for _, dir in ipairs({"Right", "Left", "Front", "Back"}) do
                btn(c, "Direction: " .. dir, function() State.CopyDirection = dir; notify("Copy Dir: " .. dir) end)
            end
            slider(c, "Distance", 1, 15, State.CopyDistance, function(v) State.CopyDistance = v end)
            btn(c, "Toggle Copy Sync", function()
                State.CopySync = not State.CopySync
                notify("Copy Sync: " .. (State.CopySync and "ON" or "OFF"))
            end)
            slider(c, "Orbit Radius", 2, 20, State.OrbitRadius, function(v) State.OrbitRadius = v end)
            slider(c, "Orbit Speed", 1, 12, State.OrbitSpeed, function(v) State.OrbitSpeed = v end)
        end,
        ChatSpam = function()
            local c = card("Chat Macro / Spammer (Safe Throttled)")
            local msgBox = Instance.new("TextBox"); msgBox.Size = UDim2.new(1,0,0,30); msgBox.BackgroundColor3 = CurrentTheme.Bg
            msgBox.Text = State.SpamText; msgBox.PlaceholderText = "Message..."
            msgBox.TextColor3 = CurrentTheme.Text; msgBox.Font = Enum.Font.Gotham; msgBox.TextSize = 12; msgBox.Parent = c; corner(msgBox,6)
            msgBox.FocusLost:Connect(function() State.SpamText = msgBox.Text end)
            slider(c, "Delay (sec)", 1.5, 10, State.SpamDelay, function(v) State.SpamDelay = v end)
            btn(c, "Send Once", function() sendChatMessage(msgBox.Text) end)
            btn(c, "Start / Stop Spam", function()
                State.SpamRunning = not State.SpamRunning
                notify("Chat Spam: " .. (State.SpamRunning and "ON" or "OFF"))
                if State.SpamRunning then
                    task.spawn(function()
                        while State.SpamRunning do
                            sendChatMessage(State.SpamText)
                            task.wait(math.max(1.5, State.SpamDelay))
                        end
                    end)
                end
            end)
        end,
    },
    Motion = {
        Motion = function()
            local c = card("Movement Modifiers")
            btn(c, "Toggle Noclip", function() runCmd(";noclip") end)
            btn(c, "Toggle Fly (WASD + Space/Ctrl)", function() runCmd(";fly") end)
            slider(c, "WalkSpeed", 16, 150, 16, function(v) runCmd(";ws " .. v) end)
            slider(c, "JumpPower", 50, 200, 50, function(v) runCmd(";jp " .. v) end)
            slider(c, "HipHeight", 0, 12, 0, function(v) runCmd(";hh " .. v) end)
            slider(c, "Fly Speed", 20, 180, State.FlySpeed, function(v) State.FlySpeed = v end)
            slider(c, "Spin Speed", 0, 40, State.SpinSpeed, function(v) State.SpinSpeed = v end)
        end,
        Protection = function()
            local c = card("Protection & Quick Pill")
            btn(c, "Anti-AFK: " .. (State.AntiAFK and "ON" or "OFF"), function()
                State.AntiAFK = not State.AntiAFK; notify("Anti-AFK: " .. (State.AntiAFK and "ON" or "OFF"))
            end)
            btn(c, "Anti-Sit: " .. (State.AntiSit and "ON" or "OFF"), function()
                State.AntiSit = not State.AntiSit; notify("Anti-Sit: " .. (State.AntiSit and "ON" or "OFF"))
            end)
            btn(c, "Toggle NEAR Pill", function() NearPill.Visible = not NearPill.Visible end)
            btn(c, "Cycle NEAR Mode (Orbit/Face/Back)", function()
                if State.NearMode == "Orbit" then State.NearMode = "Face"
                elseif State.NearMode == "Face" then State.NearMode = "Back"
                else State.NearMode = "Orbit" end
                NearPill.Text = "NEAR  •  " .. State.NearMode
            end)
        end,
        FlingGUI = function()
            local c = card("Velocity Fling Control (Client)")
            slider(c, "Fling Power", 1000, 25000, State.FlingPower, function(v) State.FlingPower = v end)
            btn(c, "Toggle Spin Fling", function()
                State.FlingActive = not State.FlingActive
                notify("Fling: " .. (State.FlingActive and "ON" or "OFF"))
            end)
        end,
    },
    UI = {
        Themes = function()
            local c = card("Themes")
            for name, t in pairs(Themes) do
                btn(c, "Apply Theme: " .. name, function()
                    CurrentTheme = t
                    Main.BackgroundColor3 = t.Bg; mainStroke.Color = t.Border
                    Top.BackgroundColor3 = t.Bar; SubBar.BackgroundColor3 = t.Bar; subStroke.Color = t.Border
                    CmdBar.BackgroundColor3 = t.Bar; cmdStroke.Color = t.Border
                    NearPill.BackgroundColor3 = t.Bar; nearStroke.Color = t.Border
                    BrandLbl.TextColor3 = t.Text; NearPill.TextColor3 = t.Text
                    RunBtn.BackgroundColor3 = t.Accent; RunBtn.TextColor3 = t.Bg
                    notify("Theme: " .. name)
                end)
            end
        end,
        Visuals = function()
            local c = card("Shaders & Camera Post-FX")
            for _, mode in ipairs({"Off", "Realistic", "Cinematic", "Super"}) do
                btn(c, "Shader: " .. mode, function() applyShader(mode) end)
            end
            slider(c, "Blur Size", 0, 36, 0, function(v) runCmd(v > 0 and (";blur " .. v) or ";unblur") end)
        end,
    },
    Commands = {
        Reference = function()
            local c = card("Searchable Commands (No Admin)")
            local sb = Instance.new("TextBox"); sb.Size = UDim2.new(1,0,0,28); sb.BackgroundColor3 = CurrentTheme.Bg
            sb.PlaceholderText = "Search commands..."; sb.TextColor3 = CurrentTheme.Text; sb.Font = Enum.Font.Gotham; sb.TextSize = 12; sb.Parent = c; corner(sb,6)
            local rows = {}
            for _, item in ipairs(CommandDocs) do
                local l = Instance.new("TextLabel"); l.Size = UDim2.new(1,0,0,20); l.BackgroundTransparency = 1
                l.Font = Enum.Font.GothamMedium; l.TextSize = 11; l.TextXAlignment = Enum.TextXAlignment.Left
                l.TextColor3 = CurrentTheme.Muted; l.Text = item.Syntax .. "  —  " .. item.Desc; l.Parent = c
                table.insert(rows, {Lbl = l, Key = (item.Syntax .. " " .. item.Desc):lower()})
            end
            sb:GetPropertyChangedSignal("Text"):Connect(function()
                local q = sb.Text:lower()
                for _, r in ipairs(rows) do r.Lbl.Visible = (q == "" or r.Key:find(q, 1, true) ~= nil) end
            end)
        end,
    },
}

local function openTab(tabName)
    clearSub()
    local map = Sections[tabName]
    if not map then return end
    local firstKey
    for subName, builder in pairs(map) do
        firstKey = firstKey or subName
        local sb = Instance.new("TextButton"); sb.Size = UDim2.new(0, 108, 1, -8)
        sb.BackgroundColor3 = CurrentTheme.Card; sb.Font = Enum.Font.GothamMedium; sb.TextSize = 11
        sb.TextColor3 = CurrentTheme.Text; sb.Text = subName; sb.Parent = SubBar; corner(sb, 6)
        sb.MouseButton1Click:Connect(function() clearBody(); builder() end)
    end
    clearBody()
    if firstKey then map[firstKey]() end
end

for _, tabName in ipairs({"Home", "Social", "Motion", "UI", "Commands"}) do
    local tb = Instance.new("TextButton"); tb.Size = UDim2.new(0, 78, 1, 0)
    tb.BackgroundColor3 = CurrentTheme.Card; tb.Font = Enum.Font.GothamMedium; tb.TextSize = 11
    tb.TextColor3 = CurrentTheme.Text; tb.Text = tabName; tb.Parent = TabBar; corner(tb, 6)
    tb.MouseButton1Click:Connect(function() openTab(tabName) end)
end

local mini = false
MinBtn.MouseButton1Click:Connect(function()
    mini = not mini
    SubBar.Visible = not mini; Body.Visible = not mini; CmdBar.Visible = not mini
    Main.Size = mini and UDim2.new(0, 640, 0, 44) or UDim2.new(0, 640, 0, 410)
end)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)
UserInputService.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightShift then Main.Visible = not Main.Visible end
end)

-- Single Heartbeat Loop (Zero stacked threads)
local angle, statsTimer = 0, 0
RunService.Heartbeat:Connect(function(dt)
    statsTimer += dt
    if statsTimer >= 0.5 then
        statsTimer = 0
        if StatsLblRef and StatsLblRef.Parent then
            local fps = math.floor(1 / math.max(dt, 0.001))
            local ping = 0
            pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
            StatsLblRef.Text = string.format("FPS: %d  |  Ping: %d ms  |  Players: %d", fps, ping, #Players:GetPlayers())
        end
    end

    local root, hum = getRoot(LocalPlayer)
    if not root or not hum then return end

    if State.AntiSit and hum.Sit then hum.Sit = false end

    if State.Noclip and LocalPlayer.Character then
        for _, p in ipairs(LocalPlayer.Character:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end

    if State.Fly then
        local cam = workspace.CurrentCamera
        local m = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then m += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then m -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then m += cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then m -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then m += Vector3.yAxis end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then m -= Vector3.yAxis end
        root.AssemblyLinearVelocity = m.Magnitude > 0 and (m.Unit * State.FlySpeed) or Vector3.zero
    end

    if State.FlingActive then
        root.AssemblyAngularVelocity = Vector3.new(0, State.FlingPower, 0)
    end

    if State.CopySync then
        local t = findPlayer(State.TargetName) or getNearestPlayer()
        local tr = t and getRoot(t)
        if tr then
            local d = State.CopyDistance
            local off = Vector3.new(d, 0, 0)
            if State.CopyDirection == "Left" then off = Vector3.new(-d, 0, 0)
            elseif State.CopyDirection == "Front" then off = Vector3.new(0, 0, -d)
            elseif State.CopyDirection == "Back" then off = Vector3.new(0, 0, d) end
            root.CFrame = tr.CFrame * CFrame.new(off)
            return
        end
    end

    if State.OrbitTarget and State.OrbitTarget.Character then
        local tr = State.OrbitTarget.Character:FindFirstChild("HumanoidRootPart")
        if tr then
            angle += dt * State.OrbitSpeed
            local off = Vector3.new(math.cos(angle) * State.OrbitRadius, 0, math.sin(angle) * State.OrbitRadius)
            root.CFrame = CFrame.lookAt(tr.Position + off, tr.Position)
            return
        end
    end

    if State.FollowTarget and State.FollowTarget.Character then
        local tr = State.FollowTarget.Character:FindFirstChild("HumanoidRootPart")
        if tr then
            local off = State.AlignOffset
            if State.AlignMode == "Face" or State.AlignMode == "Back" then
                off = off + Vector3.new(0, 0, math.sin(tick() * 14) * 0.9)
            end
            root.CFrame = tr.CFrame * CFrame.new(off)
            return
        end
    end

    if State.SpinSpeed ~= 0 then
        root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(State.SpinSpeed * dt * 60), 0)
    end
end)

LocalPlayer.CharacterRemoving:Connect(function()
    State.OrbitTarget = nil
    State.FollowTarget = nil
    State.AlignMode = nil
end)

openTab("Home")
notify("DietCoke v3.0 loaded! (RightShift to toggle)")
