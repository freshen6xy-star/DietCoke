-- DietCoke Hub | Final Multi-Tab Build (main.lua)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local DISCORD_INVITE = "https://discord.gg/AJkXtHgY9v"
local VERSION = "DietCoke v2.0 Final"

-- Safe GUI Parent
local GuiParent = (pcall(function() return CoreGui.Name end) and CoreGui) or LocalPlayer:WaitForChild("PlayerGui")
if GuiParent:FindFirstChild("DietCokeHub") then
    GuiParent:FindFirstChild("DietCokeHub"):Destroy()
end

-- Themes (Monochrome default + extras)
local Themes = {
    Monochrome = {
        Bg = Color3.fromRGB(13, 13, 15),
        Sidebar = Color3.fromRGB(18, 18, 21),
        Card = Color3.fromRGB(25, 25, 29),
        Accent = Color3.fromRGB(238, 238, 244),
        Text = Color3.fromRGB(246, 246, 250),
        Muted = Color3.fromRGB(142, 142, 154),
        Border = Color3.fromRGB(46, 46, 54),
    },
    Obsidian = {
        Bg = Color3.fromRGB(9, 10, 12),
        Sidebar = Color3.fromRGB(14, 15, 19),
        Card = Color3.fromRGB(21, 23, 29),
        Accent = Color3.fromRGB(190, 200, 220),
        Text = Color3.fromRGB(238, 242, 248),
        Muted = Color3.fromRGB(125, 134, 150),
        Border = Color3.fromRGB(38, 42, 54),
    },
    Midnight = {
        Bg = Color3.fromRGB(10, 12, 20),
        Sidebar = Color3.fromRGB(14, 18, 30),
        Card = Color3.fromRGB(20, 26, 42),
        Accent = Color3.fromRGB(135, 165, 255),
        Text = Color3.fromRGB(238, 242, 255),
        Muted = Color3.fromRGB(130, 142, 175),
        Border = Color3.fromRGB(42, 52, 82),
    },
    Sakura = {
        Bg = Color3.fromRGB(19, 13, 17),
        Sidebar = Color3.fromRGB(26, 18, 24),
        Card = Color3.fromRGB(36, 24, 32),
        Accent = Color3.fromRGB(255, 165, 205),
        Text = Color3.fromRGB(255, 242, 247),
        Muted = Color3.fromRGB(182, 136, 156),
        Border = Color3.fromRGB(72, 44, 58),
    },
}

local CurrentTheme = Themes.Monochrome

-- State
local State = {
    Prefix = ";",
    Noclip = false,
    SpinSpeed = 0,
    OrbitTarget = nil,
    OrbitRadius = 6,
    OrbitSpeed = 3,
    FollowTarget = nil,
    FlyEnabled = false,
    FlySpeed = 55,
    AntiAFK = true,
    SavedTargets = {},
}

-- Helpers
local function notify(msg)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "DietCoke",
            Text = msg,
            Duration = 2.4,
        })
    end)
end

local function getRoot(plr)
    local char = plr and plr.Character
    if not char then return nil, nil end
    return char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
end

