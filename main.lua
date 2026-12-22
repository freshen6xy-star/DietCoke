-- DietCoke Red Edition | Modular Single-Entry main.lua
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
local GuiParent = (pcall(function() return CoreGui.Name end) and CoreGui) or LocalPlayer:WaitForChild("PlayerGui")

for _, oldName in ipairs({"DietCoke_Final", "DietCoke_RedMod", "DietCoke_JAMUN", "DietCokeUI", "DietCokeHub"}) do
    local old = GuiParent:FindFirstChild(oldName)
    if old then old:Destroy() end
end

-- Module 1: Config & Red Theme
local Config = {
    Brand = "DietCoke",
    Version = "v5.0 RED",
    Discord = "https://discord.gg/AJkXtHgY9v",
    Prefix = ";",
    Theme = {
        Bg = Color3.fromRGB(13, 9, 11),
        Bar = Color3.fromRGB(22, 12, 16),
        Card = Color3.fromRGB(30, 16, 21),
        Accent = Color3.fromRGB(239, 35, 60),
        Text = Color3.fromRGB(252, 245, 247),
        Muted = Color3.fromRGB(178, 134, 145),
        Border = Color3.fromRGB(128, 28, 46),
    },
}

-- Module 2: State & Helpers
local State = {
    TargetName = "",
    SavedTargets = {},
    AlignMode = nil,
    AlignOffset = Vector3.new(0, 0, -2.2),
    CopySync = false,
    CopyDirection = "Right",
    CopyDistance = 3.5,
    OrbitTarget = nil,
    OrbitRadius = 6,
    OrbitSpeed = 3.5,
    FollowTarget = nil,
    SpinSpeed = 0,
    Noclip = false,
    Fly = false,
    FlySpeed = 60,
    AntiAFK = true,
    AntiSit = false,
    SpamRunning = false,
    SpamText = "DietCoke on top",
    SpamDelay = 3.0,
    SpamCounter = 0,
    NearMode = "Orbit",
    FlingActive = false,
    FlingPower = 9000,
    ShaderMode = "Off",
    ActiveTab = "Home",
    ActiveSub = nil,
}

local function notify(msg)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {Title = Config.Brand, Text = msg, Duration = 2.1})
    end)
end

local function getRoot(plr)
    local char = plr and plr.Character
    return char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChildOfClass("Humanoid")
end

