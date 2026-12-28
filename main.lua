-- DIETCOKE Hub (Jamun-Style Layout, Top-Right Sidebar, Smart Pick, Attach Engine)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local TeleportService = game:GetService("TeleportService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("DietCoke_Hub")
if old then old:Destroy() end

local Theme = {
	Bg = Color3.fromRGB(11, 10, 13),
	Panel = Color3.fromRGB(19, 15, 20),
	Card = Color3.fromRGB(27, 21, 26),
	Accent = Color3.fromRGB(224, 34, 58),
	AccentGlow = Color3.fromRGB(255, 92, 116),
	AccentDark = Color3.fromRGB(92, 16, 28),
	Text = Color3.fromRGB(246, 244, 248),
	Muted = Color3.fromRGB(162, 154, 168),
}

local State = {
	Target = nil,
	ActiveAttach = nil,
	AttachConn = nil,
	ActiveTab = "Home",
	ActiveRail = "Home",
	NearAction = "Face Bang",
	SpeedOn = false,
	WalkSpeed = 16,
	Noclip = false,
	AntiVoid = false,
	AntiAFK = true,
	AntiSit = false,
	Spamming = false,
	SpamMsg = "DietCoke",
}

local function round(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = inst
	return c
end

local function stroke(inst, thick, rot)
	local s = Instance.new("UIStroke")
	s.Thickness = thick or 1.25
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.AccentGlow),
		ColorSequenceKeypoint.new(0.5, Theme.Accent),
		ColorSequenceKeypoint.new(1, Theme.AccentDark),
	})
	g.Rotation = rot or 45
	g.Parent = s
	return s, g
end

local function drag(frame, handle)
	handle = handle or frame
	local active, inputObj, startPos, startFrame
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			active = true
			inputObj = i
			startPos = i.Position
			startFrame = frame.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then active = false end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if active and i == inputObj then
			local d = i.Position - startPos
			frame.Position = UDim2.new(startFrame.X.Scale, startFrame.X.Offset + d.X, startFrame.Y.Scale, startFrame.Y.Offset + d.Y)
		end
	end)
end

local function getChar(p) return (p or LocalPlayer).Character end
local function getHum(p)
	local c = getChar(p)
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function getRoot(p)
	local c = getChar(p)
	return c and c:FindFirstChild("HumanoidRootPart")
end