local function findPlayer(query)
    if not query or query == "" then return nil end
    query = query:lower()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Name:lower():sub(1, #query) == query or plr.DisplayName:lower():sub(1, #query) == query then
            return plr
        end
    end
    return nil
end

local function copyInvite()
    if setclipboard then
        setclipboard(DISCORD_INVITE)
        notify("Discord invite copied!")
    else
        notify(DISCORD_INVITE)
    end
end

-- Commands Registry
local Commands = {}
local CommandList = {}

local function registerCommand(name, desc, fn)
    local key = name:lower()
    Commands[key] = fn
    table.insert(CommandList, {Name = ";" .. key, Desc = desc})
end

registerCommand("ws", "Set WalkSpeed (;ws 28)", function(args)
    local _, hum = getRoot(LocalPlayer)
    local val = tonumber(args[1])
    if hum and val then hum.WalkSpeed = val; notify("WalkSpeed: " .. val) end
end)

registerCommand("jp", "Set JumpPower (;jp 70)", function(args)
    local _, hum = getRoot(LocalPlayer)
    local val = tonumber(args[1])
    if hum and val then hum.UseJumpPower = true; hum.JumpPower = val; notify("JumpPower: " .. val) end
end)

registerCommand("gravity", "Set Gravity (;gravity 120)", function(args)
    local val = tonumber(args[1])
    if val then workspace.Gravity = val; notify("Gravity: " .. val) end
end)

registerCommand("noclip", "Toggle Noclip", function()
    State.Noclip = not State.Noclip
    notify("Noclip: " .. (State.Noclip and "ON" or "OFF"))
end)

registerCommand("fly", "Toggle Fly", function()
    State.FlyEnabled = not State.FlyEnabled
    notify("Fly: " .. (State.FlyEnabled and "ON" or "OFF"))
end)

registerCommand("spin", "Spin character (;spin 12)", function(args)
    State.SpinSpeed = tonumber(args[1]) or 0
    notify("Spin: " .. State.SpinSpeed)
end)

registerCommand("orbit", "Orbit player (;orbit name)", function(args)
    if not args[1] then State.OrbitTarget = nil; notify("Orbit stopped"); return end
    local plr = findPlayer(args[1])
    if plr then State.OrbitTarget = plr; notify("Orbiting: " .. plr.Name) end
end)

registerCommand("follow", "Follow player (;follow name)", function(args)
    if not args[1] then State.FollowTarget = nil; notify("Follow stopped"); return end
    local plr = findPlayer(args[1])
    if plr then State.FollowTarget = plr; notify("Following: " .. plr.Name) end
end)

registerCommand("tp", "Teleport to player (;tp name)", function(args)
    local plr = findPlayer(args[1])
    local root = getRoot(LocalPlayer)
    local tRoot = plr and getRoot(plr)
    if root and tRoot then root.CFrame = tRoot.CFrame * CFrame.new(0, 0, -4); notify("TP -> " .. plr.Name) end
end)

registerCommand("blur", "Camera blur (;blur 16)", function(args)
    local blur = Lighting:FindFirstChild("DietCokeBlur") or Instance.new("BlurEffect")
    blur.Name = "DietCokeBlur"
    blur.Size = tonumber(args[1]) or 16
    blur.Parent = Lighting
end)

registerCommand("unblur", "Remove blur", function()
    local blur = Lighting:FindFirstChild("DietCokeBlur")
    if blur then blur:Destroy() end
end)

registerCommand("rejoin", "Rejoin current server", function()
    game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end)

registerCommand("stopall", "Reset all states", function()
    State.Noclip = false
    State.SpinSpeed = 0
    State.OrbitTarget = nil
    State.FollowTarget = nil
    State.FlyEnabled = false
    workspace.Gravity = 196.2
    local _, hum = getRoot(LocalPlayer)
    if hum then hum.WalkSpeed = 16; hum.JumpPower = 50 end
    local blur = Lighting:FindFirstChild("DietCokeBlur")
    if blur then blur:Destroy() end
    notify("All effects reset")
end)

local function runCommand(raw)
    local input = raw:gsub("^%s+", "")
    if input == "" then return end
    if input:sub(1, #State.Prefix) == State.Prefix then
        input = input:sub(#State.Prefix + 1)
    end
    local parts = string.split(input, " ")
    local cmdName = (parts[1] or ""):lower()
    table.remove(parts, 1)
    local fn = Commands[cmdName]
    if fn then task.spawn(fn, parts) else notify("Unknown cmd: " .. cmdName) end
end

-- Anti-AFK
LocalPlayer.Idled:Connect(function()
    if State.AntiAFK then
        local vu = game:GetService("VirtualUser")
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end
end)

-- UI Root
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DietCokeHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 560, 0, 360)
Main.Position = UDim2.new(0.5, -280, 0.5, -180)
Main.BackgroundColor3 = CurrentTheme.Bg
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)
local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = CurrentTheme.Border
MainStroke.Thickness = 1

-- Top Bar
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundColor3 = CurrentTheme.Sidebar
TopBar.BorderSizePixel = 0
TopBar.Parent = Main
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 12)

