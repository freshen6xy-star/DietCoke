-- DIETCOKE Hub (Jamun-Style Layout, Red Theme, Instant/Delayless)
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

local Theme = {
	Bg = Color3.fromRGB(10, 10, 12),
	Panel = Color3.fromRGB(17, 16, 20),
	Card = Color3.fromRGB(25, 23, 28),
	CardHover = Color3.fromRGB(36, 32, 39),
	Accent = Color3.fromRGB(220, 38, 60),
	AccentSoft = Color3.fromRGB(120, 22, 36),
	Text = Color3.fromRGB(244, 244, 248),
	Muted = Color3.fromRGB(152, 148, 160),
	Border = Color3.fromRGB(70, 28, 36),
}

local State = {
	Target = nil,
	Prefix = ";",
	TopBarFixed = true,
	Spamming = false,
	SpamMessage = "DietCoke",
	WalkSpeed = 16,
	SpeedOn = false,
	FlyOn = false,
	FlyMode = "Glide",
	AntiVoid = false,
	AntiFling = false,
	AntiAFK = true,
	AntiSit = false,
	ActiveNav = "Home",
	ActiveTab = "Main",
	DrawerOpen = false,
	ActiveDrawerTab = "Commands",
	NearAction = "Face Bang",
	AnimSearch = "",
	SavedPos = nil,
	SpinConn = nil,
	OrbitConn = nil,
	FollowConn = nil,
}

local function corner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = inst
	return c
end

local function stroke(inst, col, thick, trans)
	local s = Instance.new("UIStroke")
	s.Color = col or Theme.Border
	s.Thickness = thick or 1
	s.Transparency = trans or 0.2
	s.Parent = inst
	return s
end