-- Smart Player Pick: exact -> startsWith(Name) -> startsWith(DisplayName) -> contains
local function smartPickPlayer(query)
	if not query then return nil end
	local q = string.lower(string.gsub(query, "^%s*(.-)%s*$", "%1"))
	if q == "" then return nil end

	local list = Players:GetPlayers()
	for _, p in ipairs(list) do
		if p ~= LocalPlayer and (string.lower(p.Name) == q or string.lower(p.DisplayName) == q) then
			return p
		end
	end
	for _, p in ipairs(list) do
		if p ~= LocalPlayer then
			local n = string.lower(p.Name)
			if string.sub(n, 1, #q) == q then return p end
		end
	end
	for _, p in ipairs(list) do
		if p ~= LocalPlayer then
			local dn = string.lower(p.DisplayName)
			if string.sub(dn, 1, #q) == q then return p end
		end
	end
	for _, p in ipairs(list) do
		if p ~= LocalPlayer then
			if string.find(string.lower(p.Name), q, 1, true) or string.find(string.lower(p.DisplayName), q, 1, true) then
				return p
			end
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

local function stopAttach()
	if State.AttachConn then
		State.AttachConn:Disconnect()
		State.AttachConn = nil
	end
	State.ActiveAttach = nil
end

local AttachOffsets = {
	["Face Bang"]  = CFrame.new(0, 0, -2.2) * CFrame.Angles(0, math.pi, 0),
	["Backshots"]  = CFrame.new(0, 0, 2.2),
	["Headsit"]    = CFrame.new(0, 2.35, 0.1),
	["Kiss"]       = CFrame.new(0, 0.15, -1.7) * CFrame.Angles(0, math.pi, 0),
	["Backpack"]   = CFrame.new(0, 1.15, 1.35),
	["Headpat"]    = CFrame.new(0, 2.7, -1.4) * CFrame.Angles(0, math.pi, 0),
	["Propose"]    = CFrame.new(0, 0, -3.1) * CFrame.Angles(0, math.pi, 0),
	["Hug"]        = CFrame.new(0, 0, -1.6) * CFrame.Angles(0, math.pi, 0),
	["Chest Lube"] = CFrame.new(0, -0.2, -1.9) * CFrame.Angles(0, math.pi, 0),
}

local function attachToTarget(mode)
	local target = State.Target or nearestPlayer()
	if not target then return end
	State.Target = target
	State.NearAction = mode

	if mode == "Spectate" then
		local th = getHum(target)
		if th then workspace.CurrentCamera.CameraSubject = th end
		return
	end

	if mode == "Fling" then
		stopAttach()
		local r, tr = getRoot(), getRoot(target)
		if r and tr then
			r.CFrame = tr.CFrame
			r.AssemblyAngularVelocity = Vector3.new(0, 9999, 0)
		end
		return
	end

	stopAttach()
	State.ActiveAttach = mode
	local offset = AttachOffsets[mode] or CFrame.new(0, 0, 2.2)

	State.AttachConn = RunService.Heartbeat:Connect(function()
		local r = getRoot()
		local tr = getRoot(target)
		if not r or not tr then
			stopAttach()
			return
		end
		local pulse = (mode == "Backshots" or mode == "Face Bang") and (math.sin(tick() * 14) * 0.45) or 0
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
		r.CFrame = tr.CFrame * (offset * CFrame.new(0, 0, pulse))
	end)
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

-- ScreenGui
local Gui = Instance.new("ScreenGui")
Gui.Name = "DietCoke_Hub"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = PlayerGui

-- Top Capsule
local TopBar = Instance.new("Frame")
TopBar.AnchorPoint = Vector2.new(1, 0)
TopBar.Size = UDim2.new(0, 290, 0, 34)
TopBar.Position = UDim2.new(1, -86, 0, 10)
TopBar.BackgroundColor3 = Theme.Bg
TopBar.Parent = Gui
round(TopBar, 11)
stroke(TopBar, 1.2, 30)
drag(TopBar)

local TopLabel = Instance.new("TextLabel")
TopLabel.Size = UDim2.new(1, -84, 1, 0)
TopLabel.Position = UDim2.new(0, 10, 0, 0)
TopLabel.BackgroundTransparency = 1
TopLabel.Font = Enum.Font.GothamBold
TopLabel.TextSize = 11
TopLabel.TextColor3 = Theme.Text
TopLabel.TextXAlignment = Enum.TextXAlignment.Left
TopLabel.Text = "DIETCOKE  |  --:--"
TopLabel.Parent = TopBar

local HubToggle = Instance.new("TextButton")
HubToggle.Size = UDim2.new(0, 68, 0, 24)
HubToggle.Position = UDim2.new(1, -74, 0.5, -12)
HubToggle.BackgroundColor3 = Theme.Accent
HubToggle.Font = Enum.Font.GothamBold
HubToggle.TextSize = 10
HubToggle.TextColor3 = Theme.Text
HubToggle.Text = "MENU"
HubToggle.Parent = TopBar
round(HubToggle, 8)

-- Top-Right Vertical Floating Sidebar (Home + 7 Modules)
local SideBar = Instance.new("Frame")
SideBar.Name = "TopRightSidebar"
SideBar.AnchorPoint = Vector2.new(1, 0)
SideBar.Size = UDim2.new(0, 66, 0, 354)
SideBar.Position = UDim2.new(1, -10, 0, 10)
SideBar.BackgroundColor3 = Theme.Panel
SideBar.Parent = Gui
round(SideBar, 14)
local _, railGrad = stroke(SideBar, 1.4, 90)
drag(SideBar)

local SideList = Instance.new("UIListLayout")
SideList.Padding = UDim.new(0, 5)
SideList.HorizontalAlignment = Enum.HorizontalAlignment.Center
SideList.Parent = SideBar

local SidePad = Instance.new("UIPadding")
SidePad.PaddingTop = UDim.new(0, 8)
SidePad.PaddingBottom = UDim.new(0, 8)
SidePad.Parent = SideBar

-- Near Attach Pill
local NearPill = Instance.new("TextButton")
NearPill.Size = UDim2.new(0, 176, 0, 34)
NearPill.Position = UDim2.new(0.56, 0, 0.22, 0)
NearPill.BackgroundColor3 = Theme.Panel
NearPill.Font = Enum.Font.GothamBold
NearPill.TextSize = 11
NearPill.TextColor3 = Theme.Text
NearPill.Text = "NEAR - Face Bang"
NearPill.Parent = Gui
round(NearPill, 10)
stroke(NearPill, 1.2, 45)
drag(NearPill)

-- Main Window
local MainWindow = Instance.new("Frame")
MainWindow.AnchorPoint = Vector2.new(0.5, 0.5)
MainWindow.Size = UDim2.new(0, 560, 0, 354)
MainWindow.Position = UDim2.new(0.5, -36, 0.5, 16)
MainWindow.BackgroundColor3 = Theme.Bg
MainWindow.Parent = Gui
round(MainWindow, 15)
stroke(MainWindow, 1.4, 120)

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 38)
Header.BackgroundColor3 = Theme.Panel
Header.Parent = MainWindow
round(Header, 15)
drag(MainWindow, Header)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.65, 0, 1, 0)
Title.Position = UDim2.new(0, 14, 0, 0)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextColor3 = Theme.Text
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Text = "DIETCOKE  •  HOME"
Title.Parent = Header