local function findPlayer(query)
    if not query or query == "" then return nil end
    local q = query:lower()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and (plr.Name:lower():sub(1, #q) == q or plr.DisplayName:lower():sub(1, #q) == q) then
            return plr
        end
    end
end

local function getNearestPlayer()
    local root = getRoot(LocalPlayer)
    if not root then return nil end
    local best, bestDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local pRoot = getRoot(plr)
            if pRoot then
                local d = (pRoot.Position - root.Position).Magnitude
                if d < bestDist then bestDist = d; best = plr end
            end
        end
    end
    return best
end

local function copyText(txt, label)
    if setclipboard then setclipboard(txt); notify((label or "Link") .. " copied!") else notify(txt) end
end

local function sendChat(msg)
    if not msg or msg == "" then return end
    State.SpamCounter += 1
    local suffix = (State.SpamCounter % 4 == 0 and " !") or (State.SpamCounter % 4 == 1 and " .") or (State.SpamCounter % 4 == 2 and " ~") or ""
    local out = msg .. suffix
    local sent = pcall(function()
        local channels = TextChatService:FindFirstChild("TextChannels")
        local rbx = channels and channels:FindFirstChild("RBXGeneral")
        if rbx then rbx:SendAsync(out) end
    end)
    if not sent then
        pcall(function()
            local ev = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
            local req = ev and ev:FindFirstChild("SayMessageRequest")
            if req then req:FireServer(out, "All") end
        end)
    end
end

local function clearFly()
    local root = getRoot(LocalPlayer)
    if not root then return end
    for _, n in ipairs({"DC_BV", "DC_BG"}) do
        local o = root:FindFirstChild(n)
        if o then o:Destroy() end
    end
end

local function applyShader(mode)
    State.ShaderMode = mode
    for _, n in ipairs({"DC_CC", "DC_BL"}) do
        local o = Lighting:FindFirstChild(n)
        if o then o:Destroy() end
    end
    if mode == "Off" then Lighting.Brightness = 2; return end
    local cc = Instance.new("ColorCorrectionEffect"); cc.Name = "DC_CC"
    local bl = Instance.new("BloomEffect"); bl.Name = "DC_BL"
    if mode == "Realistic" then cc.Contrast = 0.12; cc.Saturation = 0.12; bl.Intensity = 0.35; Lighting.Brightness = 2.35
    elseif mode == "Cinematic" then cc.Contrast = 0.22; cc.Saturation = -0.1; bl.Intensity = 0.45; Lighting.Brightness = 2.05
    elseif mode == "Super" then cc.Contrast = 0.25; cc.Saturation = 0.28; bl.Intensity = 0.6; Lighting.Brightness = 2.65 end
    cc.Parent = Lighting; bl.Parent = Lighting
    notify("Shader: " .. mode)
end

-- Module 3: Commands (No Admin)
local Commands, Docs = {}, {}
local function reg(syntax, desc, fn)
    local k = syntax:match("^;([%w_]+)")
    if k then Commands[k:lower()] = fn; table.insert(Docs, {Syntax = syntax, Desc = desc}) end
end

reg(";tp <t>", "Teleport to target", function(a)
    local t = findPlayer(a[1] or State.TargetName) or getNearestPlayer()
    local r, tr = getRoot(LocalPlayer), t and getRoot(t)
    if r and tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, -3.5) end
end)
reg(";ws <n>", "WalkSpeed", function(a) local _, h = getRoot(LocalPlayer); if h and tonumber(a[1]) then h.WalkSpeed = tonumber(a[1]) end end)
reg(";jp <n>", "JumpPower", function(a) local _, h = getRoot(LocalPlayer); if h and tonumber(a[1]) then h.UseJumpPower = true; h.JumpPower = tonumber(a[1]) end end)
reg(";hh <n>", "HipHeight", function(a) local _, h = getRoot(LocalPlayer); if h and tonumber(a[1]) then h.HipHeight = tonumber(a[1]) end end)
reg(";gravity <n>", "Gravity", function(a) if tonumber(a[1]) then workspace.Gravity = tonumber(a[1]) end end)
reg(";fly / ;unfly", "Toggle Fly", function(a) State.Fly = (a[0] ~= "unfly") and not State.Fly or false; if not State.Fly then clearFly() end end)
reg(";noclip / ;clip", "Toggle Noclip", function(a) State.Noclip = (a[0] ~= "clip") and not State.Noclip or false end)
reg(";spin <n>", "Spin speed", function(a) State.SpinSpeed = tonumber(a[1]) or 12 end)
reg(";orbit <t>", "Orbit target", function(a) State.OrbitTarget = a[1] and (findPlayer(a[1]) or getNearestPlayer()) or nil end)
reg(";unorbit", "Stop orbit", function() State.OrbitTarget = nil end)
reg(";follow <t>", "Follow target", function(a) State.FollowTarget = a[1] and (findPlayer(a[1]) or getNearestPlayer()) or nil end)
reg(";facebang <t>", "Front align", function(a)
    local t = findPlayer(a[1] or State.TargetName) or getNearestPlayer()
    if t then State.TargetName = t.Name; State.AlignMode = "Face"; State.FollowTarget = t; State.AlignOffset = Vector3.new(0, 0, -2.1) end
end)
reg(";backshots <t>", "Back align", function(a)
    local t = findPlayer(a[1] or State.TargetName) or getNearestPlayer()
    if t then State.TargetName = t.Name; State.AlignMode = "Back"; State.FollowTarget = t; State.AlignOffset = Vector3.new(0, 0, 2.1) end
end)
reg(";backpack <t>", "Backpack align", function(a)
    local t = findPlayer(a[1] or State.TargetName) or getNearestPlayer()
    if t then State.TargetName = t.Name; State.AlignMode = "Static"; State.FollowTarget = t; State.AlignOffset = Vector3.new(0, 1.3, 1.6) end
end)
reg(";unweld", "Stop target actions", function() State.AlignMode = nil; State.FollowTarget = nil; State.OrbitTarget = nil; State.CopySync = false end)
reg(";blur <n>", "Blur", function(a)
    local b = Lighting:FindFirstChild("DCBlur") or Instance.new("BlurEffect"); b.Name = "DCBlur"; b.Size = tonumber(a[1]) or 16; b.Parent = Lighting
end)
reg(";unblur", "Clear blur", function() local b = Lighting:FindFirstChild("DCBlur"); if b then b:Destroy() end end)
reg(";say <msg>", "Chat message", function(a) sendChat(table.concat(a, " ")) end)
reg(";rejoin", "Rejoin", function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
reg(";hop", "Server hop", function()
    pcall(function()
        local res = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
        for _, s in ipairs(res.data or {}) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers then TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer); return end
        end
    end)
end)
reg(";stopall", "Reset all", function()
    State.Noclip, State.Fly, State.SpinSpeed, State.FlingActive, State.SpamRunning = false, false, 0, false, false
    State.OrbitTarget, State.FollowTarget, State.CopySync, State.AlignMode = nil, nil, false, nil
    clearFly(); workspace.Gravity = 196.2
    local _, h = getRoot(LocalPlayer); if h then h.WalkSpeed = 16; h.JumpPower = 50; h.HipHeight = 0 end
    local b = Lighting:FindFirstChild("DCBlur"); if b then b:Destroy() end
    applyShader("Off"); notify("Reset all")
end)

local function runCmd(raw)
    local s = raw:gsub("^%s+", ""); if s == "" then return end
    if s:sub(1, #Config.Prefix) == Config.Prefix then s = s:sub(#Config.Prefix + 1) end
    local parts = string.split(s, " ")
    local k = (parts[1] or ""):lower(); table.remove(parts, 1); parts[0] = k
    local fn = Commands[k]; if fn then task.spawn(fn, parts) else notify("Unknown cmd: " .. k) end
end

LocalPlayer.Idled:Connect(function()
    if State.AntiAFK then pcall(function() local vu = game:GetService("VirtualUser"); vu:CaptureController(); vu:ClickButton2(Vector2.new()) end) end
end)

-- Module 4: Red JAMUN-Style UI
local T = Config.Theme
local Gui = Instance.new("ScreenGui"); Gui.Name = "DietCoke_RedMod"; Gui.ResetOnSpawn = false; Gui.IgnoreGuiInset = true; Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; Gui.Parent = GuiParent
local function corner(o, r) local c = Instance.new("UICorner", o); c.CornerRadius = UDim.new(0, r); return c end
local function stroke(o, col) local s = Instance.new("UIStroke", o); s.Color = col or T.Border; s.Thickness = 1; return s end

local Pill = Instance.new("Frame"); Pill.Size = UDim2.new(0, 174, 0, 34); Pill.Position = UDim2.new(1, -188, 0.5, -17)
Pill.BackgroundColor3 = T.Bar; Pill.Active = true; Pill.Draggable = true; Pill.Parent = Gui; corner(Pill, 10); stroke(Pill, T.Accent)
local NearBtn = Instance.new("TextButton"); NearBtn.Size = UDim2.new(1, -42, 1, -6); NearBtn.Position = UDim2.new(0, 4, 0, 3)
NearBtn.BackgroundColor3 = T.Accent; NearBtn.Font = Enum.Font.GothamBold; NearBtn.TextSize = 11; NearBtn.TextColor3 = Color3.new(1,1,1); NearBtn.Text = "NEAR • " .. State.NearMode; NearBtn.Parent = Pill; corner(NearBtn, 7)
local ToggleBtn = Instance.new("TextButton"); ToggleBtn.Size = UDim2.new(0, 32, 1, -6); ToggleBtn.Position = UDim2.new(1, -36, 0, 3)
ToggleBtn.BackgroundColor3 = T.Card; ToggleBtn.Font = Enum.Font.GothamBold; ToggleBtn.TextSize = 12; ToggleBtn.TextColor3 = T.Accent; ToggleBtn.Text = "DC"; ToggleBtn.Parent = Pill; corner(ToggleBtn, 7); stroke(ToggleBtn)

local Main = Instance.new("Frame"); Main.Size = UDim2.new(0, 660, 0, 370); Main.AnchorPoint = Vector2.new(0.5, 0.5); Main.Position = UDim2.new(0.5, 0, 0.5, 16)
Main.BackgroundColor3 = T.Bg; Main.Active = true; Main.Draggable = true; Main.Parent = Gui; corner(Main, 14); stroke(Main, T.Accent)
local Scale = Instance.new("UIScale", Main)
local function fit()
    local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
    Scale.Scale = math.clamp(math.min((vp.X - 24)/660, (vp.Y - 68)/370, 1), 0.55, 1)
end
fit()
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit) end

local Top = Instance.new("Frame"); Top.Size = UDim2.new(1, -12, 0, 42); Top.Position = UDim2.new(0, 6, 0, 6); Top.BackgroundColor3 = T.Bar; Top.Parent = Main; corner(Top, 10)
local BrandLbl = Instance.new("TextLabel"); BrandLbl.Size = UDim2.new(0, 130, 1, 0); BrandLbl.Position = UDim2.new(0, 12, 0, 0); BrandLbl.BackgroundTransparency = 1; BrandLbl.Font = Enum.Font.GothamBold; BrandLbl.TextSize = 13; BrandLbl.TextXAlignment = Enum.TextXAlignment.Left; BrandLbl.TextColor3 = T.Accent; BrandLbl.Text = Config.Brand .. " " .. Config.Version; BrandLbl.Parent = Top
local TabBar = Instance.new("Frame"); TabBar.Size = UDim2.new(1, -210, 1, -8); TabBar.Position = UDim2.new(0, 142, 0, 4); TabBar.BackgroundTransparency = 1; TabBar.Parent = Top
local tl = Instance.new("UIListLayout", TabBar); tl.FillDirection = Enum.FillDirection.Horizontal; tl.Padding = UDim.new(0, 5)
local MinBtn = Instance.new("TextButton"); MinBtn.Size = UDim2.new(0, 28, 0, 28); MinBtn.Position = UDim2.new(1, -66, 0.5, -14); MinBtn.BackgroundColor3 = T.Card; MinBtn.Font = Enum.Font.GothamBold; MinBtn.TextColor3 = T.Text; MinBtn.Text = "-"; MinBtn.Parent = Top; corner(MinBtn, 7)
local CloseBtn = Instance.new("TextButton"); CloseBtn.Size = UDim2.new(0, 28, 0, 28); CloseBtn.Position = UDim2.new(1, -34, 0.5, -14); CloseBtn.BackgroundColor3 = T.Card; CloseBtn.Font = Enum.Font.GothamBold; CloseBtn.TextColor3 = T.Accent; CloseBtn.Text = "×"; CloseBtn.Parent = Top; corner(CloseBtn, 7)

local SubBar = Instance.new("ScrollingFrame"); SubBar.Size = UDim2.new(1, -12, 0, 32); SubBar.Position = UDim2.new(0, 6, 0, 52); SubBar.BackgroundColor3 = T.Bar; SubBar.ScrollBarThickness = 0; SubBar.CanvasSize = UDim2.new(0,0,0,0); SubBar.AutomaticCanvasSize = Enum.AutomaticSize.X; SubBar.Parent = Main; corner(SubBar, 8); stroke(SubBar)
local sl = Instance.new("UIListLayout", SubBar); sl.FillDirection = Enum.FillDirection.Horizontal; sl.Padding = UDim.new(0, 6); local sp = Instance.new("UIPadding", SubBar); sp.PaddingLeft = UDim.new(0, 6); sp.PaddingTop = UDim.new(0, 4)

local Body = Instance.new("ScrollingFrame"); Body.Size = UDim2.new(1, -12, 1, -134); Body.Position = UDim2.new(0, 6, 0, 88); Body.BackgroundTransparency = 1; Body.ScrollBarThickness = 4; Body.CanvasSize = UDim2.new(0,0,0,0); Body.AutomaticCanvasSize = Enum.AutomaticSize.Y; Body.Parent = Main
local bl = Instance.new("UIListLayout", Body); bl.Padding = UDim.new(0, 7)

local CmdBar = Instance.new("Frame"); CmdBar.Size = UDim2.new(1, -12, 0, 36); CmdBar.Position = UDim2.new(0, 6, 1, -42); CmdBar.BackgroundColor3 = T.Bar; CmdBar.Parent = Main; corner(CmdBar, 8); stroke(CmdBar)
local CmdBox = Instance.new("TextBox"); CmdBox.Size = UDim2.new(1, -84, 1, -6); CmdBox.Position = UDim2.new(0, 6, 0, 3); CmdBox.BackgroundColor3 = T.Card; CmdBox.PlaceholderText = ";ws 32  |  ;orbit name  |  ;backshots  |  ;stopall"; CmdBox.PlaceholderColor3 = T.Muted; CmdBox.Text = ""; CmdBox.ClearTextOnFocus = false; CmdBox.Font = Enum.Font.Gotham; CmdBox.TextSize = 12; CmdBox.TextColor3 = T.Text; CmdBox.Parent = CmdBar; corner(CmdBox, 6)
local RunBtn = Instance.new("TextButton"); RunBtn.Size = UDim2.new(0, 70, 1, -6); RunBtn.Position = UDim2.new(1, -76, 0, 3); RunBtn.BackgroundColor3 = T.Accent; RunBtn.Font = Enum.Font.GothamBold; RunBtn.TextSize = 12; RunBtn.TextColor3 = Color3.new(1,1,1); RunBtn.Text = "RUN"; RunBtn.Parent = CmdBar; corner(RunBtn, 6)
RunBtn.MouseButton1Click:Connect(function() runCmd(CmdBox.Text) end)
CmdBox.FocusLost:Connect(function(e) if e then runCmd(CmdBox.Text) end end)

local StatsRef, TargetBoxRef = nil, nil
local function clearBody() StatsRef, TargetBoxRef = nil, nil; for _, c in ipairs(Body:GetChildren()) do if not c:IsA("UIListLayout") then c:Destroy() end end end
local function clearSub() for _, c in ipairs(SubBar:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end end
local function card(title)
    local f = Instance.new("Frame"); f.Size = UDim2.new(1, -6, 0, 0); f.AutomaticSize = Enum.AutomaticSize.Y; f.BackgroundColor3 = T.Card; f.Parent = Body; corner(f, 9); stroke(f)
    local p = Instance.new("UIPadding", f); p.PaddingTop = UDim.new(0,9); p.PaddingBottom = UDim.new(0,9); p.PaddingLeft = UDim.new(0,10); p.PaddingRight = UDim.new(0,10)
    local l = Instance.new("UIListLayout", f); l.Padding = UDim.new(0,6)
    local t = Instance.new("TextLabel"); t.Size = UDim2.new(1,0,0,18); t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBold; t.TextSize = 12; t.TextXAlignment = Enum.TextXAlignment.Left; t.TextColor3 = T.Accent; t.Text = title; t.Parent = f
    return f
end
local function btn(p, txt, cb)
    local b = Instance.new("TextButton"); b.Size = UDim2.new(1,0,0,30); b.BackgroundColor3 = T.Bg; b.Font = Enum.Font.GothamMedium; b.TextSize = 12; b.TextColor3 = T.Text; b.Text = txt; b.Parent = p; corner(b, 6); stroke(b); b.MouseButton1Click:Connect(cb); return b
end
local function slider(p, label, minV, maxV, defV, cb)
    local h = Instance.new("Frame"); h.Size = UDim2.new(1,0,0,38); h.BackgroundTransparency = 1; h.Parent = p
    local tl = Instance.new("TextLabel"); tl.Size = UDim2.new(1,0,0,16); tl.BackgroundTransparency = 1; tl.Font = Enum.Font.GothamMedium; tl.TextSize = 11; tl.TextXAlignment = Enum.TextXAlignment.Left; tl.TextColor3 = T.Muted; tl.Text = label .. ": " .. tostring(defV); tl.Parent = h
    local bar = Instance.new("Frame"); bar.Size = UDim2.new(1,0,0,9); bar.Position = UDim2.new(0,0,0,22); bar.BackgroundColor3 = T.Bg; bar.Parent = h; corner(bar, 9)
    local fill = Instance.new("Frame"); fill.Size = UDim2.new(math.clamp((defV-minV)/(maxV-minV),0,1),0,1,0); fill.BackgroundColor3 = T.Accent; fill.Parent = bar; corner(fill, 9)
    local drag = false
    local function upd(x)
        local r = math.clamp((x - bar.AbsolutePosition.X)/math.max(bar.AbsoluteSize.X,1),0,1)
        fill.Size = UDim2.new(r,0,1,0); local v = math.floor((minV + (maxV-minV)*r)*10)/10; tl.Text = label .. ": " .. tostring(v); cb(v)
    end
    bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = true; upd(i.Position.X) end end)
    UserInputService.InputChanged:Connect(function(i) if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i.Position.X) end end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end end)
