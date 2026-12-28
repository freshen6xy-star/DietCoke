-- DIETCOKE Hub (Glass/Gradient Polish, Vector-Slot Icons, Right-Upper Rail, Delayless)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local TeleportService = game:GetService("TeleportService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local oldGui = PlayerGui:FindFirstChild("DietCoke_Hub")
if oldGui then oldGui:Destroy() end

-- Swap these rbxassetid slots with your own red/monochrome icons anytime
local Icons = {
	Home     = "rbxassetid://10723407389",
	Anim     = "rbxassetid://10734934585",
	Grav     = "rbxassetid://10734962068",
	Mod      = "rbxassetid://10734982144",
	Rag      = "rbxassetid://10734976739",
	Tool     = "rbxassetid://10735051606",
	Voice    = "rbxassetid://10723434711",
	Opt      = "rbxassetid://10734950309",
	Brand    = "rbxassetid://139175707588865",
}

local Theme = {
	Bg = Color3.fromRGB(11, 10, 13),
	GlassTop = Color3.fromRGB(28, 16, 20),
	GlassBot = Color3.fromRGB(9, 8, 11),
	Card = Color3.fromRGB(22, 18, 22),
	Accent = Color3.fromRGB(225, 34, 60),
	AccentBright = Color3.fromRGB(255, 92, 118),
	AccentDark = Color3.fromRGB(92, 15, 27),
	Text = Color3.fromRGB(246, 244, 248),
	Muted = Color3.fromRGB(160, 154, 166),
}

local State = {
	Target = nil,
	Prefix = ";",
	TopBarFixed = true,
	Spamming = false,
	SpamMessage = "DietCoke",
	WalkSpeed = 16,
	SpeedOn = false,
	Noclip = false,
	FlyOn = false,
	FlyMode = "Glide",
	AntiVoid = false,
	AntiFling = false,
	AntiAFK = true,
	AntiSit = false,
	ActiveTab = "Home",
	NearAction = "Face Bang",
	SpinConn = nil,
	OrbitConn = nil,
}

local function corner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = inst
	return c
end

local function glassBg(frame, rot)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.GlassTop),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(16, 13, 17)),
		ColorSequenceKeypoint.new(1, Theme.GlassBot),
	})
	g.Rotation = rot or 135
	g.Parent = frame
	return g
end

local function glowStroke(frame, thickness, rot)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness or 1.35
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = frame

	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.AccentBright),
		ColorSequenceKeypoint.new(0.45, Theme.Accent),
		ColorSequenceKeypoint.new(1, Theme.AccentDark),
	})
	g.Rotation = rot or 45
	g.Parent = s
	return s, g
end

local function polishBtn(btn, isActive)
	local scale = Instance.new("UIScale")
	scale.Scale = 1
	scale.Parent = btn

	local st, gr = glowStroke(btn, isActive and 1.4 or 0.9, 35)
	st.Transparency = isActive and 0.05 or 0.55

	btn.MouseEnter:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Quint), { Scale = 1.03 }):Play()
		TweenService:Create(st, TweenInfo.new(0.12), { Transparency = 0.08 }):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.14, Enum.EasingStyle.Quint), { Scale = 1 }):Play()
		TweenService:Create(st, TweenInfo.new(0.14), { Transparency = isActive and 0.05 or 0.55 }):Play()
	end)
	btn.MouseButton1Down:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.07), { Scale = 0.96 }):Play()
	end)
	btn.MouseButton1Up:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Back), { Scale = 1.03 }):Play()
	end)
	return st, gr
end

