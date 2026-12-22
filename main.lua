-- DietCoke Hub | Single-File main.lua (UI + Commands + Themes + Invite)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local DISCORD_INVITE = "https://discord.gg/AJkXtHgY9v"

-- Safe GUI Parent
local GuiParent = (pcall(function() return CoreGui.Name end) and CoreGui) or LocalPlayer:WaitForChild("PlayerGui")
if GuiParent:FindFirstChild("DietCokeUI") then
    GuiParent:FindFirstChild("DietCokeUI"):Destroy()
end

-- Themes
local Themes = {
    Monochrome = {
        Bg = Color3.fromRGB(14, 14, 16),
        Card = Color3.fromRGB(24, 24, 28),
        Accent = Color3.fromRGB(235, 235, 240),
        Text = Color3.fromRGB(245, 245, 248),
        Muted = Color3.fromRGB(145, 145, 155),
        Border = Color3.fromRGB(48, 48, 56),
    },
    Midnight = {
        Bg = Color3.fromRGB(10, 12, 20),
        Card = Color3.fromRGB(18, 22, 36),
        Accent = Color3.fromRGB(130, 160, 255),
        Text = Color3.fromRGB(238, 242, 255),
        Muted = Color3.fromRGB(130, 140, 170),
        Border = Color3.fromRGB(38, 46, 72),
    },
    Sakura = {
        Bg = Color3.fromRGB(20, 14, 18),
        Card = Color3.fromRGB(32, 22, 28),
        Accent = Color3.fromRGB(255, 160, 200),
        Text = Color3.fromRGB(255, 240, 246),
        Muted = Color3.fromRGB(180, 130, 152),
        Border = Color3.fromRGB(70, 42, 56),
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
}

-- Helpers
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

local function notify(msg)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "DietCoke",
            Text = msg,
            Duration = 2.5,
        })
    end)
end

-- Commands
local Commands = {}
local function registerCommand(name, fn)
    Commands[name:lower()] = fn
end

registerCommand("ws", function(args)
    local _, hum = getRoot(LocalPlayer)
    local val = tonumber(args[1])
    if hum and val then hum.WalkSpeed = val; notify("WalkSpeed: " .. val) end
end)

registerCommand("jp", function(args)
    local _, hum = getRoot(LocalPlayer)
    local val = tonumber(args[1])
    if hum and val then hum.UseJumpPower = true; hum.JumpPower = val; notify("JumpPower: " .. val) end
end)

registerCommand("gravity", function(args)
    local val = tonumber(args[1])
    if val then workspace.Gravity = val; notify("Gravity: " .. val) end
end)

registerCommand("noclip", function()
    State.Noclip = not State.Noclip
    notify("Noclip: " .. (State.Noclip and "ON" or "OFF"))
end)

registerCommand("spin", function(args)
    State.SpinSpeed = tonumber(args[1]) or 0
    notify("Spin: " .. State.SpinSpeed)
end)

registerCommand("orbit", function(args)
    if not args[1] then State.OrbitTarget = nil; notify("Orbit stopped"); return end
    local target = findPlayer(args[1])
    if target then State.OrbitTarget = target; notify("Orbiting: " .. target.Name) end
end)

registerCommand("unorbit", function()
    State.OrbitTarget = nil
    notify("Orbit stopped")
end)

registerCommand("blur", function(args)
    local blur = Lighting:FindFirstChild("DietCokeBlur") or Instance.new("BlurEffect")
    blur.Name = "DietCokeBlur"
    blur.Size = tonumber(args[1]) or 16
    blur.Parent = Lighting
end)

registerCommand("unblur", function()
    local blur = Lighting:FindFirstChild("DietCokeBlur")
    if blur then blur:Destroy() end
end)

registerCommand("stopall", function()
    State.Noclip = false
    State.SpinSpeed = 0
    State.OrbitTarget = nil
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

-- Build UI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DietCokeUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 380, 0, 290)
Main.Position = UDim2.new(0.5, -190, 0.5, -145)
Main.BackgroundColor3 = CurrentTheme.Bg
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui

local MainCorner = Instance.new("UICorner", Main)
MainCorner.CornerRadius = UDim.new(0, 12)
local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = CurrentTheme.Border
MainStroke.Thickness = 1

-- Top Bar
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 42)
Header.BackgroundColor3 = CurrentTheme.Card
Header.BorderSizePixel = 0
Header.Parent = Main
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -90, 1, 0)
Title.Position = UDim2.new(0, 14, 0, 0)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextColor3 = CurrentTheme.Text
Title.Text = "DietCoke  •  v1.0"
Title.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -36, 0.5, -14)
CloseBtn.BackgroundColor3 = CurrentTheme.Bg
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.TextColor3 = CurrentTheme.Text
CloseBtn.Text = "×"
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)
CloseBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
end)

-- Command Bar
local CmdBox = Instance.new("TextBox")
CmdBox.Size = UDim2.new(1, -24, 0, 36)
CmdBox.Position = UDim2.new(0, 12, 0, 56)
CmdBox.BackgroundColor3 = CurrentTheme.Card
CmdBox.PlaceholderText = "Command (;ws 28, ;jp 70, ;noclip, ;orbit name, ;stopall)"
CmdBox.PlaceholderColor3 = CurrentTheme.Muted
CmdBox.Text = ""
CmdBox.ClearTextOnFocus = true
CmdBox.Font = Enum.Font.Gotham
CmdBox.TextSize = 13
CmdBox.TextColor3 = CurrentTheme.Text
CmdBox.Parent = Main
Instance.new("UICorner", CmdBox).CornerRadius = UDim.new(0, 8)
local CmdStroke = Instance.new("UIStroke", CmdBox)
CmdStroke.Color = CurrentTheme.Border
CmdStroke.Thickness = 1

CmdBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        runCommand(CmdBox.Text)
    end
end)

-- Quick Action Buttons
local BtnGrid = Instance.new("Frame")
BtnGrid.Size = UDim2.new(1, -24, 0, 110)
BtnGrid.Position = UDim2.new(0, 12, 0, 104)
BtnGrid.BackgroundTransparency = 1
BtnGrid.Parent = Main

local Layout = Instance.new("UIGridLayout", BtnGrid)
Layout.CellSize = UDim2.new(0.48, 0, 0, 32)
Layout.CellPadding = UDim2.new(0.04, 0, 0, 8)

local Buttons = {}
local function makeBtn(label, callback)
    local b = Instance.new("TextButton")
    b.BackgroundColor3 = CurrentTheme.Card
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 13
    b.TextColor3 = CurrentTheme.Text
    b.Text = label
    b.Parent = BtnGrid
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    local st = Instance.new("UIStroke", b)
    st.Color = CurrentTheme.Border
    st.Thickness = 1
    b.MouseButton1Click:Connect(callback)
    table.insert(Buttons, {Btn = b, Stroke = st})
    return b
end

makeBtn("Toggle Noclip", function() runCommand(";noclip") end)
makeBtn("Speed (WS 28)", function() runCommand(";ws 28") end)
makeBtn("Spin (12)", function() runCommand(";spin 12") end)
makeBtn("Stop All / Reset", function() runCommand(";stopall") end)
makeBtn("Blur On", function() runCommand(";blur 14") end)
makeBtn("Copy Discord", function()
    if setclipboard then
        setclipboard(DISCORD_INVITE)
        notify("Discord invite copied!")
    else
        CmdBox.Text = DISCORD_INVITE
        notify("Copy link from command box")
    end
end)

-- Theme Switcher
local ThemeLabel = Instance.new("TextLabel")
ThemeLabel.Size = UDim2.new(1, -24, 0, 18)
ThemeLabel.Position = UDim2.new(0, 12, 0, 224)
ThemeLabel.BackgroundTransparency = 1
ThemeLabel.Font = Enum.Font.GothamMedium
ThemeLabel.TextSize = 12
ThemeLabel.TextXAlignment = Enum.TextXAlignment.Left
ThemeLabel.TextColor3 = CurrentTheme.Muted
ThemeLabel.Text = "Theme (Press RightShift to toggle UI)"
ThemeLabel.Parent = Main

local function applyTheme(t)
    CurrentTheme = t
    Main.BackgroundColor3 = t.Bg
    MainStroke.Color = t.Border
    Header.BackgroundColor3 = t.Card
    Title.TextColor3 = t.Text
    CloseBtn.BackgroundColor3 = t.Bg
    CloseBtn.TextColor3 = t.Text
    CmdBox.BackgroundColor3 = t.Card
    CmdBox.TextColor3 = t.Text
    CmdBox.PlaceholderColor3 = t.Muted
    CmdStroke.Color = t.Border
    ThemeLabel.TextColor3 = t.Muted
    for _, item in ipairs(Buttons) do
        item.Btn.BackgroundColor3 = t.Card
        item.Btn.TextColor3 = t.Text
        item.Stroke.Color = t.Border
    end
end

local ThemeRow = Instance.new("Frame")
ThemeRow.Size = UDim2.new(1, -24, 0, 30)
ThemeRow.Position = UDim2.new(0, 12, 0, 246)
ThemeRow.BackgroundTransparency = 1
ThemeRow.Parent = Main

local TLayout = Instance.new("UIListLayout", ThemeRow)
TLayout.FillDirection = Enum.FillDirection.Horizontal
TLayout.Padding = UDim.new(0, 8)

for name, themeData in pairs(Themes) do
    local tb = Instance.new("TextButton")
    tb.Size = UDim2.new(0, 108, 1, 0)
    tb.BackgroundColor3 = themeData.Card
    tb.Font = Enum.Font.GothamMedium
    tb.TextSize = 12
    tb.TextColor3 = themeData.Text
    tb.Text = name
    tb.Parent = ThemeRow
    Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 6)
    tb.MouseButton1Click:Connect(function()
        applyTheme(themeData)
        notify("Theme: " .. name)
    end)
end

-- Toggle Keybind (RightShift)
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Main.Visible = not Main.Visible
    end
end)

-- Single Heartbeat Loop (No Lag / Cleanup Safe)
local angle = 0
RunService.Heartbeat:Connect(function(dt)
    local root, hum = getRoot(LocalPlayer)
    if not root or not hum then return end

    if State.Noclip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end

    local target = State.OrbitTarget
    if target and target.Character then
        local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
        if tRoot then
            angle += dt * State.OrbitSpeed
            local offset = Vector3.new(
                math.cos(angle) * State.OrbitRadius,
                0,
                math.sin(angle) * State.OrbitRadius
            )
            root.CFrame = CFrame.lookAt(tRoot.Position + offset, tRoot.Position)
            return
        end
    end

    if State.SpinSpeed ~= 0 then
        root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(State.SpinSpeed * dt * 60), 0)
    end
end)

LocalPlayer.CharacterRemoving:Connect(function()
    State.OrbitTarget = nil
end)

notify("DietCoke Loaded! Press RightShift to toggle.")