end

local TabOrder = {"Home", "Social", "Motion", "UI", "Commands"}
local SubOrder = {Home={"Overview"}, Social={"Targets","CopyActions","ChatSpam"}, Motion={"Motion","Protection","FlingGUI"}, UI={"Themes","Visuals"}, Commands={"Reference"}}
local Builders = {
    Home = {Overview = function()
        local s = card("Telemetry"); local sl = Instance.new("TextLabel"); sl.Size = UDim2.new(1,0,0,20); sl.BackgroundTransparency = 1; sl.Font = Enum.Font.GothamBold; sl.TextSize = 12; sl.TextXAlignment = Enum.TextXAlignment.Left; sl.TextColor3 = T.Text; sl.Text = "FPS: -- | Ping: -- ms | Players: " .. #Players:GetPlayers(); sl.Parent = s; StatsRef = sl
        local c = card("DietCoke Quick Actions")
        btn(c, "Copy Discord (" .. Config.Discord .. ")", function() copyText(Config.Discord, "Discord") end)
        btn(c, "Rejoin Server", function() runCmd(";rejoin") end)
        btn(c, "Server Hop", function() runCmd(";hop") end)
        btn(c, "Copy JobId", function() copyText(tostring(game.JobId), "JobId") end)
        btn(c, "Stop All / Reset", function() runCmd(";stopall") end)
    end},
    Social = {
        Targets = function()
            local c = card("Target Selector")
            local tb = Instance.new("TextBox"); tb.Size = UDim2.new(1,0,0,30); tb.BackgroundColor3 = T.Bg; tb.PlaceholderText = "Username / DisplayName..."; tb.Text = State.TargetName; tb.TextColor3 = T.Text; tb.Font = Enum.Font.Gotham; tb.TextSize = 12; tb.Parent = c; corner(tb,6)
            tb:GetPropertyChangedSignal("Text"):Connect(function() State.TargetName = tb.Text end); TargetBoxRef = tb
            btn(c, "Use Nearest Player", function() local p = getNearestPlayer(); if p then State.TargetName = p.Name; tb.Text = p.Name; notify("Selected: " .. p.Name) end end)
            btn(c, "Face Bang (Align)", function() runCmd(";facebang " .. tb.Text) end)
            btn(c, "Backshots (Align)", function() runCmd(";backshots " .. tb.Text) end)
            btn(c, "Backpack (Align)", function() runCmd(";backpack " .. tb.Text) end)
            btn(c, "Orbit Target", function() runCmd(";orbit " .. tb.Text) end)
            btn(c, "Follow Target", function() runCmd(";follow " .. tb.Text) end)
            btn(c, "Teleport To Target", function() runCmd(";tp " .. tb.Text) end)
            btn(c, "Save Target", function() local p = findPlayer(tb.Text) or getNearestPlayer(); if p and not table.find(State.SavedTargets, p.Name) then table.insert(State.SavedTargets, p.Name); notify("Saved " .. p.Name) end end)
            for _, sv in ipairs(State.SavedTargets) do btn(c, "Saved: " .. sv .. " (Lock)", function() State.TargetName = sv; tb.Text = sv end) end
            btn(c, "Stop All Target Actions", function() runCmd(";unweld") end)
        end,
        CopyActions = function()
            local c = card("Copy / Mimic")
            for _, d in ipairs({"Right","Left","Front","Back"}) do btn(c, "Direction: " .. d, function() State.CopyDirection = d end) end
            slider(c, "Distance", 1, 15, State.CopyDistance, function(v) State.CopyDistance = v end)
            btn(c, "Toggle Copy Sync", function() State.CopySync = not State.CopySync; notify("Copy Sync: " .. (State.CopySync and "ON" or "OFF")) end)
            slider(c, "Orbit Radius", 2, 20, State.OrbitRadius, function(v) State.OrbitRadius = v end)
            slider(c, "Orbit Speed", 1, 12, State.OrbitSpeed, function(v) State.OrbitSpeed = v end)
        end,
        ChatSpam = function()
            local c = card("Chat Macro (Anti-Filter)")
            local mb = Instance.new("TextBox"); mb.Size = UDim2.new(1,0,0,30); mb.BackgroundColor3 = T.Bg; mb.Text = State.SpamText; mb.TextColor3 = T.Text; mb.Font = Enum.Font.Gotham; mb.TextSize = 12; mb.Parent = c; corner(mb,6)
            mb:GetPropertyChangedSignal("Text"):Connect(function() State.SpamText = mb.Text end)
            slider(c, "Delay (sec)", 2.5, 10, State.SpamDelay, function(v) State.SpamDelay = v end)
            btn(c, "Send Once", function() sendChat(State.SpamText) end)
            btn(c, "Start / Stop Spam", function()
                State.SpamRunning = not State.SpamRunning; notify("Spam: " .. (State.SpamRunning and "ON" or "OFF"))
                if State.SpamRunning then task.spawn(function() while State.SpamRunning do sendChat(State.SpamText); task.wait(math.max(2.5, State.SpamDelay)) end end) end
            end)
        end,
    },
    Motion = {
        Motion = function()
            local c = card("Movement"); btn(c, "Toggle Noclip", function() runCmd(";noclip") end); btn(c, "Toggle Fly", function() runCmd(";fly") end)
            slider(c, "WalkSpeed", 16, 150, 16, function(v) runCmd(";ws " .. v) end); slider(c, "JumpPower", 50, 200, 50, function(v) runCmd(";jp " .. v) end)
            slider(c, "HipHeight", 0, 12, 0, function(v) runCmd(";hh " .. v) end); slider(c, "Fly Speed", 20, 180, State.FlySpeed, function(v) State.FlySpeed = v end)
            slider(c, "Spin Speed", 0, 40, State.SpinSpeed, function(v) State.SpinSpeed = v end)
        end,
        Protection = function()
            local c = card("Protection & Pill")
            btn(c, "Anti-AFK: " .. (State.AntiAFK and "ON" or "OFF"), function() State.AntiAFK = not State.AntiAFK end)
            btn(c, "Anti-Sit: " .. (State.AntiSit and "ON" or "OFF"), function() State.AntiSit = not State.AntiSit end)
            btn(c, "Toggle Right Pill", function() Pill.Visible = not Pill.Visible end)
            btn(c, "Cycle NEAR Mode", function() State.NearMode = (State.NearMode=="Orbit" and "Face") or (State.NearMode=="Face" and "Back") or "Orbit"; NearBtn.Text = "NEAR • " .. State.NearMode end)
        end,
        FlingGUI = function()
            local c = card("Velocity Fling"); slider(c, "Fling Power", 1000, 25000, State.FlingPower, function(v) State.FlingPower = v end)
            btn(c, "Toggle Spin Fling", function() State.FlingActive = not State.FlingActive end)
        end,
    },
    UI = {
        Themes = function() local c = card("Red Accent Locked"); btn(c, "DietCoke Red Active", function() notify("DietCoke Red active") end) end,
        Visuals = function()
            local c = card("Shaders & Blur")
            for _, m in ipairs({"Off","Realistic","Cinematic","Super"}) do btn(c, "Shader: " .. m, function() applyShader(m) end) end
            slider(c, "Blur", 0, 36, 0, function(v) runCmd(v > 0 and (";blur " .. v) or ";unblur") end)
        end,
    },
    Commands = {Reference = function()
        local c = card("Commands"); local sb = Instance.new("TextBox"); sb.Size = UDim2.new(1,0,0,28); sb.BackgroundColor3 = T.Bg; sb.PlaceholderText = "Search..."; sb.TextColor3 = T.Text; sb.Font = Enum.Font.Gotham; sb.TextSize = 12; sb.Parent = c; corner(sb,6)
        local rows = {}
        for _, it in ipairs(Docs) do local l = Instance.new("TextLabel"); l.Size = UDim2.new(1,0,0,20); l.BackgroundTransparency = 1; l.Font = Enum.Font.GothamMedium; l.TextSize = 11; l.TextXAlignment = Enum.TextXAlignment.Left; l.TextColor3 = T.Muted; l.Text = it.Syntax .. " — " .. it.Desc; l.Parent = c; table.insert(rows, {L=l, K=(it.Syntax.." "..it.Desc):lower()}) end
        sb:GetPropertyChangedSignal("Text"):Connect(function() local q = sb.Text:lower(); for _, r in ipairs(rows) do r.L.Visible = (q=="" or r.K:find(q,1,true)~=nil) end end)
    end},
}