local function makeDraggable(frame, handle, lockCheck)
	handle = handle or frame
	local dragging, dragInput, dragStart, startPos
	handle.InputBegan:Connect(function(input)
		if lockCheck and lockCheck() then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local d = input.Position - startInput
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

local function getChar(plr) return (plr or LocalPlayer).Character end
local function getHum(plr)
	local c = getChar(plr)
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function getRoot(plr)
	local c = getChar(plr)
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function chatSend(msg)
	if not msg or msg == "" then return end
	pcall(function()
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			local ch = TextChatService.TextChannels:FindFirstChild("RBXGeneral")
			if ch then ch:SendAsync(msg) end
		else
			local ev = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
			if ev and ev:FindFirstChild("SayMessageRequest") then
				ev.SayMessageRequest:FireServer(msg, "All")
			end
		end
	end)
end

local function findPlayer(query)
	if not query or query == "" then return nil end
	query = string.lower(query)
	for _, p in ipairs(Players:GetPlayers()) do
		if string.find(string.lower(p.Name), query, 1, true)
			or string.find(string.lower(p.DisplayName), query, 1, true) then
			return p
		end
	end
	return nil
end

local function nearestPlayer()
	local r = getRoot()
	if not r then return nil end
	local best, dist = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then
			local tr = getRoot(p)
			if tr then
				local d = (tr.Position - r.Position).Magnitude
				if d < dist then dist, best = d, p end
			end
		end
	end
	return best
end

-- Root Gui
local Gui = Instance.new("ScreenGui")
Gui.Name = "DietCoke_Hub"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = PlayerGui

-- Top Capsule
local TopCapsule = Instance.new("Frame")
TopCapsule.AnchorPoint = Vector2.new(1, 0)
TopCapsule.Size = UDim2.new(0, 310, 0, 36)
TopCapsule.Position = UDim2.new(1, -14, 0, 8)
TopCapsule.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TopCapsule.BackgroundTransparency = 0.08
TopCapsule.Parent = Gui
corner(TopCapsule, 12)
glassBg(TopCapsule, 90)
glowStroke(TopCapsule, 1.3, 20)
makeDraggable(TopCapsule)

local TopText = Instance.new("TextLabel")
TopText.Size = UDim2.new(1, -92, 1, 0)
TopText.Position = UDim2.new(0, 12, 0, 0)
TopText.BackgroundTransparency = 1
TopText.Font = Enum.Font.GothamBold
TopText.TextSize = 11
TopText.TextColor3 = Theme.Text
TopText.TextXAlignment = Enum.TextXAlignment.Left
TopText.Text = "DIETCOKE  |  --:--"
TopText.Parent = TopCapsule

local ToggleMainBtn = Instance.new("TextButton")
ToggleMainBtn.Size = UDim2.new(0, 76, 0, 24)
ToggleMainBtn.Position = UDim2.new(1, -84, 0.5, -12)
ToggleMainBtn.BackgroundColor3 = Theme.Accent
ToggleMainBtn.Font = Enum.Font.GothamBold
ToggleMainBtn.TextSize = 10
ToggleMainBtn.TextColor3 = Theme.Text
ToggleMainBtn.Text = "HUB"
ToggleMainBtn.Parent = TopCapsule
corner(ToggleMainBtn, 8)
polishBtn(ToggleMainBtn, true)

-- Near Floating Pill
local NearPill = Instance.new("TextButton")
NearPill.Size = UDim2.new(0, 174, 0, 36)
NearPill.Position = UDim2.new(0.58, 0, 0.24, 0)
NearPill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
NearPill.BackgroundTransparency = 0.08
NearPill.Font = Enum.Font.GothamBold
NearPill.TextSize = 11
NearPill.TextColor3 = Theme.Text
NearPill.Text = "NEAR - " .. State.NearAction
NearPill.Parent = Gui
corner(NearPill, 11)
glassBg(NearPill, 120)
polishBtn(NearPill, true)
makeDraggable(NearPill)

-- Right-Upper Icon Sidebar (Home + 7 Modules)
local SideRail = Instance.new("Frame")
SideRail.Name = "RightUpperSidebar"
SideRail.AnchorPoint = Vector2.new(1, 0)
SideRail.Size = UDim2.new(0, 62, 0, 356)
SideRail.Position = UDim2.new(1, -10, 0, 54)
SideRail.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SideRail.BackgroundTransparency = 0.06
SideRail.Parent = Gui
corner(SideRail, 16)
glassBg(SideRail, 180)
local _, railGrad = glowStroke(SideRail, 1.4, 90)
makeDraggable(SideRail)

local RailList = Instance.new("UIListLayout")
RailList.Padding = UDim.new(0, 6)
RailList.HorizontalAlignment = Enum.HorizontalAlignment.Center
RailList.Parent = SideRail

local RailPad = Instance.new("UIPadding")
RailPad.PaddingTop = UDim.new(0, 8)
RailPad.PaddingBottom = UDim.new(0, 8)
RailPad.Parent = SideRail

-- Main Glass Window
local MainWindow = Instance.new("Frame")
MainWindow.AnchorPoint = Vector2.new(0.5, 0.5)
MainWindow.Size = UDim2.new(0, 560, 0, 356)
MainWindow.Position = UDim2.new(0.5, -26, 0.5, 16)
MainWindow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
MainWindow.BackgroundTransparency = 0.06
MainWindow.Parent = Gui
corner(MainWindow, 16)
glassBg(MainWindow, 145)
glowStroke(MainWindow, 1.5, 45)
makeDraggable(MainWindow, MainWindow, function() return State.TopBarFixed end)

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TitleBar.BackgroundTransparency = 0.12
TitleBar.Parent = MainWindow
corner(TitleBar, 16)
glassBg(TitleBar, 90)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0.55, 0, 1, 0)
TitleLabel.Position = UDim2.new(0, 14, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 13
TitleLabel.TextColor3 = Theme.Text
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Text = "DIETCOKE  •  HOME"
TitleLabel.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -36, 0.5, -13)
CloseBtn.BackgroundColor3 = Theme.Accent
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 11
CloseBtn.TextColor3 = Theme.Text
CloseBtn.Text = "X"
CloseBtn.Parent = TitleBar
corner(CloseBtn, 13)
polishBtn(CloseBtn, true)