local BrandLbl = Instance.new("TextLabel")
BrandLbl.Size = UDim2.new(0, 220, 1, 0)
BrandLbl.Position = UDim2.new(0, 14, 0, 0)
BrandLbl.BackgroundTransparency = 1
BrandLbl.Font = Enum.Font.GothamBold
BrandLbl.TextSize = 14
BrandLbl.TextXAlignment = Enum.TextXAlignment.Left
BrandLbl.TextColor3 = CurrentTheme.Text
BrandLbl.Text = VERSION
BrandLbl.Parent = TopBar

local StatsLbl = Instance.new("TextLabel")
StatsLbl.Size = UDim2.new(0, 220, 1, 0)
StatsLbl.Position = UDim2.new(1, -295, 0, 0)
StatsLbl.BackgroundTransparency = 1
StatsLbl.Font = Enum.Font.GothamMedium
StatsLbl.TextSize = 11
StatsLbl.TextXAlignment = Enum.TextXAlignment.Right
StatsLbl.TextColor3 = CurrentTheme.Muted
StatsLbl.Text = "FPS: -- | Ping: -- | Plrs: --"
StatsLbl.Parent = TopBar

local HideBtn = Instance.new("TextButton")
HideBtn.Size = UDim2.new(0, 28, 0, 28)
HideBtn.Position = UDim2.new(1, -68, 0.5, -14)
HideBtn.BackgroundColor3 = CurrentTheme.Card
HideBtn.Font = Enum.Font.GothamBold
HideBtn.TextSize = 13
HideBtn.TextColor3 = CurrentTheme.Text
HideBtn.Text = "-"
HideBtn.Parent = TopBar
Instance.new("UICorner", HideBtn).CornerRadius = UDim.new(0, 7)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -36, 0.5, -14)
CloseBtn.BackgroundColor3 = CurrentTheme.Card
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.TextColor3 = CurrentTheme.Text
CloseBtn.Text = "×"
CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 7)

-- Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 142, 1, -50)
Sidebar.Position = UDim2.new(0, 8, 0, 46)
Sidebar.BackgroundColor3 = CurrentTheme.Sidebar
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)
local SideStroke = Instance.new("UIStroke", Sidebar)
SideStroke.Color = CurrentTheme.Border
SideStroke.Thickness = 1

local SideList = Instance.new("UIListLayout", Sidebar)
SideList.Padding = UDim.new(0, 5)
local SidePad = Instance.new("UIPadding", Sidebar)
SidePad.PaddingTop = UDim.new(0, 8)
SidePad.PaddingLeft = UDim.new(0, 8)
SidePad.PaddingRight = UDim.new(0, 8)

-- Content Area
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -166, 1, -50)
Content.Position = UDim2.new(0, 158, 0, 46)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Pages = {}
local NavButtons = {}
local ThemedCards = {}
local ThemedStrokes = {}
local ThemedTexts = {}

local function registerThemeRef(card, stroke, text)
    if card then table.insert(ThemedCards, card) end
    if stroke then table.insert(ThemedStrokes, stroke) end
    if text then table.insert(ThemedTexts, text) end
end

local function createPage(name)
    local p = Instance.new("ScrollingFrame")
    p.Name = name
    p.Size = UDim2.new(1, 0, 1, 0)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = 4
    p.CanvasSize = UDim2.new(0, 0, 0, 0)
    p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.Visible = false
    p.Parent = Content

    local layout = Instance.new("UIListLayout", p)
    layout.Padding = UDim.new(0, 8)
    Pages[name] = p
    return p