local function tween(inst, props, t)
	local ok, tw = pcall(function()
		return TweenService:Create(inst, TweenInfo.new(t or 0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	end)
	if ok and tw then tw:Play() end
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

-- ScreenGui
local Gui = Instance.new("ScreenGui")
Gui.Name = "DietCoke_Hub"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = PlayerGui

-- Top Bar Capsule (Clock + Quick Controls + Brand)
local TopCapsule = Instance.new("Frame")
TopCapsule.Name = "TopCapsule"
TopCapsule.AnchorPoint = Vector2.new(1, 0)
TopCapsule.Size = UDim2.new(0, 320, 0, 34)
TopCapsule.Position = UDim2.new(1, -14, 0, 8)
TopCapsule.BackgroundColor3 = Theme.Bg
TopCapsule.BorderSizePixel = 0
TopCapsule.Parent = Gui
corner(TopCapsule, 12)
local topStroke = stroke(TopCapsule, Theme.Accent, 1.2, 0.15)
makeDraggable(TopCapsule)

local TopText = Instance.new("TextLabel")
TopText.Size = UDim2.new(1, -86, 1, 0)
TopText.Position = UDim2.new(0, 10, 0, 0)
TopText.BackgroundTransparency = 1
TopText.Font = Enum.Font.GothamBold
TopText.TextSize = 11
TopText.TextColor3 = Theme.Text
TopText.TextXAlignment = Enum.TextXAlignment.Left
TopText.Text = "5:53 PM  |  DIETCOKE"
TopText.Parent = TopCapsule

local ToggleMainBtn = Instance.new("TextButton")
ToggleMainBtn.Size = UDim2.new(0, 70, 0, 24)
ToggleMainBtn.Position = UDim2.new(1, -76, 0.5, -12)
ToggleMainBtn.BackgroundColor3 = Theme.Accent
ToggleMainBtn.Font = Enum.Font.GothamBold
ToggleMainBtn.TextSize = 10
ToggleMainBtn.TextColor3 = Theme.Text
ToggleMainBtn.Text = "DIETCOKE"
ToggleMainBtn.Parent = TopCapsule
corner(ToggleMainBtn, 8)

-- Floating NEAR Action Pill
local NearPill = Instance.new("TextButton")
NearPill.Name = "NearActionPill"
NearPill.Size = UDim2.new(0, 168, 0, 34)
NearPill.Position = UDim2.new(0.60, 0, 0.24, 0)
NearPill.BackgroundColor3 = Theme.Panel
NearPill.Font = Enum.Font.GothamBold
NearPill.TextSize = 11
NearPill.TextColor3 = Theme.Text
NearPill.Text = "NEAR - " .. State.NearAction
NearPill.Parent = Gui
corner(NearPill, 10)
local nearStroke = stroke(NearPill, Theme.Accent, 1.2, 0.15)
makeDraggable(NearPill)

-- Right-Upper Floating Sidebar (7 Modules + Home)
local SideRail = Instance.new("Frame")
SideRail.Name = "RightSidebar"
SideRail.AnchorPoint = Vector2.new(1, 0)
SideRail.Size = UDim2.new(0, 68, 0, 342)
SideRail.Position = UDim2.new(1, -10, 0, 52)
SideRail.BackgroundColor3 = Theme.Bg
SideRail.BorderSizePixel = 0
SideRail.Parent = Gui
corner(SideRail, 12)
local railStroke = stroke(SideRail, Theme.Accent, 1.2, 0.15)
makeDraggable(SideRail)

local RailLayout = Instance.new("UIListLayout")
RailLayout.Padding = UDim.new(0, 4)
RailLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
RailLayout.Parent = SideRail

local RailPad = Instance.new("UIPadding")
RailPad.PaddingTop = UDim.new(0, 6)
RailPad.PaddingBottom = UDim.new(0, 6)
RailPad.Parent = SideRail

-- Main Window
local MainWindow = Instance.new("Frame")
MainWindow.Name = "MainWindow"
MainWindow.AnchorPoint = Vector2.new(0.5, 0.5)
MainWindow.Size = UDim2.new(0, 560, 0, 356)
MainWindow.Position = UDim2.new(0.5, -24, 0.5, 14)
MainWindow.BackgroundColor3 = Theme.Bg
MainWindow.BorderSizePixel = 0
MainWindow.Parent = Gui
corner(MainWindow, 14)
local mainStroke = stroke(MainWindow, Theme.Accent, 1.4, 0.1)
makeDraggable(MainWindow, MainWindow, function() return State.TopBarFixed end)

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 38)
TitleBar.BackgroundColor3 = Theme.Panel
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainWindow
corner(TitleBar, 14)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0.45, 0, 1, 0)
TitleLabel.Position = UDim2.new(0, 14, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 13
TitleLabel.TextColor3 = Theme.Text
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Text = "DIETCOKE"
TitleLabel.Parent = TitleBar

local CmdBtn = Instance.new("TextButton")
CmdBtn.Size = UDim2.new(0, 74, 0, 24)
CmdBtn.Position = UDim2.new(1, -138, 0.5, -12)
CmdBtn.BackgroundColor3 = Theme.Card
CmdBtn.Font = Enum.Font.GothamBold
CmdBtn.TextSize = 10
CmdBtn.TextColor3 = Theme.Accent
CmdBtn.Text = "; CMD"
CmdBtn.Parent = TitleBar
corner(CmdBtn, 7)
stroke(CmdBtn, Theme.Accent, 1, 0.3)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 24, 0, 24)
MinBtn.Position = UDim2.new(1, -58, 0.5, -12)
MinBtn.BackgroundColor3 = Color3.fromRGB(245, 185, 50)
MinBtn.Text = ""
MinBtn.Parent = TitleBar
corner(MinBtn, 12)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Position = UDim2.new(1, -30, 0.5, -12)
CloseBtn.BackgroundColor3 = Theme.Accent
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 11
CloseBtn.TextColor3 = Theme.Text
CloseBtn.Parent = TitleBar
corner(CloseBtn, 12)

-- Sub-Tabs Row
local TabStrip = Instance.new("ScrollingFrame")
TabStrip.Size = UDim2.new(1, -20, 0, 30)
TabStrip.Position = UDim2.new(0, 10, 0, 44)
TabStrip.BackgroundTransparency = 1
TabStrip.ScrollBarThickness = 2
TabStrip.CanvasSize = UDim2.new(0, 620, 0, 0)
TabStrip.Parent = MainWindow

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 6)
TabLayout.Parent = TabStrip

