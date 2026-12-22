-- DietCoke Hub | Final Red-Edition Build (Responsive + Bug-Fixed)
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
local VERSION = "v4.0 FINAL"

local GuiParent = (pcall(function() return CoreGui.Name end) and CoreGui) or LocalPlayer:WaitForChild("PlayerGui")
for _, name in ipairs({"DietCoke_Final", "DietCoke_JAMUN", "DietCokeUI", "DietCokeHub"}) do
    local old = GuiParent:FindFirstChild(name)
    if old then old:Destroy() end
end

local Themes = {
    DietCokeRed = {Bg = Color3.fromRGB(14,10,12), Bar = Color3.fromRGB(22,13,16), Card = Color3.fromRGB(30,17,22), Accent = Color3.fromRGB(255,48,82),  Text = Color3.fromRGB(252,244,246), Muted = Color3.fromRGB(175,135,145), Border = Color3.fromRGB(115,32,48)},
    Monochrome  = {Bg = Color3.fromRGB(12,12,14), Bar = Color3.fromRGB(18,18,22), Card = Color3.fromRGB(25,25,30), Accent = Color3.fromRGB(240,240,246), Text = Color3.fromRGB(246,246,250), Muted = Color3.fromRGB(145,145,158), Border = Color3.fromRGB(58,58,68)},
    Obsidian    = {Bg = Color3.fromRGB(8,9,12),   Bar = Color3.fromRGB(13,15,20), Card = Color3.fromRGB(19,22,29), Accent = Color3.fromRGB(220,70,95),  Text = Color3.fromRGB(238,242,248), Muted = Color3.fromRGB(125,135,155), Border = Color3.fromRGB(68,36,46)},
    Midnight    = {Bg = Color3.fromRGB(9,12,20),  Bar = Color3.fromRGB(14,19,32), Card = Color3.fromRGB(20,27,44), Accent = Color3.fromRGB(120,165,255), Text = Color3.fromRGB(238,244,255), Muted = Color3.fromRGB(130,145,180), Border = Color3.fromRGB(44,58,92)},
    Sakura      = {Bg = Color3.fromRGB(20,12,17), Bar = Color3.fromRGB(28,17,24), Card = Color3.fromRGB(38,24,33), Accent = Color3.fromRGB(255,155,200), Text = Color3.fromRGB(255,242,248), Muted = Color3.fromRGB(185,135,158), Border = Color3.fromRGB(78,45,64)},
}
local Theme = Themes.DietCokeRed

local State = {
    Prefix = ";",
    TargetName = "",
    SavedTargets = {},
    AlignMode = nil,
    AlignOffset = Vector3.new(0, 0, -3.2),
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
    TagsEnabled = true,
    ActiveTab = "Home",
    ActiveSub = nil,
}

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
        notify((label or "Link") .. " copied!")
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

local function clearFlyObjects()
    local root = getRoot(LocalPlayer)
    if not root then return end
    for _, n in ipairs({"DC_FlyVel", "DC_FlyGyro"}) do
        local obj = root:FindFirstChild(n)
        if obj then obj:Destroy() end
    end
end

local function applyShader(mode)
    State.ShaderMode = mode
    for _, n in ipairs({"DC_Color", "DC_Bloom"}) do
        local old = Lighting:FindFirstChild(n)
        if old then old:Destroy() end
    end
    if mode == "Off" then
        Lighting.Brightness = 2; return
    end
    local cc = Instance.new("ColorCorrectionEffect"); cc.Name = "DC_Color"
    local bl = Instance.new("BloomEffect"); bl.Name = "DC_Bloom"
    if mode == "Realistic" then
        cc.Contrast = 0.12; cc.Saturation = 0.12; bl.Intensity = 0.35; bl.Size = 18; Lighting.Brightness = 2.35
    elseif mode == "Cinematic" then
        cc.Contrast = 0.22; cc.Saturation = -0.1; bl.Intensity = 0.45; bl.Size = 24; Lighting.Brightness = 2.05
    elseif mode == "Super" then
        cc.Contrast = 0.25; cc.Saturation = 0.28; bl.Intensity = 0.6; bl.Size = 28; Lighting.Brightness = 2.65
    end
    cc.Parent = Lighting; bl.Parent = Lighting
    notify("Shader: " .. mode)
end

-- Commands (Admin removed)
local Commands, CommandDocs = {}, {}
local function regCmd(syntax, desc, fn)
    local key = syntax:match("^;([%w_]+)")
    if key then
        Commands[key:lower()] = fn
        table.insert(CommandDocs, {Syntax = syntax, Desc = desc})
    end