end

local function switchPage(name)
    for k, page in pairs(Pages) do
        page.Visible = (k == name)
    end
    for k, btn in pairs(NavButtons) do
        btn.BackgroundColor3 = (k == name) and CurrentTheme.Card or CurrentTheme.Sidebar
        btn.TextColor3 = (k == name) and CurrentTheme.Accent or CurrentTheme.Muted
    end
end

local function makeSection(parent, title)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -6, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = CurrentTheme.Card
    card.BorderSizePixel = 0
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    local st = Instance.new("UIStroke", card)
    st.Color = CurrentTheme.Border
    st.Thickness = 1

    local pad = Instance.new("UIPadding", card)
    pad.PaddingTop = UDim.new(0, 10)
    pad.PaddingBottom = UDim.new(0, 10)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)

    local list = Instance.new("UIListLayout", card)
    list.Padding = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 18)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = CurrentTheme.Text
    lbl.Text = title
    lbl.Parent = card

    registerThemeRef(card, st, lbl)
    return card
end

local function makeButton(parent, text, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 32)
    b.BackgroundColor3 = CurrentTheme.Bg
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 12
    b.TextColor3 = CurrentTheme.Text
    b.Text = text
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    local st = Instance.new("UIStroke", b)
    st.Color = CurrentTheme.Border
    st.Thickness = 1
    b.MouseButton1Click:Connect(cb)
    registerThemeRef(b, st, b)
    return b
end