-- Content Area
local ContentScroll = Instance.new("ScrollingFrame")
ContentScroll.Size = UDim2.new(1, -20, 1, -84)
ContentScroll.Position = UDim2.new(0, 10, 0, 78)
ContentScroll.BackgroundTransparency = 1
ContentScroll.ScrollBarThickness = 4
ContentScroll.ScrollBarImageColor3 = Theme.Accent
ContentScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ContentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
ContentScroll.Parent = MainWindow

local ContentList = Instance.new("UIListLayout")
ContentList.Padding = UDim.new(0, 8)
ContentList.Parent = ContentScroll

-- Command / Emote / Rig Drawer
local Drawer = Instance.new("Frame")
Drawer.Name = "CommandDrawer"
Drawer.Size = UDim2.new(0, 350, 0, 320)
Drawer.Position = UDim2.new(0.12, 0, 0.5, -160)
Drawer.BackgroundColor3 = Theme.Bg
Drawer.Visible = false
Drawer.Parent = Gui
corner(Drawer, 12)
local drawerStroke = stroke(Drawer, Theme.Accent, 1.3, 0.15)
makeDraggable(Drawer)

local CmdBox = Instance.new("TextBox")
CmdBox.Size = UDim2.new(1, -92, 0, 32)
CmdBox.Position = UDim2.new(0, 10, 0, 10)
CmdBox.BackgroundColor3 = Theme.Card
CmdBox.Font = Enum.Font.GothamMedium
CmdBox.TextSize = 11
CmdBox.TextColor3 = Theme.Text
CmdBox.PlaceholderText = "Run command (;tp, ;to, ;ws, ;fly, ;noclip, ;spin)..."
CmdBox.Text = ""
CmdBox.ClearTextOnFocus = false
CmdBox.Parent = Drawer
corner(CmdBox, 8)
stroke(CmdBox, Theme.Border, 1, 0.2)

local RunCmdBtn = Instance.new("TextButton")
RunCmdBtn.Size = UDim2.new(0, 66, 0, 32)
RunCmdBtn.Position = UDim2.new(1, -76, 0, 10)
RunCmdBtn.BackgroundColor3 = Theme.Accent
RunCmdBtn.Font = Enum.Font.GothamBold
RunCmdBtn.TextSize = 11
RunCmdBtn.TextColor3 = Theme.Text
RunCmdBtn.Text = "RUN"
RunCmdBtn.Parent = Drawer
corner(RunCmdBtn, 8)

local DrawerScroll = Instance.new("ScrollingFrame")
DrawerScroll.Size = UDim2.new(1, -20, 1, -56)
DrawerScroll.Position = UDim2.new(0, 10, 0, 50)
DrawerScroll.BackgroundTransparency = 1
DrawerScroll.ScrollBarThickness = 3
DrawerScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
DrawerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
DrawerScroll.Parent = Drawer

local DrawerLayout = Instance.new("UIListLayout")
DrawerLayout.Padding = UDim.new(0, 5)
DrawerLayout.Parent = DrawerScroll

-- Action Engine
local function clearLoops()
	if State.SpinConn then State.SpinConn:Disconnect() State.SpinConn = nil end
	if State.OrbitConn then State.OrbitConn:Disconnect() State.OrbitConn = nil end
	if State.FollowConn then State.FollowConn:Disconnect() State.FollowConn = nil end
end