local StopBtn = Instance.new("TextButton")
StopBtn.Size = UDim2.new(0, 74, 0, 24)
StopBtn.Position = UDim2.new(1, -114, 0.5, -12)
StopBtn.BackgroundColor3 = Theme.AccentDark
StopBtn.Font = Enum.Font.GothamBold
StopBtn.TextSize = 10
StopBtn.TextColor3 = Theme.Text
StopBtn.Text = "UNATTACH"
StopBtn.Parent = Header
round(StopBtn, 7)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -13)
CloseBtn.BackgroundColor3 = Theme.Accent
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 11
CloseBtn.TextColor3 = Theme.Text
CloseBtn.Text = "X"
CloseBtn.Parent = Header
round(CloseBtn, 13)

local TabRow = Instance.new("ScrollingFrame")
TabRow.Size = UDim2.new(1, -20, 0, 28)
TabRow.Position = UDim2.new(0, 10, 0, 44)
TabRow.BackgroundTransparency = 1
TabRow.ScrollBarThickness = 2
TabRow.CanvasSize = UDim2.new(0, 560, 0, 0)
TabRow.Parent = MainWindow

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 6)
TabLayout.Parent = TabRow

local Body = Instance.new("ScrollingFrame")
Body.Size = UDim2.new(1, -20, 1, -82)
Body.Position = UDim2.new(0, 10, 0, 76)
Body.BackgroundTransparency = 1
Body.ScrollBarThickness = 3
Body.ScrollBarImageColor3 = Theme.Accent
Body.CanvasSize = UDim2.new(0, 0, 0, 0)
Body.AutomaticCanvasSize = Enum.AutomaticSize.Y
Body.Parent = MainWindow

local BodyList = Instance.new("UIListLayout")
BodyList.Padding = UDim.new(0, 8)
BodyList.Parent = Body

local function clearBody()
	for _, ch in ipairs(Body:GetChildren()) do
		if not ch:IsA("UIListLayout") then ch:Destroy() end
	end
end

local function makeCard(title, h)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -6, 0, h)
	f.BackgroundColor3 = Theme.Card
	f.Parent = Body
	round(f, 11)
	stroke(f, 1, 35)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -16, 0, 22)
	l.Position = UDim2.new(0, 10, 0, 4)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.TextSize = 11
	l.TextColor3 = Theme.Text
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Text = title
	l.Parent = f
	return f
end

local function makeBtn(parent, txt, pos, size, cb, active)
	local b = Instance.new("TextButton")
	b.Position = pos
	b.Size = size
	b.BackgroundColor3 = active and Theme.Accent or Theme.Panel
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.TextColor3 = Theme.Text
	b.Text = txt
	b.Parent = parent
	round(b, 8)
	stroke(b, 0.9, 25)
	b.MouseButton1Click:Connect(cb)
	return b
end