end

regCmd(";tp <t>", "Teleport to target", function(a)
    local t = findPlayer(a[1] or State.TargetName) or getNearestPlayer()
    local r, tr = getRoot(LocalPlayer), t and getRoot(t)
    if r and tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, -3.5); notify("TP -> " .. t.Name) end
end)
regCmd(";ws <n>", "WalkSpeed", function(a)
    local _, h = getRoot(LocalPlayer)
    if h and tonumber(a[1]) then h.WalkSpeed = tonumber(a[1]) end
end)
regCmd(";jp <n>", "JumpPower", function(a)
    local _, h = getRoot(LocalPlayer)
    if h and tonumber(a[1]) then h.UseJumpPower = true; h.JumpPower = tonumber(a[1]) end
end)
regCmd(";hh <n>", "HipHeight", function(a)
    local _, h = getRoot(LocalPlayer)
    if h and tonumber(a[1]) then h.HipHeight = tonumber(a[1]) end
end)
regCmd(";gravity <n>", "Gravity", function(a)
    if tonumber(a[1]) then workspace.Gravity = tonumber(a[1]) end
end)
regCmd(";fly / ;unfly", "Toggle Fly", function(a)
    State.Fly = (a[0] ~= "unfly") and not State.Fly or false
    if not State.Fly then clearFlyObjects() end
    notify("Fly: " .. (State.Fly and "ON" or "OFF"))
end)
regCmd(";noclip / ;clip", "Toggle Noclip", function(a)
    State.Noclip = (a[0] ~= "clip") and not State.Noclip or false
    notify("Noclip: " .. (State.Noclip and "ON" or "OFF"))
end)
regCmd(";spin <n>", "Spin speed", function(a) State.SpinSpeed = tonumber(a[1]) or 12 end)
regCmd(";orbit <t>", "Orbit target", function(a)
    if not a[1] then State.OrbitTarget = nil; return end
    State.OrbitTarget = findPlayer(a[1]) or getNearestPlayer()
end)
regCmd(";unorbit", "Stop orbit", function() State.OrbitTarget = nil end)
regCmd(";follow <t>", "Follow target", function(a)
    State.FollowTarget = a[1] and (findPlayer(a[1]) or getNearestPlayer()) or nil
end)
regCmd(";facebang <t>", "Front align", function(a)
    local t = findPlayer(a[1] or State.TargetName) or getNearestPlayer()
    if t then State.TargetName = t.Name; State.AlignMode = "Face"; State.FollowTarget = t; State.AlignOffset = Vector3.new(0, 0, -2.1) end
end)
regCmd(";backshots <t>", "Back align", function(a)
    local t = findPlayer(a[1] or State.TargetName) or getNearestPlayer()
    if t then State.TargetName = t.Name; State.AlignMode = "Back"; State.FollowTarget = t; State.AlignOffset = Vector3.new(0, 0, 2.1) end
end)
regCmd(";backpack <t>", "Backpack align", function(a)
    local t = findPlayer(a[1] or State.TargetName) or getNearestPlayer()
    if t then State.TargetName = t.Name; State.AlignMode = "Static"; State.FollowTarget = t; State.AlignOffset = Vector3.new(0, 1.3, 1.6) end
end)
regCmd(";unweld", "Stop align/orbit/follow", function()
    State.AlignMode = nil; State.FollowTarget = nil; State.OrbitTarget = nil; State.CopySync = false
end)
regCmd(";blur <n>", "Blur", function(a)
    local b = Lighting:FindFirstChild("DCBlur") or Instance.new("BlurEffect")
    b.Name = "DCBlur"; b.Size = tonumber(a[1]) or 16; b.Parent = Lighting
end)
regCmd(";unblur", "Remove blur", function()
    local b = Lighting:FindFirstChild("DCBlur"); if b then b:Destroy() end
end)
regCmd(";say <msg>", "Chat message", function(a) sendChatMessage(table.concat(a, " ")) end)
regCmd(";rejoin", "Rejoin server", function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
regCmd(";hop", "Server hop", function()
    pcall(function()
        local res = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
        for _, s in ipairs(res.data or {}) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer); return
            end
        end
    end)
end)
regCmd(";stopall", "Reset all", function()
    State.Noclip, State.Fly, State.SpinSpeed, State.FlingActive, State.SpamRunning = false, false, 0, false, false
    State.OrbitTarget, State.FollowTarget, State.CopySync, State.AlignMode = nil, nil, false, nil
    clearFlyObjects()
    workspace.Gravity = 196.2
    local _, h = getRoot(LocalPlayer)
    if h then h.WalkSpeed = 16; h.JumpPower = 50; h.HipHeight = 0 end
    local b = Lighting:FindFirstChild("DCBlur"); if b then b:Destroy() end
    applyShader("Off")
    notify("Reset all")
end)