local function performAction(name)
	local r = getRoot()
	local h = getHum()
	local t = State.Target or nearestPlayer()
	local tr = t and getRoot(t)

	if name == "Spectate" and t then
		local th = getHum(t)
		if th then workspace.CurrentCamera.CameraSubject = th end
		return
	end
	if name == "Unview" then
		if h then workspace.CurrentCamera.CameraSubject = h end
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
				local ang = tick() * 4
				nr.CFrame = CFrame.new(ntr.Position + Vector3.new(math.cos(ang) * 4, 0, math.sin(ang) * 4), ntr.Position)
			end
		end)
	elseif name == "Bring" then
		tr.CFrame = r.CFrame * CFrame.new(0, 0, -3)
	elseif name == "Backpack" then
		r.CFrame = tr.CFrame * CFrame.new(0, 1.2, 1.5)
	elseif name == "Headsit" then
		r.CFrame = tr.CFrame * CFrame.new(0, 2.4, 0)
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
	local parts = string.split(line, " ")
	local cmd = string.lower(parts[1] or "")
	local arg = parts[2]
	local r, h = getRoot(), getHum()

	if cmd == "tp" or cmd == "to" or cmd == "goto" then
		local p = findPlayer(arg) or State.Target
		if r and p and getRoot(p) then r.CFrame = getRoot(p).CFrame * CFrame.new(0, 0, 3) end
	elseif cmd == "bring" then
		local p = findPlayer(arg) or State.Target
		if r and p and getRoot(p) then getRoot(p).CFrame = r.CFrame * CFrame.new(0, 0, -3) end
	elseif cmd == "view" then
		local p = findPlayer(arg) or State.Target
		if p and getHum(p) then workspace.CurrentCamera.CameraSubject = getHum(p) end
	elseif cmd == "unview" then
		if h then workspace.CurrentCamera.CameraSubject = h end
	elseif cmd == "ws" then
		if h and tonumber(arg) then State.WalkSpeed = tonumber(arg) State.SpeedOn = true h.WalkSpeed = State.WalkSpeed end
	elseif cmd == "jp" then
		if h and tonumber(arg) then h.UseJumpPower = true h.JumpPower = tonumber(arg) end
	elseif cmd == "noclip" then
		State.AntiVoid = State.AntiVoid
		State.FlyOn = not State.FlyOn
	elseif cmd == "re" or cmd == "reset" then
		if h then h.Health = 0 end
	elseif cmd == "spin" then
		performAction("Spin")
	elseif cmd == "unspin" then
		clearLoops()
	elseif cmd == "orbit" then
		performAction("Orbit")
	elseif cmd == "unorbit" then
		clearLoops()
	elseif cmd == "copyname" and State.Target and setclipboard then
		setclipboard(State.Target.Name)
	elseif cmd == "copydisp" and State.Target and setclipboard then
		setclipboard(State.Target.DisplayName)
	elseif cmd == "copypos" and r and setclipboard then
		setclipboard(tostring(r.Position))
	end
end

-- UI Builders
local function clearContent()
	for _, ch in ipairs(ContentScroll:GetChildren()) do
		if not ch:IsA("UIListLayout") then ch:Destroy() end
	end
end

local function makeCard(title, height)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -6, 0, height or 92)
	f.BackgroundColor3 = Theme.Card
	f.BorderSizePixel = 0
	f.Parent = ContentScroll
	corner(f, 10)
	stroke(f, Theme.Border, 1, 0.25)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -16, 0, 24)
	lbl.Position = UDim2.new(0, 8, 0, 4)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextColor3 = Theme.Text
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = title
	lbl.Parent = f
	return f
end

local function makeButton(parent, text, pos, size, cb, active)
	local b = Instance.new("TextButton")
	b.Position = pos
	b.Size = size
	b.BackgroundColor3 = active and Theme.Accent or Theme.Panel
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.TextColor3 = Theme.Text
	b.Text = text
	b.Parent = parent
	corner(b, 7)
	stroke(b, active and Theme.Accent or Theme.Border, 1, 0.2)
	b.MouseButton1Click:Connect(cb)
	return b
end

local function applyTheme(col)
	Theme.Accent = col
	topStroke.Color = col
	nearStroke.Color = col
	railStroke.Color = col
	mainStroke.Color = col
	drawerStroke.Color = col
	ToggleMainBtn.BackgroundColor3 = col
	RunCmdBtn.BackgroundColor3 = col
	ContentScroll.ScrollBarImageColor3 = col
end