local function renderTab(tab)
	State.ActiveTab = tab
	Title.Text = "DIETCOKE  •  " .. tab
	clearBody()

	if tab == "Home" then
		local c = makeCard("Operator & Target", 104)
		local info = Instance.new("TextLabel")
		info.Size = UDim2.new(1, -20, 0, 22)
		info.Position = UDim2.new(0, 10, 0, 30)
		info.BackgroundTransparency = 1
		info.Font = Enum.Font.GothamBold
		info.TextSize = 12
		info.TextColor3 = Theme.Text
		info.TextXAlignment = Enum.TextXAlignment.Left
		info.Text = "You: " .. LocalPlayer.DisplayName .. "  |  Target: " .. (State.Target and (State.Target.DisplayName .. " (@" .. State.Target.Name .. ")") or "Nearest")
		info.Parent = c
		makeBtn(c, "Rejoin", UDim2.new(0, 10, 0, 62), UDim2.new(0.32, -8, 0, 30), function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end)
		makeBtn(c, "Server Hop", UDim2.new(0.34, 0, 0, 62), UDim2.new(0.32, -8, 0, 30), function()
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		end)
		makeBtn(c, "Unattach", UDim2.new(0.68, 0, 0, 62), UDim2.new(0.32, -10, 0, 30), stopAttach)

	elseif tab == "Main" then
		local c = makeCard("Smart Pick & Attach Actions", 244)
		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -120, 0, 28)
		box.Position = UDim2.new(0, 10, 0, 32)
		box.BackgroundColor3 = Theme.Panel
		box.Font = Enum.Font.GothamMedium
		box.TextSize = 11
		box.TextColor3 = Theme.Text
		box.PlaceholderText = "Type jamun -> auto picks BBZ_JAMUN..."
		box.Text = State.Target and State.Target.Name or ""
		box.ClearTextOnFocus = false
		box.Parent = c
		round(box, 7)

		local pickedLbl = Instance.new("TextLabel")
		pickedLbl.Size = UDim2.new(0, 104, 0, 28)
		pickedLbl.Position = UDim2.new(1, -112, 0, 32)
		pickedLbl.BackgroundColor3 = Theme.AccentDark
		pickedLbl.Font = Enum.Font.GothamBold
		pickedLbl.TextSize = 9
		pickedLbl.TextColor3 = Theme.Text
		pickedLbl.Text = State.Target and State.Target.Name or "AUTO NEAREST"
		pickedLbl.Parent = c
		round(pickedLbl, 7)

		box:GetPropertyChangedSignal("Text"):Connect(function()
			local match = smartPickPlayer(box.Text)
			if match then
				State.Target = match
				pickedLbl.Text = match.Name
			elseif box.Text == "" then
				State.Target = nil
				pickedLbl.Text = "AUTO NEAREST"
			end
		end)

		local actions = {
			"Face Bang", "Backshots", "Headsit", "Kiss", "Backpack", "Headpat",
			"Propose", "Hug", "Chest Lube", "Spectate", "Fling", "UNATTACH"
		}
		for i, a in ipairs(actions) do
			local col = (i - 1) % 3
			local row = math.floor((i - 1) / 3)
			makeBtn(c, a, UDim2.new(col / 3, 10, 0, 70 + row * 38), UDim2.new(1 / 3, -14, 0, 30), function()
				if a == "UNATTACH" then stopAttach() else attachToTarget(a) end
			end, State.ActiveAttach == a)
		end

	elseif tab == "Move" then
		local c = makeCard("Movement", 104)
		makeBtn(c, State.SpeedOn and "Speed 36: ON" or "Speed 36: OFF", UDim2.new(0, 10, 0, 42), UDim2.new(0.48, -12, 0, 36), function()
			State.SpeedOn = not State.SpeedOn
			local h = getHum()
			if h then h.WalkSpeed = State.SpeedOn and 36 or 16 end
			renderTab("Move")
		end, State.SpeedOn)
		makeBtn(c, State.Noclip and "Noclip: ON" or "Noclip: OFF", UDim2.new(0.52, 2, 0, 42), UDim2.new(0.48, -12, 0, 36), function()
			State.Noclip = not State.Noclip
			renderTab("Move")
		end, State.Noclip)

	elseif tab == "Protection" then
		local c = makeCard("Protection", 112)
		for i, k in ipairs({ "AntiVoid", "AntiAFK", "AntiSit" }) do
			makeBtn(c, k .. ": " .. (State[k] and "ON" or "OFF"),
				UDim2.new((i - 1) / 3, 8, 0, 42), UDim2.new(1 / 3, -12, 0, 36), function()
					State[k] = not State[k]
					renderTab("Protection")
				end, State[k])
		end

	elseif tab == "Chat" then
		local c = makeCard("Chat / Spam", 104)
		makeBtn(c, "Send", UDim2.new(0, 10, 0, 42), UDim2.new(0.32, -8, 0, 36), function() chatSend(State.SpamMsg) end)
		makeBtn(c, "Spam", UDim2.new(0.34, 0, 0, 42), UDim2.new(0.32, -8, 0, 36), function() State.Spamming = true end, State.Spamming)
		makeBtn(c, "Stop", UDim2.new(0.68, 0, 0, 42), UDim2.new(0.32, -10, 0, 36), function() State.Spamming = false end)

	elseif tab == "Themes" then
		local c = makeCard("Accent Swatches", 104)
		local sw = {
			{ "DietCoke Red", Color3.fromRGB(224, 34, 58) },
			{ "Pink UI", Color3.fromRGB(236, 72, 153) },
			{ "Crimson", Color3.fromRGB(153, 27, 27) },
		}
		for i, s in ipairs(sw) do
			makeBtn(c, s[1], UDim2.new((i - 1) / 3, 8, 0, 42), UDim2.new(1 / 3, -12, 0, 36), function()
				Theme.Accent = s[2]
				renderTab("Themes")
			end)
		end

	elseif tab == "Settings" then
		local c = makeCard("Session", 104)
		makeBtn(c, "Reset Character", UDim2.new(0, 10, 0, 42), UDim2.new(0.48, -12, 0, 36), function()
			stopAttach()
			local h = getHum()
			if h then h.Health = 0 end
		end)
		makeBtn(c, "Stop Attach", UDim2.new(0.52, 2, 0, 42), UDim2.new(0.48, -12, 0, 36), stopAttach)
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
	b.Parent = TabRow
	round(b, 7)
	b.MouseButton1Click:Connect(function() renderTab(t) end)