local function runCmd(raw)
    local s = raw:gsub("^%s+", "")
    if s == "" then return end
    if s:sub(1, #State.Prefix) == State.Prefix then s = s:sub(#State.Prefix + 1) end
    local parts = string.split(s, " ")
    local name = (parts[1] or ""):lower()
    table.remove(parts, 1); parts[0] = name
    local fn = Commands[name]
    if fn then task.spawn(fn, parts) else notify("Unknown cmd: " .. name) end
end

LocalPlayer.Idled:Connect(function()
    if State.AntiAFK then
        pcall(function()
            local vu = game:GetService("VirtualUser")
            vu:CaptureController(); vu:ClickButton2(Vector2.new())
        end)
    end
end)

-- GUI
local Gui = Instance.new("ScreenGui")
Gui.Name = "DietCoke_Final"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.IgnoreGuiInset = true
Gui.Parent = GuiParent

local function corner(o, r) local c = Instance.new("UICorner", o); c.CornerRadius = UDim.new(0, r); return c end
local function stroke(o, col) local s = Instance.new("UIStroke", o); s.Color = col or Theme.Border; s.Thickness = 1; return s end

-- Right-side Red Pill (JAMUN purple pill replaced with DietCoke Red)
local RightPill = Instance.new("Frame")
RightPill.Size = UDim2.new(0, 172, 0, 34)
RightPill.Position = UDim2.new(1, -186, 0.5, -17)
RightPill.BackgroundColor3 = Theme.Bar
RightPill.Active = true; RightPill.Draggable = true
RightPill.Parent = Gui
corner(RightPill, 10); local pillStroke = stroke(RightPill, Theme.Accent)

local NearBtn = Instance.new("TextButton")
NearBtn.Size = UDim2.new(1, -40, 1, -6); NearBtn.Position = UDim2.new(0, 4, 0, 3)
NearBtn.BackgroundColor3 = Theme.Accent; NearBtn.Font = Enum.Font.GothamBold; NearBtn.TextSize = 11
NearBtn.TextColor3 = Color3.new(1, 1, 1); NearBtn.Text = "NEAR • " .. State.NearMode
NearBtn.Parent = RightPill; corner(NearBtn, 7)

local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(0, 30, 1, -6); OpenBtn.Position = UDim2.new(1, -34, 0, 3)
OpenBtn.BackgroundColor3 = Theme.Card; OpenBtn.Font = Enum.Font.GothamBold; OpenBtn.TextSize = 12
OpenBtn.TextColor3 = Theme.Accent; OpenBtn.Text = "DC"
OpenBtn.Parent = RightPill; corner(OpenBtn, 7); stroke(OpenBtn)

-- Main Window (Responsive Scale for Mobile/PC)
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 660, 0, 370)
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.new(0.5, 0, 0.5, 16)
Main.BackgroundColor3 = Theme.Bg
Main.Active = true; Main.Draggable = true
Main.Parent = Gui
corner(Main, 14); local mainStroke = stroke(Main, Theme.Accent)

local MainScale = Instance.new("UIScale", Main)
local function fitScreen()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local sx = (vp.X - 24) / 660
    local sy = (vp.Y - 68) / 370
    MainScale.Scale = math.clamp(math.min(sx, sy, 1), 0.55, 1)
end
fitScreen()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScreen)
end

-- Header Bar
local Top = Instance.new("Frame")
Top.Size = UDim2.new(1, -12, 0, 42); Top.Position = UDim2.new(0, 6, 0, 6)
Top.BackgroundColor3 = Theme.Bar; Top.Parent = Main; corner(Top, 10)