local TabStrip = Instance.new("ScrollingFrame")
TabStrip.Size = UDim2.new(1, -20, 0, 30)
TabStrip.Position = UDim2.new(0, 10, 0, 48)
TabStrip.BackgroundTransparency = 1
TabStrip.ScrollBarThickness = 2
TabStrip.CanvasSize = UDim2.new(0, 620, 0, 0)
TabStrip.Parent = MainWindow

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 6)
TabLayout.Parent = TabStrip

local ContentScroll = Instance.new("ScrollingFrame")
ContentScroll.Size = UDim2.new(1, -20, 1, -88)
ContentScroll.Position = UDim2.new(0, 10, 0, 82)
ContentScroll.BackgroundTransparency = 1
ContentScroll.ScrollBarThickness = 3
ContentScroll.ScrollBarImageColor3 = Theme.Accent
ContentScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ContentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
ContentScroll.Parent = MainWindow

local ContentList = Instance.new("UIListLayout")
ContentList.Padding = UDim.new(0, 8)
ContentList.Parent = ContentScroll

-- Command Drawer
local Drawer = Instance.new("Frame")
Drawer.Size = UDim2.new(0, 330, 0, 290)
Drawer.Position = UDim2.new(0.10, 0, 0.5, -145)
Drawer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Drawer.BackgroundTransparency = 0.06
Drawer.Visible = false
Drawer.Parent = Gui
corner(Drawer, 14)
glassBg(Drawer, 135)
glowStroke(Drawer, 1.4, 30)
makeDraggable(Drawer)

local CmdBox = Instance.new("TextBox")
CmdBox.Size = UDim2.new(1, -88, 0, 32)
CmdBox.Position = UDim2.new(0, 10, 0, 10)
CmdBox.BackgroundColor3 = Theme.Card
CmdBox.Font = Enum.Font.GothamMedium
CmdBox.TextSize = 11
CmdBox.TextColor3 = Theme.Text
CmdBox.PlaceholderText = ";tp  ;bring  ;view  ;ws  ;jp  ;noclip  ;spin  ;orbit"
CmdBox.Text = ""
CmdBox.ClearTextOnFocus = false
CmdBox.Parent = Drawer
corner(CmdBox, 8)