local TabBtns = {}
local function openTab(tabName, subName)
    State.ActiveTab = tabName
    for k, b in pairs(TabBtns) do b.BackgroundColor3 = (k==tabName) and T.Accent or T.Card; b.TextColor3 = (k==tabName) and Color3.new(1,1,1) or T.Text end
    clearSub(); local subs = SubOrder[tabName] or {}; local activeSub = subName or subs[1]; State.ActiveSub = activeSub
    for _, sName in ipairs(subs) do
        local sb = Instance.new("TextButton"); sb.Size = UDim2.new(0,106,1,-8); sb.BackgroundColor3 = (sName==activeSub) and T.Accent or T.Card; sb.Font = Enum.Font.GothamBold; sb.TextSize = 11; sb.TextColor3 = (sName==activeSub) and Color3.new(1,1,1) or T.Text; sb.Text = sName; sb.Parent = SubBar; corner(sb,6)
        sb.MouseButton1Click:Connect(function() openTab(tabName, sName) end)
    end
    clearBody(); local fn = Builders[tabName] and Builders[tabName][activeSub]; if fn then fn() end
end
for _, tName in ipairs(TabOrder) do
    local tb = Instance.new("TextButton"); tb.Size = UDim2.new(0,74,1,0); tb.BackgroundColor3 = T.Card; tb.Font = Enum.Font.GothamBold; tb.TextSize = 11; tb.TextColor3 = T.Text; tb.Text = tName; tb.Parent = TabBar; corner(tb,6)
    TabBtns[tName] = tb; tb.MouseButton1Click:Connect(function() openTab(tName) end)