local BrandLbl = Instance.new("TextLabel")
BrandLbl.Size = UDim2.new(0, 128, 1, 0); BrandLbl.Position = UDim2.new(0, 12, 0, 0)
BrandLbl.BackgroundTransparency = 1; BrandLbl.Font = Enum.Font.GothamBold; BrandLbl.TextSize = 13
BrandLbl.TextXAlignment = Enum.TextXAlignment.Left; BrandLbl.TextColor3 = Theme.Accent
BrandLbl.Text = BRAND .. "  " .. VERSION; BrandLbl.Parent = Top

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -210, 1, -8); TabBar.Position = UDim2.new(0, 140, 0, 4)
TabBar.BackgroundTransparency = 1; TabBar.Parent = Top
local tLayout = Instance.new("UIListLayout", TabBar)
tLayout.FillDirection = Enum.FillDirection.Horizontal; tLayout.Padding = UDim.new(0, 5)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28); MinBtn.Position = UDim2.new(1, -66, 0.5, -14)
MinBtn.BackgroundColor3 = Theme.Card; MinBtn.Font = Enum.Font.GothamBold; MinBtn.TextColor3 = Theme.Text; MinBtn.Text = "-"
MinBtn.Parent = Top; corner(MinBtn, 7)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28); CloseBtn.Position = UDim2.new(1, -34, 0.5, -14)
CloseBtn.BackgroundColor3 = Theme.Card; CloseBtn.Font = Enum.Font.GothamBold; CloseBtn.TextColor3 = Theme.Accent; CloseBtn.Text = "×"
CloseBtn.Parent = Top; corner(CloseBtn, 7)

-- Sub-Tabs
local SubBar = Instance.new("ScrollingFrame")
SubBar.Size = UDim2.new(1, -12, 0, 32); SubBar.Position = UDim2.new(0, 6, 0, 52)
SubBar.BackgroundColor3 = Theme.Bar; SubBar.ScrollBarThickness = 0; SubBar.CanvasSize = UDim2.new(0,0,0,0)
SubBar.AutomaticCanvasSize = Enum.AutomaticSize.X; SubBar.Parent = Main; corner(SubBar, 8); stroke(SubBar)
local subLayout = Instance.new("UIListLayout", SubBar)
subLayout.FillDirection = Enum.FillDirection.Horizontal; subLayout.Padding = UDim.new(0, 6)
local subPad = Instance.new("UIPadding", SubBar); subPad.PaddingLeft = UDim.new(0, 6); subPad.PaddingTop = UDim.new(0, 4)

-- Body
local Body = Instance.new("ScrollingFrame")
Body.Size = UDim2.new(1, -12, 1, -134); Body.Position = UDim2.new(0, 6, 0, 88)
Body.BackgroundTransparency = 1; Body.ScrollBarThickness = 4; Body.CanvasSize = UDim2.new(0,0,0,0)
Body.AutomaticCanvasSize = Enum.AutomaticSize.Y; Body.Parent = Main
local bodyLayout = Instance.new("UIListLayout", Body); bodyLayout.Padding = UDim.new(0, 7)

-- Command Bar
local CmdBar = Instance.new("Frame")
CmdBar.Size = UDim2.new(1, -12, 0, 36); CmdBar.Position = UDim2.new(0, 6, 1, -42)
CmdBar.BackgroundColor3 = Theme.Bar; CmdBar.Parent = Main; corner(CmdBar, 8); stroke(CmdBar)

local CmdBox = Instance.new("TextBox")
CmdBox.Size = UDim2.new(1, -84, 1, -6); CmdBox.Position = UDim2.new(0, 6, 0, 3)
CmdBox.BackgroundColor3 = Theme.Card; CmdBox.PlaceholderText = ";ws 32  |  ;orbit name  |  ;facebang  |  ;stopall"
CmdBox.PlaceholderColor3 = Theme.Muted; CmdBox.Text = ""; CmdBox.ClearTextOnFocus = false
CmdBox.Font = Enum.Font.Gotham; CmdBox.TextSize = 12; CmdBox.TextColor3 = Theme.Text; CmdBox.Parent = CmdBar; corner(CmdBox, 6)

local RunBtn = Instance.new("TextButton")
RunBtn.Size = UDim2.new(0, 70, 1, -6); RunBtn.Position = UDim2.new(1, -76, 0, 3)
RunBtn.BackgroundColor3 = Theme.Accent; RunBtn.Font = Enum.Font.GothamBold; RunBtn.TextSize = 12
RunBtn.TextColor3 = Color3.new(1,1,1); RunBtn.Text = "RUN"; RunBtn.Parent = CmdBar; corner(RunBtn, 6)
RunBtn.MouseButton1Click:Connect(function() runCmd(CmdBox.Text) end)
CmdBox.FocusLost:Connect(function(e) if e then runCmd(CmdBox.Text) end end)