local RunCmdBtn = Instance.new("TextButton")
RunCmdBtn.Size = UDim2.new(0, 62, 0, 32)
RunCmdBtn.Position = UDim2.new(1, -72, 0, 10)
RunCmdBtn.BackgroundColor3 = Theme.Accent
RunCmdBtn.Font = Enum.Font.GothamBold
RunCmdBtn.TextSize = 11
RunCmdBtn.TextColor3 = Theme.Text
RunCmdBtn.Text = "RUN"
RunCmdBtn.Parent = Drawer
corner(RunCmdBtn, 8)
polishBtn(RunCmdBtn, true)

local DrawerScroll = Instance.new("ScrollingFrame")
DrawerScroll.Size = UDim2.new(1, -20, 1, -54)
DrawerScroll.Position = UDim2.new(0, 10, 0, 48)
DrawerScroll.BackgroundTransparency = 1
DrawerScroll.ScrollBarThickness = 3
DrawerScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
DrawerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
DrawerScroll.Parent = Drawer

local DrawerLayout = Instance.new("UIListLayout")
DrawerLayout.Padding = UDim.new(0, 5)
DrawerLayout.Parent = DrawerScroll

-- Engine
local function clearLoops()
	if State.SpinConn then State.SpinConn:Disconnect() State.SpinConn = nil end
	if State.OrbitConn then State.OrbitConn:Disconnect() State.OrbitConn = nil end
end

local function performAction(name)
	local r, h = getRoot(), getHum()
	local t = State.Target or nearestPlayer()
	local tr = t and getRoot(t)

	if name == "Spectate" and t and getHum(t) then
		workspace.CurrentCamera.CameraSubject = getHum(t)
		return
	end
	if name == "Unview" and h then
		workspace.CurrentCamera.CameraSubject = h
		return
	end
	if not r or not tr then return end

	if name == "Fling" then
		clearLoops()
		r.CFrame = tr.CFrame
		r.AssemblyAngularVelocity = Vector3.new(0, 9999, 0)
	elseif name == "Spin" then
		clearLoops()
		State.SpinConn = RunService.Heartbeat:Connect(function()
			local nr, ntr = getRoot(), getRoot(t)
			if nr and ntr then nr.CFrame = ntr.CFrame * CFrame.Angles(0, tick() * 14, 0) end
		end)
	elseif name == "Orbit" then
		clearLoops()
		State.OrbitConn = RunService.Heartbeat:Connect(function()
			local nr, ntr = getRoot(), getRoot(t)
			if nr and ntr then
				local a = tick() * 4
				nr.CFrame = CFrame.new(ntr.Position + Vector3.new(math.cos(a) * 4, 0, math.sin(a) * 4), ntr.Position)
			end
		end)
	else
		State.NearAction = name
		NearPill.Text = "NEAR - " .. name
		r.CFrame = tr.CFrame * CFrame.new(0, 0, 2.4)
	end
end

local function executeCommand(raw)
	local line = string.match(raw or "", "^%s*(.-)%s*$")
	if line == "" then return end
	if string.sub(line, 1, 1) == State.Prefix then line = string.sub(line, 2) end
	local p = string.split(line, " ")
	local cmd, arg = string.lower(p[1] or ""), p[2]
	local r, h = getRoot(), getHum()

	if cmd == "tp" or cmd == "to" or cmd == "goto" then
		local pl = findPlayer(arg) or State.Target
		if r and pl and getRoot(pl) then r.CFrame = getRoot(pl).CFrame * CFrame.new(0, 0, 3) end
	elseif cmd == "bring" then
		local pl = findPlayer(arg) or State.Target
		if r and pl and getRoot(pl) then getRoot(pl).CFrame = r.CFrame * CFrame.new(0, 0, -3) end
	elseif cmd == "view" then
		local pl = findPlayer(arg) or State.Target
		if pl and getHum(pl) then workspace.CurrentCamera.CameraSubject = getHum(pl) end
	elseif cmd == "unview" and h then
		workspace.CurrentCamera.CameraSubject = h
	elseif cmd == "ws" and h and tonumber(arg) then
		State.WalkSpeed = tonumber(arg) State.SpeedOn = true h.WalkSpeed = State.WalkSpeed
	elseif cmd == "jp" and h and tonumber(arg) then
		h.UseJumpPower = true h.JumpPower = tonumber(arg)
	elseif cmd == "noclip" then
		State.Noclip = not State.Noclip
	elseif cmd == "re" or cmd == "reset" then
		if h then h.Health = 0 end
	elseif cmd == "spin" then performAction("Spin")
	elseif cmd == "unspin" or cmd == "unorbit" then clearLoops()
	elseif cmd == "orbit" then performAction("Orbit")
	elseif cmd == "copyname" and State.Target and setclipboard then setclipboard(State.Target.Name)
	elseif cmd == "copydisp" and State.Target and setclipboard then setclipboard(State.Target.DisplayName)
	elseif cmd == "copypos" and r and setclipboard then setclipboard(tostring(r.Position))
	end