end

NearBtn.MouseButton1Click:Connect(function()
    local best = getNearestPlayer(); if not best then notify("No player nearby"); return end
    State.TargetName = best.Name; if TargetBoxRef then TargetBoxRef.Text = best.Name end
    if State.NearMode == "Orbit" then State.OrbitTarget = (State.OrbitTarget == best) and nil or best
    elseif State.NearMode == "Face" then State.AlignMode = "Face"; State.FollowTarget = best; State.AlignOffset = Vector3.new(0,0,-2.1)
    else State.AlignMode = "Back"; State.FollowTarget = best; State.AlignOffset = Vector3.new(0,0,2.1) end
end)
ToggleBtn.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)
local mini = false
MinBtn.MouseButton1Click:Connect(function() mini = not mini; SubBar.Visible = not mini; Body.Visible = not mini; CmdBar.Visible = not mini; Main.Size = mini and UDim2.new(0,660,0,54) or UDim2.new(0,660,0,370) end)
UserInputService.InputBegan:Connect(function(i, gp) if not gp and i.KeyCode == Enum.KeyCode.RightShift then Main.Visible = not Main.Visible end end)

-- Module 5: Single Heartbeat Loop
local angle, statsTimer = 0, 0
RunService.Heartbeat:Connect(function(dt)
    statsTimer += dt
    if statsTimer >= 0.5 then
        statsTimer = 0
        if StatsRef and StatsRef.Parent then
            local fps = math.floor(1 / math.max(dt, 0.001))
            local ping = 0; pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
            StatsRef.Text = string.format("FPS: %d | Ping: %d ms | Players: %d", fps, ping, #Players:GetPlayers())
        end
    end
    local root, hum = getRoot(LocalPlayer); if not root or not hum then return end
    if State.AntiSit and hum.Sit then hum.Sit = false end
    if State.Noclip and LocalPlayer.Character then
        for _, p in ipairs(LocalPlayer.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
    end
    if State.Fly then
        local bv = root:FindFirstChild("DC_BV") or Instance.new("BodyVelocity"); bv.Name = "DC_BV"; bv.MaxForce = Vector3.new(1e5,1e5,1e5); bv.Parent = root
        local bg = root:FindFirstChild("DC_BG") or Instance.new("BodyGyro"); bg.Name = "DC_BG"; bg.MaxTorque = Vector3.new(1e5,1e5,1e5); bg.Parent = root
        local move = hum.MoveDirection * State.FlySpeed
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis * State.FlySpeed end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis * State.FlySpeed end
        bv.Velocity = move; bg.CFrame = workspace.CurrentCamera.CFrame
    else clearFly() end
    if State.FlingActive then root.AssemblyAngularVelocity = Vector3.new(0, State.FlingPower, 0) end
    if State.CopySync then
        local tr = getRoot(findPlayer(State.TargetName) or getNearestPlayer())
        if tr then
            local d = State.CopyDistance
            local off = (State.CopyDirection=="Left" and Vector3.new(-d,0,0)) or (State.CopyDirection=="Front" and Vector3.new(0,0,-d)) or (State.CopyDirection=="Back" and Vector3.new(0,0,d)) or Vector3.new(d,0,0)
            root.CFrame = tr.CFrame * CFrame.new(off); return
        end
    end
    if State.OrbitTarget and State.OrbitTarget.Character then
        local tr = State.OrbitTarget.Character:FindFirstChild("HumanoidRootPart")
        if tr then angle += dt * State.OrbitSpeed; local off = Vector3.new(math.cos(angle)*State.OrbitRadius,0,math.sin(angle)*State.OrbitRadius); root.CFrame = CFrame.lookAt(tr.Position+off, tr.Position); return end
    end
    if State.FollowTarget and State.FollowTarget.Character then
        local tr = State.FollowTarget.Character:FindFirstChild("HumanoidRootPart")
        if tr then local off = State.AlignOffset + ((State.AlignMode=="Face" or State.AlignMode=="Back") and Vector3.new(0,0,math.sin(tick()*14)*0.85) or Vector3.zero); root.CFrame = tr.CFrame * CFrame.new(off); return end
    end
    if State.SpinSpeed ~= 0 then root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(State.SpinSpeed * dt * 60), 0) end
end)

LocalPlayer.CharacterRemoving:Connect(function() State.OrbitTarget = nil; State.FollowTarget = nil; State.AlignMode = nil; State.Fly = false end)
openTab("Home")
notify("DietCoke v5.0 RED loaded!")