-- Builders
local StatsLblRef, TargetBoxRef = nil, nil
local function clearBody()
    StatsLblRef, TargetBoxRef = nil, nil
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
    local f = Instance.new("Frame"); f.Size = UDim2.new(1, -6, 0, 0); f.AutomaticSize = Enum.AutomaticSize.Y
    f.BackgroundColor3 = Theme.Card; f.Parent = Body; corner(f, 9); stroke(f)
    local p = Instance.new("UIPadding", f); p.PaddingTop = UDim.new(0,9); p.PaddingBottom = UDim.new(0,9); p.PaddingLeft = UDim.new(0,10); p.PaddingRight = UDim.new(0,10)
    local l = Instance.new("UIListLayout", f); l.Padding = UDim.new(0,6)
    local t = Instance.new("TextLabel"); t.Size = UDim2.new(1,0,0,18); t.BackgroundTransparency = 1
    t.Font = Enum.Font.GothamBold; t.TextSize = 12; t.TextXAlignment = Enum.TextXAlignment.Left; t.TextColor3 = Theme.Accent; t.Text = title; t.Parent = f
    return f
end
local function btn(parent, txt, cb)
    local b = Instance.new("TextButton"); b.Size = UDim2.new(1,0,0,30); b.BackgroundColor3 = Theme.Bg
    b.Font = Enum.Font.GothamMedium; b.TextSize = 12; b.TextColor3 = Theme.Text; b.Text = txt; b.Parent = parent
    corner(b, 6); stroke(b); b.MouseButton1Click:Connect(cb); return b
end
local function slider(parent, label, minV, maxV, defV, cb)
    local h = Instance.new("Frame"); h.Size = UDim2.new(1,0,0,38); h.BackgroundTransparency = 1; h.Parent = parent
    local tl = Instance.new("TextLabel"); tl.Size = UDim2.new(1,0,0,16); tl.BackgroundTransparency = 1
    tl.Font = Enum.Font.GothamMedium; tl.TextSize = 11; tl.TextXAlignment = Enum.TextXAlignment.Left; tl.TextColor3 = Theme.Muted
    tl.Text = label .. ": " .. tostring(defV); tl.Parent = h
    local bar = Instance.new("Frame"); bar.Size = UDim2.new(1,0,0,9); bar.Position = UDim2.new(0,0,0,22)
    bar.BackgroundColor3 = Theme.Bg; bar.Parent = h; corner(bar, 9)
    local fill = Instance.new("Frame"); fill.Size = UDim2.new(math.clamp((defV-minV)/(maxV-minV),0,1),0,1,0)
    fill.BackgroundColor3 = Theme.Accent; fill.Parent = bar; corner(fill, 9)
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

-- Ordered Sections (No Admin)
local TabOrder = {"Home", "Social", "Motion", "UI", "Commands"}
local SubOrder = {
    Home = {"Overview"},
    Social = {"Targets", "CopyActions", "ChatSpam"},
    Motion = {"Motion", "Protection", "FlingGUI"},
    UI = {"Themes", "Visuals"},
    Commands = {"Reference"},
}