local function makeSlider(parent, labelText, minV, maxV, defaultV, onChange)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 40)
    holder.BackgroundTransparency = 1
    holder.Parent = parent

    local top = Instance.new("TextLabel")
    top.Size = UDim2.new(1, 0, 0, 16)
    top.BackgroundTransparency = 1
    top.Font = Enum.Font.GothamMedium
    top.TextSize = 11
    top.TextXAlignment = Enum.TextXAlignment.Left
    top.TextColor3 = CurrentTheme.Muted
    top.Text = string.format("%s: %s", labelText, tostring(defaultV))
    top.Parent = holder

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 0, 10)
    bar.Position = UDim2.new(0, 0, 0, 22)
    bar.BackgroundColor3 = CurrentTheme.Bg
    bar.Parent = holder
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local ratio = math.clamp((defaultV - minV) / (maxV - minV), 0, 1)
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(ratio, 0, 1, 0)
    fill.BackgroundColor3 = CurrentTheme.Accent
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local dragging = false
    local function updateFromX(x)
        local r = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        fill.Size = UDim2.new(r, 0, 1, 0)
        local val = math.floor((minV + (maxV - minV) * r) * 10) / 10
        top.Text = string.format("%s: %s", labelText, tostring(val))
        onChange(val)
    end

    bar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateFromX(inp.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            updateFromX(inp.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    registerThemeRef(bar, nil, top)
end

-- Build Pages
local HomePage = createPage("Home")
local TargetsPage = createPage("Targets")
local MotionPage = createPage("Motion")
local VisualsPage = createPage("Visuals")
local CommandsPage = createPage("Commands")
local ThemesPage = createPage("Themes")

-- Sidebar Nav Buttons
local TabOrder = {"Home", "Targets", "Motion", "Visuals", "Commands", "Themes"}
for _, tabName in ipairs(TabOrder) do
    local nb = Instance.new("TextButton")
    nb.Size = UDim2.new(1, 0, 0, 32)
    nb.BackgroundColor3 = CurrentTheme.Sidebar
    nb.Font = Enum.Font.GothamMedium
    nb.TextSize = 12
    nb.TextColor3 = CurrentTheme.Muted
    nb.Text = tabName
    nb.Parent = Sidebar
    Instance.new("UICorner", nb).CornerRadius = UDim.new(0, 7)
    nb.MouseButton1Click:Connect(function() switchPage(tabName) end)
    NavButtons[tabName] = nb
end

-- Home Content
local HomeSec = makeSection(HomePage, "DietCoke Hub")
makeButton(HomeSec, "Copy Discord Invite (" .. DISCORD_INVITE .. ")", copyInvite)
makeButton(HomeSec, "Reset All / Stop All", function() runCommand(";stopall") end)
makeButton(HomeSec, "Rejoin Server", function() runCommand(";rejoin") end)

-- Targets Content
local TargetSec = makeSection(TargetsPage, "Target Selector & Actions")
local TargetBox = Instance.new("TextBox")
TargetBox.Size = UDim2.new(1, 0, 0, 30)
TargetBox.BackgroundColor3 = CurrentTheme.Bg
TargetBox.PlaceholderText = "Enter username / display name..."
TargetBox.PlaceholderColor3 = CurrentTheme.Muted
TargetBox.Text = ""
TargetBox.Font = Enum.Font.Gotham
TargetBox.TextSize = 12
TargetBox.TextColor3 = CurrentTheme.Text
TargetBox.Parent = TargetSec
Instance.new("UICorner", TargetBox).CornerRadius = UDim.new(0, 6)

makeButton(TargetSec, "Orbit Target", function() runCommand(";orbit " .. TargetBox.Text) end)
makeButton(TargetSec, "Follow Target", function() runCommand(";follow " .. TargetBox.Text) end)
makeButton(TargetSec, "Teleport To Target", function() runCommand(";tp " .. TargetBox.Text) end)
makeButton(TargetSec, "Stop Orbit & Follow", function()
    State.OrbitTarget = nil
    State.FollowTarget = nil
    notify("Target actions stopped")
end)

makeSlider(TargetSec, "Orbit Radius", 2, 20, State.OrbitRadius, function(v) State.OrbitRadius = v end)
makeSlider(TargetSec, "Orbit Speed", 1, 12, State.OrbitSpeed, function(v) State.OrbitSpeed = v end)

-- Motion Content
local MotionSec = makeSection(MotionPage, "Movement & Controls")
makeButton(MotionSec, "Toggle Noclip", function() runCommand(";noclip") end)
makeButton(MotionSec, "Toggle Fly", function() runCommand(";fly") end)
makeSlider(MotionSec, "WalkSpeed", 16, 120, 16, function(v) runCommand(";ws " .. v) end)
makeSlider(MotionSec, "JumpPower", 50, 180, 50, function(v) runCommand(";jp " .. v) end)
makeSlider(MotionSec, "Spin Speed", 0, 35, 0, function(v) State.SpinSpeed = v end)
makeSlider(MotionSec, "Fly Speed", 20, 150, State.FlySpeed, function(v) State.FlySpeed = v end)

-- Visuals Content
local VisSec = makeSection(VisualsPage, "Camera & Post-FX")
makeSlider(VisSec, "Blur Size", 0, 36, 0, function(v)
    if v <= 0 then runCommand(";unblur") else runCommand(";blur " .. v) end
end)
makeButton(VisSec, "Clear Camera Effects", function() runCommand(";unblur") end)

-- Commands Content
local CmdSec = makeSection(CommandsPage, "Command Bar & Reference")
local CmdInput = Instance.new("TextBox")
CmdInput.Size = UDim2.new(1, 0, 0, 32)
CmdInput.BackgroundColor3 = CurrentTheme.Bg
CmdInput.PlaceholderText = "Run command (;ws 32, ;orbit name, ;noclip, ;stopall)"
CmdInput.PlaceholderColor3 = CurrentTheme.Muted
CmdInput.Text = ""
CmdInput.ClearTextOnFocus = true
CmdInput.Font = Enum.Font.Gotham
CmdInput.TextSize = 12
CmdInput.TextColor3 = CurrentTheme.Text
CmdInput.Parent = CmdSec
Instance.new("UICorner", CmdInput).CornerRadius = UDim.new(0, 6)
CmdInput.FocusLost:Connect(function(enter)
    if enter then runCommand(CmdInput.Text) end
end)

for _, item in ipairs(CommandList) do
    local row = Instance.new("TextLabel")
    row.Size = UDim2.new(1, 0, 0, 20)
    row.BackgroundTransparency = 1
    row.Font = Enum.Font.GothamMedium
    row.TextSize = 11
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.TextColor3 = CurrentTheme.Muted
    row.Text = string.format("%s  —  %s", item.Name, item.Desc)
    row.Parent = CmdSec
end

-- Themes Content
local ThemeSec = makeSection(ThemesPage, "Themes")
local function applyTheme(t)
    CurrentTheme = t
    Main.BackgroundColor3 = t.Bg
    MainStroke.Color = t.Border
    TopBar.BackgroundColor3 = t.Sidebar
    Sidebar.BackgroundColor3 = t.Sidebar
    SideStroke.Color = t.Border
    BrandLbl.TextColor3 = t.Text
    StatsLbl.TextColor3 = t.Muted
    HideBtn.BackgroundColor3 = t.Card
    CloseBtn.BackgroundColor3 = t.Card
    for _, c in ipairs(ThemedCards) do c.BackgroundColor3 = t.Card end
    for _, s in ipairs(ThemedStrokes) do s.Color = t.Border end
    for _, tx in ipairs(ThemedTexts) do
        if tx:IsA("TextLabel") or tx:IsA("TextButton") then
            tx.TextColor3 = t.Text
        end
    end
    switchPage("Themes")
end

for tName, tData in pairs(Themes) do
    makeButton(ThemeSec, "Apply Theme: " .. tName, function()
        applyTheme(tData)
        notify("Theme: " .. tName)
    end)
end

-- TopBar Controls
local minimized = false
HideBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    Sidebar.Visible = not minimized
    Content.Visible = not minimized
    Main.Size = minimized and UDim2.new(0, 560, 0, 42) or UDim2.new(0, 560, 0, 360)
end)

CloseBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
end)