local function renderTab(tab)
	State.ActiveTab = tab
	TitleLabel.Text = "DIETCOKE  •  " .. tab
	clearContent()

	if tab == "Home" then
		local idCard = makeCard("Operator Profile", 86)
		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -24, 0, 22)
		nameLbl.Position = UDim2.new(0, 12, 0, 32)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.TextSize = 13
		nameLbl.TextColor3 = Theme.Text
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.Text = LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")"
		nameLbl.Parent = idCard

		local qa = makeCard("Quick Actions", 68)
		makeButton(qa, "Rejoin", UDim2.new(0, 10, 0, 32), UDim2.new(0.3, -8, 0, 28), function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end)
		makeButton(qa, "Server Hop", UDim2.new(0.34, 0, 0, 32), UDim2.new(0.3, -8, 0, 28), function()
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		end)
		makeButton(qa, "Copy Discord", UDim2.new(0.68, 0, 0, 32), UDim2.new(0.3, -8, 0, 28), function()
			if setclipboard then setclipboard("discord.gg/dietcoke") end
		end)

		local srv = makeCard("Server & Game Telemetry", 78)
		local info = Instance.new("TextLabel")
		info.Size = UDim2.new(1, -24, 0, 36)
		info.Position = UDim2.new(0, 12, 0, 32)
		info.BackgroundTransparency = 1
		info.Font = Enum.Font.GothamMedium
		info.TextSize = 11
		info.TextColor3 = Theme.Muted
		info.TextXAlignment = Enum.TextXAlignment.Left
		info.Text = string.format("PlaceId: %d  |  Players: %d/%d", game.PlaceId, #Players:GetPlayers(), Players.MaxPlayers)
		info.Parent = srv

	elseif tab == "Main" then
		local tCard = makeCard("Target World Actions", 198)
		local search = Instance.new("TextBox")
		search.Size = UDim2.new(1, -20, 0, 26)
		search.Position = UDim2.new(0, 10, 0, 30)
		search.BackgroundColor3 = Theme.Panel
		search.Font = Enum.Font.GothamMedium
		search.TextSize = 10
		search.TextColor3 = Theme.Text
		search.PlaceholderText = "Target username / display name (blank = nearest)..."
		search.Text = State.Target and State.Target.Name or ""
		search.Parent = tCard
		corner(search, 6)
		search.FocusLost:Connect(function()
			local found = findPlayer(search.Text)
			if found then State.Target = found end
		end)

		local acts = {
			"Face Bang", "Backshots", "Headsit", "Kiss", "Backpack", "Headpat",
			"Propose", "Loot", "Hug", "Chest Lube", "Spectate", "Fling"
		}
		for i, act in ipairs(acts) do
			local col = (i - 1) % 3
			local row = math.floor((i - 1) / 3)
			makeButton(tCard, act,
				UDim2.new(col / 3, 10, 0, 64 + row * 32),
				UDim2.new(1 / 3, -14, 0, 26),
				function() performAction(act) end)
		end

	elseif tab == "Move" then
		local mCard = makeCard("Walk Speed & Fly (Mobile & PC)", 150)
		makeButton(mCard, State.SpeedOn and "Speed: ON (36)" or "Speed: OFF",
			UDim2.new(0, 10, 0, 34), UDim2.new(0.48, -12, 0, 30), function()
				State.SpeedOn = not State.SpeedOn
				local h = getHum()
				if h then h.WalkSpeed = State.SpeedOn and 36 or 16 end
				renderTab("Move")
			end, State.SpeedOn)
		makeButton(mCard, "Clear Loops",
			UDim2.new(0.52, 2, 0, 34), UDim2.new(0.46, -12, 0, 30), clearLoops)

		for i, mode in ipairs({ "Glide", "HoverCraft", "Aura", "Caravan" }) do
			makeButton(mCard, mode,
				UDim2.new((i - 1) * 0.25, 8, 0, 76),
				UDim2.new(0.25, -12, 0, 30), function()
					State.FlyMode = mode
					State.FlyOn = true
					renderTab("Move")
				end, State.FlyOn and State.FlyMode == mode)
		end

	elseif tab == "Protection" then
		local pCard = makeCard("Protection Toggles", 142)
		local toggles = {
			{ "AntiVoid", "Anti Void" },
			{ "AntiFling", "Anti Fling" },
			{ "AntiAFK", "Anti AFK" },
			{ "AntiSit", "Anti Sit" },
		}
		for i, item in ipairs(toggles) do
			local on = State[item[1]]
			makeButton(pCard, item[2] .. ": " .. (on and "ON" or "OFF"),
				UDim2.new(0, 10, 0, 32 + (i - 1) * 26), UDim2.new(1, -20, 0, 22), function()
					State[item[1]] = not State[item[1]]
					renderTab("Protection")
				end, on)
		end

	elseif tab == "VC Bypass" then
		local vCard = makeCard("VC Bypass & Audio Packs", 120)
		makeButton(vCard, "Bypass V1 (Local Check)", UDim2.new(0, 10, 0, 34), UDim2.new(0.48, -12, 0, 30), function()
			chatSend("DietCoke VC V1 active")
		end)
		makeButton(vCard, "Bypass V2 (Local Check)", UDim2.new(0.52, 2, 0, 34), UDim2.new(0.46, -12, 0, 30), function()
			chatSend("DietCoke VC V2 active")
		end)

	elseif tab == "Auto Radio" then
		local rCard = makeCard("Packs & Presets", 170)
		local packs = { "SuperPass", "Zombie", "Ninja", "Mage", "Lantern", "Astronaut", "Werewolf", "Cartoony", "Aura", "Rivals", "Tawdry" }
		for i, p in ipairs(packs) do
			local c = (i - 1) % 3
			local rw = math.floor((i - 1) / 3)
			makeButton(rCard, p, UDim2.new(c / 3, 10, 0, 32 + rw * 32), UDim2.new(1 / 3, -14, 0, 26), function()
				State.NearAction = p
				NearPill.Text = "NEAR - " .. p
			end)
		end

	elseif tab == "Chat" then
		local cCard = makeCard("Chat / Spam Controller", 136)
		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -20, 0, 28)
		box.Position = UDim2.new(0, 10, 0, 32)
		box.BackgroundColor3 = Theme.Panel
		box.Font = Enum.Font.GothamMedium
		box.TextSize = 11
		box.TextColor3 = Theme.Text
		box.Text = State.SpamMessage
		box.Parent = cCard
		corner(box, 6)
		box.FocusLost:Connect(function() State.SpamMessage = box.Text end)

		makeButton(cCard, "Send", UDim2.new(0, 10, 0, 72), UDim2.new(0.3, -8, 0, 30), function()
			chatSend(State.SpamMessage)
		end)
		makeButton(cCard, "Start Spam", UDim2.new(0.34, 0, 0, 72), UDim2.new(0.3, -8, 0, 30), function()
			State.Spamming = true
		end, State.Spamming)
		makeButton(cCard, "Stop", UDim2.new(0.68, 0, 0, 72), UDim2.new(0.3, -8, 0, 30), function()
			State.Spamming = false
		end)

	elseif tab == "Themes" then
		local thCard = makeCard("UI Swatches", 126)
		local swatches = {
			{ "DietCoke Red", Color3.fromRGB(220, 38, 60) },
			{ "Pink UI", Color3.fromRGB(236, 72, 153) },
			{ "Neon Green", Color3.fromRGB(34, 197, 94) },
			{ "Crimson", Color3.fromRGB(153, 27, 27) },
			{ "Violet", Color3.fromRGB(139, 92, 246) },
			{ "Slate", Color3.fromRGB(148, 163, 184) },
		}
		for i, sw in ipairs(swatches) do
			local c = (i - 1) % 3
			local rw = math.floor((i - 1) / 3)
			makeButton(thCard, sw[1], UDim2.new(c / 3, 10, 0, 32 + rw * 34), UDim2.new(1 / 3, -14, 0, 28), function()
				applyTheme(sw[2])
			end)
		end

	elseif tab == "Settings" then
		local sCard = makeCard("Top Bar & Rig Controls", 124)
		makeButton(sCard, State.TopBarFixed and "Top Bar: FIXED" or "Top Bar: FREE",
			UDim2.new(0, 10, 0, 34), UDim2.new(0.48, -12, 0, 30), function()
				State.TopBarFixed = not State.TopBarFixed
				renderTab("Settings")
			end, State.TopBarFixed)
		makeButton(sCard, "Open ; Drawer",
			UDim2.new(0.52, 2, 0, 34), UDim2.new(0.46, -12, 0, 30), function()
				Drawer.Visible = not Drawer.Visible
			end)
	end