local Builders = {
    Home = {
        Overview = function()
            local s = card("Telemetry")
            local sl = Instance.new("TextLabel"); sl.Size = UDim2.new(1,0,0,20); sl.BackgroundTransparency = 1
            sl.Font = Enum.Font.GothamBold; sl.TextSize = 12; sl.TextXAlignment = Enum.TextXAlignment.Left; sl.TextColor3 = Theme.Text
            sl.Text = "FPS: --  |  Ping: -- ms  |  Players: " .. #Players:GetPlayers(); sl.Parent = s; StatsLblRef = sl
            local c = card("DietCoke Quick Actions")
            btn(c, "Copy Discord (" .. DISCORD_INVITE .. ")", function() copyText(DISCORD_INVITE, "Discord") end)
            btn(c, "Rejoin Server", function() runCmd(";rejoin") end)
            btn(c, "Server Hop", function() runCmd(";hop") end)
            btn(c, "Copy JobId", function() copyText(tostring(game.JobId), "JobId") end)
            btn(c, "Stop All / Reset", function() runCmd(";stopall") end)
        end,
    },
    Social = {
        Targets = function()
            local c = card("Target Selector")
            local tb = Instance.new("TextBox"); tb.Size = UDim2.new(1,0,0,30); tb.BackgroundColor3 = Theme.Bg
            tb.PlaceholderText = "Type username / display name..."; tb.Text = State.TargetName
            tb.TextColor3 = Theme.Text; tb.Font = Enum.Font.Gotham; tb.TextSize = 12; tb.Parent = c; corner(tb,6)
            tb:GetPropertyChangedSignal("Text"):Connect(function() State.TargetName = tb.Text end)
            TargetBoxRef = tb

            btn(c, "Use Nearest Player", function()
                local p = getNearestPlayer()
                if p then State.TargetName = p.Name; tb.Text = p.Name; notify("Selected: " .. p.Name) end
            end)
            btn(c, "Face Bang (Align)", function() runCmd(";facebang " .. tb.Text) end)
            btn(c, "Backshots (Align)", function() runCmd(";backshots " .. tb.Text) end)
            btn(c, "Backpack (Align)", function() runCmd(";backpack " .. tb.Text) end)
            btn(c, "Orbit Target", function() runCmd(";orbit " .. tb.Text) end)
            btn(c, "Follow Target", function() runCmd(";follow " .. tb.Text) end)
            btn(c, "Teleport To Target", function() runCmd(";tp " .. tb.Text) end)
            btn(c, "Save Target", function()
                local p = findPlayer(tb.Text) or getNearestPlayer()
                if p and not table.find(State.SavedTargets, p.Name) then
                    table.insert(State.SavedTargets, p.Name); notify("Saved " .. p.Name)
                end
            end)
            for _, saved in ipairs(State.SavedTargets) do
                btn(c, "Saved: " .. saved .. " (Tap to Lock)", function()
                    State.TargetName = saved; tb.Text = saved; notify("Locked: " .. saved)
                end)
            end
            btn(c, "Stop All Target Actions", function() runCmd(";unweld") end)
        end,
        CopyActions = function()
            local c = card("Copy / Mimic")
            for _, dir in ipairs({"Right", "Left", "Front", "Back"}) do
                btn(c, "Direction: " .. dir, function() State.CopyDirection = dir; notify("Dir: " .. dir) end)
            end
            slider(c, "Distance", 1, 15, State.CopyDistance, function(v) State.CopyDistance = v end)
            btn(c, "Toggle Copy Sync", function() State.CopySync = not State.CopySync; notify("Copy Sync: " .. (State.CopySync and "ON" or "OFF")) end)
            slider(c, "Orbit Radius", 2, 20, State.OrbitRadius, function(v) State.OrbitRadius = v end)
            slider(c, "Orbit Speed", 1, 12, State.OrbitSpeed, function(v) State.OrbitSpeed = v end)
        end,
        ChatSpam = function()
            local c = card("Chat Macro (Throttled)")
            local msgBox = Instance.new("TextBox"); msgBox.Size = UDim2.new(1,0,0,30); msgBox.BackgroundColor3 = Theme.Bg
            msgBox.Text = State.SpamText; msgBox.TextColor3 = Theme.Text; msgBox.Font = Enum.Font.Gotham; msgBox.TextSize = 12; msgBox.Parent = c; corner(msgBox,6)
            msgBox:GetPropertyChangedSignal("Text"):Connect(function() State.SpamText = msgBox.Text end)
            slider(c, "Delay (sec)", 1.5, 10, State.SpamDelay, function(v) State.SpamDelay = v end)
            btn(c, "Send Once", function() sendChatMessage(State.SpamText) end)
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
            local c = card("Movement")
            btn(c, "Toggle Noclip", function() runCmd(";noclip") end)
            btn(c, "Toggle Fly", function() runCmd(";fly") end)
            slider(c, "WalkSpeed", 16, 150, 16, function(v) runCmd(";ws " .. v) end)
            slider(c, "JumpPower", 50, 200, 50, function(v) runCmd(";jp " .. v) end)
            slider(c, "HipHeight", 0, 12, 0, function(v) runCmd(";hh " .. v) end)
            slider(c, "Fly Speed", 20, 180, State.FlySpeed, function(v) State.FlySpeed = v end)
            slider(c, "Spin Speed", 0, 40, State.SpinSpeed, function(v) State.SpinSpeed = v end)
        end,
        Protection = function()
            local c = card("Protection & Pill")
            btn(c, "Anti-AFK: " .. (State.AntiAFK and "ON" or "OFF"), function() State.AntiAFK = not State.AntiAFK; notify("Anti-AFK toggled") end)
            btn(c, "Anti-Sit: " .. (State.AntiSit and "ON" or "OFF"), function() State.AntiSit = not State.AntiSit; notify("Anti-Sit toggled") end)
            btn(c, "Toggle Right Pill", function() RightPill.Visible = not RightPill.Visible end)
            btn(c, "Cycle NEAR Mode", function()
                State.NearMode = (State.NearMode == "Orbit" and "Face") or (State.NearMode == "Face" and "Back") or "Orbit"
                NearBtn.Text = "NEAR • " .. State.NearMode
            end)
        end,
        FlingGUI = function()
            local c = card("Velocity Fling")
            slider(c, "Fling Power", 1000, 25000, State.FlingPower, function(v) State.FlingPower = v end)
            btn(c, "Toggle Spin Fling", function() State.FlingActive = not State.FlingActive; notify("Fling: " .. (State.FlingActive and "ON" or "OFF")) end)
        end,
    },
    UI = {
        Themes = function()
            local c = card("Themes (DietCoke Red Default)")
            for name, t in pairs(Themes) do
                btn(c, "Apply: " .. name, function()
                    Theme = t
                    Main.BackgroundColor3 = t.Bg; mainStroke.Color = t.Accent
                    Top.BackgroundColor3 = t.Bar; SubBar.BackgroundColor3 = t.Bar; CmdBar.BackgroundColor3 = t.Bar
                    RightPill.BackgroundColor3 = t.Bar; pillStroke.Color = t.Accent
                    BrandLbl.TextColor3 = t.Accent; OpenBtn.TextColor3 = t.Accent
                    NearBtn.BackgroundColor3 = t.Accent; RunBtn.BackgroundColor3 = t.Accent
                    notify("Theme: " .. name)
                end)
            end
        end,
        Visuals = function()
            local c = card("Shaders & Blur")
            for _, m in ipairs({"Off", "Realistic", "Cinematic", "Super"}) do
                btn(c, "Shader: " .. m, function() applyShader(m) end)
            end
            slider(c, "Blur", 0, 36, 0, function(v) runCmd(v > 0 and (";blur " .. v) or ";unblur") end)
        end,
    },
    Commands = {
        Reference = function()
            local c = card("Commands")
            local sb = Instance.new("TextBox"); sb.Size = UDim2.new(1,0,0,28); sb.BackgroundColor3 = Theme.Bg
            sb.PlaceholderText = "Search..."; sb.TextColor3 = Theme.Text; sb.Font = Enum.Font.Gotham; sb.TextSize = 12; sb.Parent = c; corner(sb,6)
            local rows = {}
            for _, item in ipairs(CommandDocs) do
                local l = Instance.new("TextLabel"); l.Size = UDim2.new(1,0,0,20); l.BackgroundTransparency = 1
                l.Font = Enum.Font.GothamMedium; l.TextSize = 11; l.TextXAlignment = Enum.TextXAlignment.Left; l.TextColor3 = Theme.Muted
                l.Text = item.Syntax .. "  —  " .. item.Desc; l.Parent = c
                table.insert(rows, {Lbl = l, Key = (item.Syntax .. " " .. item.Desc):lower()})
            end
            sb:GetPropertyChangedSignal("Text"):Connect(function()
                local q = sb.Text:lower()
                for _, r in ipairs(rows) do r.Lbl.Visible = (q == "" or r.Key:find(q, 1, true) ~= nil) end
            end)
        end,
    },
}