end

-- Content Builders
local function clearContent()
	for _, ch in ipairs(ContentScroll:GetChildren()) do
		if not ch:IsA("UIListLayout") then ch:Destroy() end
	end
end

local function makeCard(title, h)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -6, 0, h or 96)
	f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	f.BackgroundTransparency = 0.1
	f.Parent = ContentScroll
	corner(f, 12)
	glassBg(f, 120)
	glowStroke(f, 1, 45)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -16, 0, 24)
	lbl.Position = UDim2.new(0, 10, 0, 4)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextColor3 = Theme.Text
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = title
	lbl.Parent = f
	return f
end

local function makeTile(parent, text, pos, size, cb, active)
	local b = Instance.new("TextButton")
	b.Position = pos
	b.Size = size
	b.BackgroundColor3 = active and Theme.Accent or Theme.Card
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.TextColor3 = Theme.Text
	b.Text = text
	b.Parent = parent
	corner(b, 8)
	polishBtn(b, active)
	b.MouseButton1Click:Connect(cb)
	return b
end

local function renderTab(tab)
	State.ActiveTab = tab
	TitleLabel.Text = "DIETCOKE  •  " .. tab
	clearContent()

	if tab == "Home" then
		local c1 = makeCard("Operator", 76)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, -20, 0, 28)
		l.Position = UDim2.new(0, 10, 0, 32)
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.GothamBold
		l.TextSize = 13
		l.TextColor3 = Theme.Text
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.Text = LocalPlayer.DisplayName .. "  (@" .. LocalPlayer.Name .. ")"
		l.Parent = c1

		local c2 = makeCard("Quick Actions", 72)
		makeTile(c2, "Rejoin", UDim2.new(0, 10, 0, 34), UDim2.new(0.32, -8, 0, 28), function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end)
		makeTile(c2, "Server Hop", UDim2.new(0.34, 0, 0, 34), UDim2.new(0.32, -8, 0, 28), function()
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		end)
		makeTile(c2, "Copy Discord", UDim2.new(0.68, 0, 0, 34), UDim2.new(0.32, -10, 0, 28), function()
			if setclipboard then setclipboard("discord.gg/dietcoke") end
		end)

	elseif tab == "Main" then
		local c = makeCard("Target World Actions", 204)
		local acts = {
			"Face Bang", "Backshots", "Headsit", "Kiss", "Backpack", "Headpat",
			"Propose", "Loot", "Hug", "Chest Lube", "Spectate", "Fling",
			"Spin", "Orbit", "Unview", "Clear"
		}
		for i, a in ipairs(acts) do
			local col = (i - 1) % 4
			local row = math.floor((i - 1) / 4)
			makeTile(c, a, UDim2.new(col / 4, 8, 0, 34 + row * 38), UDim2.new(0.25, -10, 0, 30), function()
				if a == "Clear" then clearLoops() else performAction(a) end
			end)
		end

	elseif tab == "Move" then
		local c = makeCard("Movement & Modes", 132)
		makeTile(c, State.SpeedOn and "Speed: ON" or "Speed: OFF", UDim2.new(0, 10, 0, 34), UDim2.new(0.48, -12, 0, 30), function()
			State.SpeedOn = not State.SpeedOn
			local h = getHum()
			if h then h.WalkSpeed = State.SpeedOn and 36 or 16 end
			renderTab("Move")
		end, State.SpeedOn)
		makeTile(c, State.Noclip and "Noclip: ON" or "Noclip: OFF", UDim2.new(0.52, 2, 0, 34), UDim2.new(0.48, -12, 0, 30), function()
			State.Noclip = not State.Noclip
			renderTab("Move")
		end, State.Noclip)
		for i, m in ipairs({ "Glide", "HoverCraft", "Aura", "Caravan" }) do
			makeTile(c, m, UDim2.new((i - 1) * 0.25, 8, 0, 76), UDim2.new(0.25, -10, 0, 30), function()
				State.FlyMode = m
				renderTab("Move")
			end, State.FlyMode == m)
		end

	elseif tab == "Protection" then
		local c = makeCard("Protection", 142)
		for i, k in ipairs({ "AntiVoid", "AntiFling", "AntiAFK", "AntiSit" }) do
			makeTile(c, k .. ": " .. (State[k] and "ON" or "OFF"),
				UDim2.new(0, 10, 0, 32 + (i - 1) * 26), UDim2.new(1, -20, 0, 22), function()
					State[k] = not State[k]
					renderTab("Protection")
				end, State[k])
		end

	elseif tab == "Chat" then
		local c = makeCard("Chat / Spam", 122)
		makeTile(c, "Send", UDim2.new(0, 10, 0, 38), UDim2.new(0.32, -8, 0, 32), function() chatSend(State.SpamMessage) end)
		makeTile(c, "Spam", UDim2.new(0.34, 0, 0, 38), UDim2.new(0.32, -8, 0, 32), function() State.Spamming = true end, State.Spamming)
		makeTile(c, "Stop", UDim2.new(0.68, 0, 0, 38), UDim2.new(0.32, -10, 0, 32), function() State.Spamming = false end)

	elseif tab == "Themes" then
		local c = makeCard("Accent Swatches", 112)
		local sw = {
			{ "DietCoke Red", Color3.fromRGB(225, 34, 60) },
			{ "Pink UI", Color3.fromRGB(236, 72, 153) },
			{ "Crimson", Color3.fromRGB(153, 27, 27) },
			{ "Rose", Color3.fromRGB(244, 63, 94) },
		}
		for i, s in ipairs(sw) do
			makeTile(c, s[1], UDim2.new((i - 1) * 0.25, 8, 0, 38), UDim2.new(0.25, -10, 0, 34), function()
				Theme.Accent = s[2]
				renderTab("Themes")
			end)
		end

	elseif tab == "Settings" then
		local c = makeCard("Window", 92)
		makeTile(c, State.TopBarFixed and "Fixed: ON" or "Fixed: OFF", UDim2.new(0, 10, 0, 38), UDim2.new(0.48, -12, 0, 32), function()
			State.TopBarFixed = not State.TopBarFixed
			renderTab("Settings")
		end, State.TopBarFixed)
		makeTile(c, "Toggle ; Drawer", UDim2.new(0.52, 2, 0, 38), UDim2.new(0.48, -12, 0, 32), function()
			Drawer.Visible = not Drawer.Visible
		end)
	end