end

-- Sub-Tabs
local Tabs = { "Home", "Main", "Move", "Protection", "VC Bypass", "Auto Radio", "Chat", "Themes", "Settings" }
for _, t in ipairs(Tabs) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 68, 1, 0)
	b.BackgroundColor3 = Theme.Card
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.TextColor3 = Theme.Text
	b.Text = t
	b.Parent = TabStrip
	corner(b, 7)
	stroke(b, Theme.Border, 1, 0.25)
	b.MouseButton1Click:Connect(function() renderTab(t) end)
end

-- Right-Upper Sidebar (7 Modules + Home)
local RailItems = {
	{ label = "Home", tab = "Home" },
	{ label = "Anim", tab = "Main" },
	{ label = "Grav", action = function() workspace.Gravity = (workspace.Gravity == 196.2) and 60 or 196.2 end },
	{ label = "Mod", tab = "Move" },
	{ label = "Rag", tab = "Protection" },
	{ label = "Tool", drawer = true },
	{ label = "Voice", tab = "VC Bypass" },
	{ label = "Opt", tab = "Settings" },
}
for _, item in ipairs(RailItems) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 56, 0, 36)
	b.BackgroundColor3 = Theme.Card
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.TextColor3 = Theme.Text
	b.Text = item.label
	b.Parent = SideRail
	corner(b, 8)
	stroke(b, Theme.Border, 1, 0.25)
	b.MouseButton1Click:Connect(function()
		if item.drawer then
			Drawer.Visible = not Drawer.Visible
		elseif item.action then
			item.action()
		elseif item.tab then
			MainWindow.Visible = true
			renderTab(item.tab)
		end
	end)