local TabBtns = {}
local function openTab(tabName, subName)
    State.ActiveTab = tabName
    for k, b in pairs(TabBtns) do
        b.BackgroundColor3 = (k == tabName) and Theme.Accent or Theme.Card
        b.TextColor3 = (k == tabName) and Color3.new(1,1,1) or Theme.Text
    end
    clearSub()
    local subs = SubOrder[tabName] or {}
    local activeSub = subName or subs[1]
    State.ActiveSub = activeSub
    for _, sName in ipairs(subs) do
        local sb = Instance.new("TextButton"); sb.Size = UDim2.new(0, 106, 1, -8)
        sb.BackgroundColor3 = (sName == activeSub) and Theme.Accent or Theme.Card
        sb.Font = Enum.Font.GothamBold; sb.TextSize = 11
        sb.TextColor3 = (sName == activeSub) and Color3.new(1,1,1) or Theme.Text
        sb.Text = sName; sb.Parent = SubBar; corner(sb, 6)
        sb.MouseButton1Click:Connect(function() openTab(tabName, sName) end)
    end
    clearBody()
    local fn = Builders[tabName] and Builders[tabName][activeSub]
    if fn then fn() end
end

for _, tName in ipairs(TabOrder) do
    local tb = Instance.new("TextButton"); tb.Size = UDim2.new(0, 74, 1, 0)
    tb.BackgroundColor3 = Theme.Card; tb.Font = Enum.Font.GothamBold; tb.TextSize = 11
    tb.TextColor3 = Theme.Text; tb.Text = tName; tb.Parent = TabBar; corner(tb, 6)
    TabBtns[tName] = tb
    tb.MouseButton1Click:Connect(function() openTab(tName) end)