end

-- Top-Right Vertical Sidebar (Home + 7 Modules)
local RailModules = {
	{ id = "Home",  tab = "Home" },
	{ id = "Anim",  tab = "Main" },
	{ id = "Grav",  fn = function() workspace.Gravity = (workspace.Gravity == 196.2) and 60 or 196.2 end },
	{ id = "Mod",   tab = "Move" },
	{ id = "Rag",   tab = "Protection" },
	{ id = "Tool",  fn = function() attachToTarget(State.NearAction) end },
	{ id = "Voice", tab = "Chat" },
	{ id = "Opt",   tab = "Settings" },
}
local railButtons = {}
for _, item in ipairs(RailModules) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 52, 0, 38)
	b.BackgroundColor3 = (item.id == "Home") and Theme.Accent or Theme.Card
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.TextColor3 = Theme.Text
	b.Text = item.id
	b.Parent = SideBar
	round(b, 9)
	stroke(b, 0.9, 30)
	railButtons[item.id] = b
	b.MouseButton1Click:Connect(function()
		State.ActiveRail = item.id
		for k, btn in pairs(railButtons) do
			btn.BackgroundColor3 = (k == item.id) and Theme.Accent or Theme.Card
		end
		if item.fn then item.fn() end
		if item.tab then MainWindow.Visible = true renderTab(item.tab) end
	end)
end

HubToggle.MouseButton1Click:Connect(function() MainWindow.Visible = not MainWindow.Visible end)
CloseBtn.MouseButton1Click:Connect(function() MainWindow.Visible = false end)
StopBtn.MouseButton1Click:Connect(stopAttach)
NearPill.MouseButton1Click:Connect(function() attachToTarget(State.NearAction) end)

renderTab("Home")

-- Noclip + Anti-AFK + HUD
RunService.Stepped:Connect(function()
	if State.Noclip and LocalPlayer.Character then
		for _, p in ipairs(LocalPlayer.Character:GetDescendants()) do
			if p:IsA("BasePart") then p.CanCollide = false end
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

task.spawn(function()
	while Gui.Parent do
		if State.Spamming then chatSend(State.SpamMsg) end
		task.wait(2)
	end
end)

local frames, acc = 0, 0
RunService.RenderStepped:Connect(function(dt)
	frames += 1
	acc += dt
	railGrad.Rotation = (railGrad.Rotation + 32 * dt) % 360
	local h, r = getHum(), getRoot()
	if h and State.AntiSit then h.Sit = false end
	if r and State.AntiVoid and r.Position.Y < -60 then r.CFrame = CFrame.new(0, 24, 0) end
	if acc >= 1 then
		local ping = 0
		pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
		TopLabel.Text = string.format("DIETCOKE  |  FPS %d  |  %dms", frames, ping)
		frames, acc = 0, 0
	end
end)