end

-- Sub-Tabs
for _, t in ipairs({ "Home", "Main", "Move", "Protection", "Chat", "Themes", "Settings" }) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 74, 1, 0)
	b.BackgroundColor3 = Theme.Card
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.TextColor3 = Theme.Text
	b.Text = t
	b.Parent = TabStrip
	corner(b, 8)
	polishBtn(b, false)
	b.MouseButton1Click:Connect(function() renderTab(t) end)
end

-- Right-Upper Icon Sidebar (Home + 7 Modules)
local RailDefs = {
	{ id = "Home",  icon = Icons.Home,  tab = "Home" },
	{ id = "Anim",  icon = Icons.Anim,  tab = "Main" },
	{ id = "Grav",  icon = Icons.Grav,  fn = function() workspace.Gravity = (workspace.Gravity == 196.2) and 60 or 196.2 end },
	{ id = "Mod",   icon = Icons.Mod,   tab = "Move" },
	{ id = "Rag",   icon = Icons.Rag,   tab = "Protection" },
	{ id = "Tool",  icon = Icons.Tool,  fn = function() Drawer.Visible = not Drawer.Visible end },
	{ id = "Voice", icon = Icons.Voice, tab = "Chat" },
	{ id = "Opt",   icon = Icons.Opt,   tab = "Settings" },
}
local railBtns = {}
for _, d in ipairs(RailDefs) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 46, 0, 37)
	btn.BackgroundColor3 = Theme.Card
	btn.Text = ""
	btn.Parent = SideRail
	corner(btn, 10)
	local st = polishBtn(btn, d.id == "Home")
	railBtns[d.id] = { btn = btn, stroke = st }

	local img = Instance.new("ImageLabel")
	img.Size = UDim2.new(0, 18, 0, 18)
	img.Position = UDim2.new(0.5, -9, 0, 4)
	img.BackgroundTransparency = 1
	img.Image = d.icon
	img.ImageColor3 = Theme.Text
	img.Parent = btn

	local cap = Instance.new("TextLabel")
	cap.Size = UDim2.new(1, 0, 0, 12)
	cap.Position = UDim2.new(0, 0, 1, -13)
	cap.BackgroundTransparency = 1
	cap.Font = Enum.Font.GothamBold
	cap.TextSize = 8
	cap.TextColor3 = Theme.Muted
	cap.Text = d.id
	cap.Parent = btn

	btn.MouseButton1Click:Connect(function()
		for k, v in pairs(railBtns) do
			local active = (k == d.id)
			v.btn.BackgroundColor3 = active and Theme.AccentDark or Theme.Card
			v.stroke.Transparency = active and 0.05 or 0.55
		end
		if d.fn then d.fn() end
		if d.tab then MainWindow.Visible = true renderTab(d.tab) end
	end)