end

-- Populate Command List inside Drawer
local CmdList = {
	";tp <t>", ";to <t>", ";bring <t>", ";view <t>", ";unview",
	";ws <n>", ";jp <n>", ";noclip", ";re", ";spin", ";unspin",
	";orbit", ";unorbit", ";copyname", ";copydisp", ";copypos",
}
for _, cmdStr in ipairs(CmdList) do
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, 0, 0, 26)
	row.BackgroundColor3 = Theme.Card
	row.Font = Enum.Font.GothamMedium
	row.TextSize = 10
	row.TextColor3 = Theme.Text
	row.TextXAlignment = Enum.TextXAlignment.Left
	row.Text = "  " .. cmdStr
	row.Parent = DrawerScroll
	corner(row, 6)
	row.MouseButton1Click:Connect(function()
		CmdBox.Text = cmdStr
		executeCommand(cmdStr)
	end)
end

-- Wiring
ToggleMainBtn.MouseButton1Click:Connect(function() MainWindow.Visible = not MainWindow.Visible end)
CloseBtn.MouseButton1Click:Connect(function() MainWindow.Visible = false end)
MinBtn.MouseButton1Click:Connect(function()
	ContentScroll.Visible = not ContentScroll.Visible
	TabStrip.Visible = not TabStrip.Visible
	MainWindow.Size = ContentScroll.Visible and UDim2.new(0, 560, 0, 356) or UDim2.new(0, 560, 0, 44)
end)
CmdBtn.MouseButton1Click:Connect(function() Drawer.Visible = not Drawer.Visible end)
RunCmdBtn.MouseButton1Click:Connect(function() executeCommand(CmdBox.Text) end)
CmdBox.FocusLost:Connect(function(enter) if enter then executeCommand(CmdBox.Text) end end)
NearPill.MouseButton1Click:Connect(function() performAction(State.NearAction) end)

renderTab("Home")

-- Loops
LocalPlayer.Idled:Connect(function()
	if State.AntiAFK then
		pcall(function()
			local vu = game:GetService("VirtualUser")
			vu:CaptureController()
			vu:ClickButton2(Vector2.new())
		end)
	end
end)

task.spawn(function()
	while Gui.Parent do
		if State.Spamming then chatSend(State.SpamMessage) end
		task.wait(2)
	end
end)

local frames, acc = 0, 0
RunService.RenderStepped:Connect(function(dt)
	frames += 1
	acc += dt
	local h = getHum()
	local r = getRoot()
	if h and State.AntiSit then h.Sit = false end
	if r and State.AntiVoid and r.Position.Y < -60 then
		r.CFrame = CFrame.new(0, 24, 0)
	end
	if acc >= 1 then
		local ping = 0
		pcall(function()
			ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
		end)
		TopText.Text = string.format("%s  |  FPS %d  |  %dms", os.date("%I:%M %p"), frames, ping)
		frames, acc = 0, 0
	end
end)