UserInputService.InputBegan:Connect(function(inp, gp)
    if not gp and inp.KeyCode == Enum.KeyCode.RightShift then
        Main.Visible = not Main.Visible
    end
end)

-- Single Heartbeat Loop (Stats + Motion + Orbit/Follow)
local angle = 0
local statsTimer = 0
RunService.Heartbeat:Connect(function(dt)
    statsTimer += dt
    if statsTimer >= 0.5 then
        statsTimer = 0
        local fps = math.floor(1 / math.max(dt, 0.001))
        local ping = 0
        pcall(function()
            ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        StatsLbl.Text = string.format("FPS: %d | Ping: %d | Plrs: %d", fps, ping, #Players:GetPlayers())
    end

    local root, hum = getRoot(LocalPlayer)
    if not root or not hum then return end

    if State.Noclip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end

    if State.FlyEnabled then
        local cam = workspace.CurrentCamera
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end
        root.AssemblyLinearVelocity = move.Magnitude > 0 and (move.Unit * State.FlySpeed) or Vector3.zero
    end

    if State.OrbitTarget and State.OrbitTarget.Character then
        local tRoot = State.OrbitTarget.Character:FindFirstChild("HumanoidRootPart")
        if tRoot then
            angle += dt * State.OrbitSpeed
            local offset = Vector3.new(math.cos(angle) * State.OrbitRadius, 0, math.sin(angle) * State.OrbitRadius)
            root.CFrame = CFrame.lookAt(tRoot.Position + offset, tRoot.Position)
            return
        end
    end

    if State.FollowTarget and State.FollowTarget.Character then
        local tRoot = State.FollowTarget.Character:FindFirstChild("HumanoidRootPart")
        if tRoot then
            root.CFrame = tRoot.CFrame * CFrame.new(0, 0, 4)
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
end)

switchPage("Home")
notify("DietCoke v2.0 Final loaded! (RightShift to toggle)")