end

NearBtn.MouseButton1Click:Connect(function()
    local best = getNearestPlayer()
    if not best then notify("No player nearby"); return end
    State.TargetName = best.Name
    if TargetBoxRef then TargetBoxRef.Text = best.Name end
    if State.NearMode == "Orbit" then
        State.OrbitTarget = (State.OrbitTarget == best) and nil or best
    elseif State.NearMode == "Face" then
        State.AlignMode = "Face"; State.FollowTarget = best; State.AlignOffset = Vector3.new(0, 0, -2.1)
    else
        State.AlignMode = "Back"; State.FollowTarget = best; State.AlignOffset = Vector3.new(0, 0, 2.1)
    end
end)

OpenBtn.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)

local mini = false
MinBtn.MouseButton1Click:Connect(function()
    mini = not mini
    SubBar.Visible = not mini; Body.Visible = not mini; CmdBar.Visible = not mini
    Main.Size = mini and UDim2.new(0, 660, 0, 54) or UDim2.new(0, 660, 0, 370)
end)

UserInputService.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightShift then Main.Visible = not Main.Visible end
end)

-- Single Heartbeat Loop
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
        local bv = root:FindFirstChild("DC_FlyVel") or Instance.new("BodyVelocity")
        bv.Name = "DC_FlyVel"; bv.MaxForce = Vector3.new(1e5, 1e5, 1e5); bv.Parent = root
        local bg = root:FindFirstChild("DC_FlyGyro") or Instance.new("BodyGyro")
        bg.Name = "DC_FlyGyro"; bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5); bg.Parent = root
        local cam = workspace.CurrentCamera
        local move = hum.MoveDirection * State.FlySpeed
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis * State.FlySpeed end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis * State.FlySpeed end
        bv.Velocity = move
        bg.CFrame = cam.CFrame
    else
        clearFlyObjects()
    end

    if State.FlingActive then
        root.AssemblyAngularVelocity = Vector3.new(0, State.FlingPower, 0)
    end

    if State.CopySync then
        local t = findPlayer(State.TargetName) or getNearestPlayer()
        local tr = t and getRoot(t)
        if tr then
            local d = State.CopyDistance
            local off = (State.CopyDirection == "Left" and Vector3.new(-d,0,0))
                or (State.CopyDirection == "Front" and Vector3.new(0,0,-d))
                or (State.CopyDirection == "Back" and Vector3.new(0,0,d))
                or Vector3.new(d,0,0)
            root.CFrame = tr.CFrame * CFrame.new(off); return
        end
    end

    if State.OrbitTarget and State.OrbitTarget.Character then
        local tr = State.OrbitTarget.Character:FindFirstChild("HumanoidRootPart")
        if tr then
            angle += dt * State.OrbitSpeed
            local off = Vector3.new(math.cos(angle)*State.OrbitRadius, 0, math.sin(angle)*State.OrbitRadius)
            root.CFrame = CFrame.lookAt(tr.Position + off, tr.Position); return
        end
    end

    if State.FollowTarget and State.FollowTarget.Character then
        local tr = State.FollowTarget.Character:FindFirstChild("HumanoidRootPart")
        if tr then
            local off = State.AlignOffset
            if State.AlignMode == "Face" or State.AlignMode == "Back" then
                off = off + Vector3.new(0, 0, math.sin(tick() * 14) * 0.9)
            end
            root.CFrame = tr.CFrame * CFrame.new(off); return
        end
    end

    if State.SpinSpeed ~= 0 then
        root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(State.SpinSpeed * dt * 60), 0)
    end
end)

LocalPlayer.CharacterRemoving:Connect(function()
    State.OrbitTarget = nil; State.FollowTarget = nil; State.AlignMode = nil; State.Fly = false
end)

openTab("Home")
notify("DietCoke v4.0 FINAL loaded!")