end

-- Drawer Commands
for _, cmdStr in ipairs({ ";tp", ";bring", ";view", ";unview", ";ws", ";jp", ";noclip", ";re", ";spin", ";orbit", ";copypos" }) do
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, 0, 0, 26)
	row.BackgroundColor3 = Theme.Card
	row.Font = Enum.Font.GothamMedium
	row.TextSize = 10
	row.TextColor3 = Theme.Text
	row.TextXAlignment = Enum.TextXAlignment.Left
	row.Text = "  " .. cmdStr
	row.Parent = DrawerScroll
	corner(row, 7)
	row.MouseButton1Click:Connect(function() CmdBox.Text = cmdStr executeCommand(cmdStr) end)
end

ToggleMainBtn.MouseButton1Click:Connect(function() MainWindow.Visible = not MainWindow.Visible end)
CloseBtn.MouseButton1Click:Connect(function() MainWindow.Visible = false end)
RunCmdBtn.MouseButton1Click:Connect(function() executeCommand(CmdBox.Text) end)
NearPill.MouseButton1Click:Connect(function() performAction(State.NearAction) end)

renderTab("Home")

-- Real Noclip + Anti-AFK + HUD
RunService.Stepped:Connect(function()
	if State.Noclip and LocalPlayer.Character then
		for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
			if part:IsA("BasePart") then part.CanCollide = false end
		end
	end
end)

LocalPlayer.Idled:Connect(function()
	if State.AntiAFK then
		pcall(function()
			local vu = game:GetService("VirtualUser")
			vu:CaptureController()
			vu:ClickButton2(Vector2.new())
		end)
	end
end)

local frames, acc = 0, 0
RunService.RenderStepped:Connect(function(dt)
	frames += 1
	acc += dt
	railGrad.Rotation = (railGrad.Rotation + 35 * dt) % 360
	local h, r = getHum(), getRoot()
	if h and State.AntiSit then h.Sit = false end
	if r and State.AntiVoid and r.Position.Y < -60 then r.CFrame = CFrame.new(0, 24, 0) end
	if acc >= 1 then
		local ping = 0
		pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
		TopText.Text = string.format("DIETCOKE  |  FPS %d  |  %dms", frames, ping)
		frames, acc = 0, 0
	end
end)
