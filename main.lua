-- DIETCOKE Hub (Top-Right Pill + Dropdown + Banner Fallback + Icon Slots + Delayless)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("DietCoke_Hub")
if old then old:Destroy() end

local Config = {
	Brand = "DIETCOKE",
	-- Upload 62988.jpg to Roblox Decals/Images and put "rbxassetid://ID" here for guaranteed load
	BannerAssetId = "",
	BannerUrl = "https://raw.githubusercontent.com/freshen6xy-star/DietCoke/main/banner.jpg",
	Accent = Color3.fromRGB(224, 34, 58),
	AccentBright = Color3.fromRGB(255, 92, 116),
	AccentDark = Color3.fromRGB(92, 16, 28),
	Bg = Color3.fromRGB(10, 10, 13),
	Panel = Color3.fromRGB(18, 16, 21),
	Card = Color3.fromRGB(26, 22, 28),
	Text = Color3.fromRGB(246, 245, 248),
	Muted = Color3.fromRGB(160, 156, 168),
	Prefix = ";",
}

-- Swap these rbxassetid slots with your own icons if desired; fallback tags stay visible if unloaded
local ModuleIcons = {
	Home    = "rbxassetid://10723407389",
	Target  = "rbxassetid://10734884548",
	Move    = "rbxassetid://10734982144",
	Protect = "rbxassetid://10734976739",
	Cmds    = "rbxassetid://10734943448",
	Chat    = "rbxassetid://10723434711",
	Visuals = "rbxassetid://10723346959",
	Options = "rbxassetid://10734950309",
}

local State = {
	Open = false,
	ActiveModule = "Home",
	Target = nil,
	NearAction = "Face Bang",
	AttachConn = nil,
	SpinConn = nil,
	OrbitConn = nil,
	SpeedOn = false,
	WalkSpeed = 16,
	Noclip = false,
	AntiVoid = false,
	AntiAFK = true,
	AntiSit = false,
	Spamming = false,
	SpamMsg = "DietCoke",
	VisualPreset = "Default",
}

local function round(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = inst
	return c
end

local function stroke(inst, col, thick, trans)
	local s = Instance.new("UIStroke")
	s.Color = col or Config.Accent
	s.Thickness = thick or 1.2
	s.Transparency = trans or 0.3
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function tween(inst, props, t, style)
	local ok, tw = pcall(function()
		return TweenService:Create(
			inst,
			TweenInfo.new(t or 0.18, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			props
		)
	end)
	if ok and tw then tw:Play() end
end

local function drag(frame, handle)
	handle = handle or frame
	local active, obj, startPos, startFrame
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			active, obj, startPos, startFrame = true, i, i.Position, frame.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then active = false end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if active and i == obj then
			local d = i.Position - startPos
			frame.Position = UDim2.new(startFrame.X.Scale, startFrame.X.Offset + d.X, startFrame.Y.Scale, startFrame.Y.Offset + d.Y)
		end
	end)
end

local function getHum(p)
	local c = (p or LocalPlayer).Character
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function getRoot(p)
	local c = (p or LocalPlayer).Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

-- Smart Pick: exact -> prefix(Name) -> prefix(DisplayName) -> substring
local function smartPick(query)
	if not query then return nil end
	local q = string.lower(string.gsub(query, "^%s*(.-)%s*$", "%1"))
	if q == "" then return nil end
	local plrs = Players:GetPlayers()
	for _, p in ipairs(plrs) do
		if p ~= LocalPlayer and (string.lower(p.Name) == q or string.lower(p.DisplayName) == q) then return p end
	end
	for _, p in ipairs(plrs) do
		if p ~= LocalPlayer and string.sub(string.lower(p.Name), 1, #q) == q then return p end
	end
	for _, p in ipairs(plrs) do
		if p ~= LocalPlayer and string.sub(string.lower(p.DisplayName), 1, #q) == q then return p end
	end
	for _, p in ipairs(plrs) do
		if p ~= LocalPlayer and (string.find(string.lower(p.Name), q, 1, true) or string.find(string.lower(p.DisplayName), q, 1, true)) then return p end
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

local function clearLoops()
	if State.AttachConn then State.AttachConn:Disconnect() State.AttachConn = nil end
	if State.SpinConn then State.SpinConn:Disconnect() State.SpinConn = nil end
	if State.OrbitConn then State.OrbitConn:Disconnect() State.OrbitConn = nil end
end

local Offsets = {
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

local function runAttach(mode)
	local t = State.Target or nearestPlayer()
	if not t then return end
	State.Target = t
	State.NearAction = mode
	clearLoops()

	if mode == "Spectate" then
		local th = getHum(t)
		if th then workspace.CurrentCamera.CameraSubject = th end
		return
	end
	if mode == "Unview" then
		local h = getHum()
		if h then workspace.CurrentCamera.CameraSubject = h end
		return
	end
	if mode == "Fling" then
		local r, tr = getRoot(), getRoot(t)
		if r and tr then
			r.CFrame = tr.CFrame
			r.AssemblyAngularVelocity = Vector3.new(0, 9999, 0)
		end
		return
	end

	local off = Offsets[mode] or CFrame.new(0, 0, 2.2)
	State.AttachConn = RunService.Heartbeat:Connect(function()
		local r, tr = getRoot(), getRoot(t)
		if not r or not tr then clearLoops() return end
		local pulse = (mode == "Face Bang" or mode == "Backshots") and (math.sin(tick() * 14) * 0.45) or 0
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
		r.CFrame = tr.CFrame * (off * CFrame.new(0, 0, pulse))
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
			if ev and ev:FindFirstChild("SayMessageRequest") then ev.SayMessageRequest:FireServer(msg, "All") end
		end
	end)
end

local function applyVisualPreset(name)
	State.VisualPreset = name
	pcall(function()
		if name == "Realistic" then
			Lighting.Brightness = 2.4
			Lighting.GlobalShadows = true
		elseif name == "Noir" then
			Lighting.Brightness = 0.9
			Lighting.GlobalShadows = true
		else
			Lighting.Brightness = 1.6
		end
	end)
end

-- Gui
local Gui = Instance.new("ScreenGui")
Gui.Name = "DietCoke_Hub"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = PlayerGui

-- Top-Right Horizontal Pill
local TopPill = Instance.new("Frame")
TopPill.Name = "TopRightPill"
TopPill.AnchorPoint = Vector2.new(1, 0)
TopPill.Size = UDim2.new(0, 404, 0, 38)
TopPill.Position = UDim2.new(1, -12, 0, 8)
TopPill.BackgroundColor3 = Config.Bg
TopPill.ClipsDescendants = true
TopPill.Parent = Gui
round(TopPill, 19)
local pillStroke = stroke(TopPill, Config.Accent, 1.25, 0.22)
drag(TopPill)

local PillGrad = Instance.new("UIGradient")
PillGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 12, 18)),
	ColorSequenceKeypoint.new(0.5, Config.Bg),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 14, 18)),
})
PillGrad.Rotation = 15
PillGrad.Parent = TopPill

local Banner = Instance.new("ImageLabel")
Banner.Size = UDim2.new(1, 0, 1, 0)
Banner.BackgroundTransparency = 1
Banner.ScaleType = Enum.ScaleType.Crop
Banner.ImageTransparency = 0.58
Banner.ZIndex = 1
Banner.Parent = TopPill

local ClockLbl = Instance.new("TextLabel")
ClockLbl.Size = UDim2.new(0, 68, 1, 0)
ClockLbl.Position = UDim2.new(0, 12, 0, 0)
ClockLbl.BackgroundTransparency = 1
ClockLbl.Font = Enum.Font.GothamBold
ClockLbl.TextSize = 10
ClockLbl.TextColor3 = Config.Text
ClockLbl.TextXAlignment = Enum.TextXAlignment.Left
ClockLbl.ZIndex = 3
ClockLbl.Text = "--:--"
ClockLbl.Parent = TopPill

local IconRow = Instance.new("Frame")
IconRow.Size = UDim2.new(0, 224, 1, 0)
IconRow.Position = UDim2.new(0, 82, 0, 0)
IconRow.BackgroundTransparency = 1
IconRow.ZIndex = 3
IconRow.Parent = TopPill

local IconLayout = Instance.new("UIListLayout")
IconLayout.FillDirection = Enum.FillDirection.Horizontal
IconLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
IconLayout.VerticalAlignment = Enum.VerticalAlignment.Center
IconLayout.Padding = UDim.new(0, 4)
IconLayout.Parent = IconRow

local BrandBtn = Instance.new("TextButton")
BrandBtn.Size = UDim2.new(0, 84, 0, 26)
BrandBtn.Position = UDim2.new(1, -92, 0.5, -13)
BrandBtn.BackgroundColor3 = Config.Accent
BrandBtn.Font = Enum.Font.GothamBold
BrandBtn.TextSize = 10
BrandBtn.TextColor3 = Config.Text
BrandBtn.ZIndex = 4
BrandBtn.Text = Config.Brand
BrandBtn.Parent = TopPill
round(BrandBtn, 13)

-- Floating NEAR Pill (hidden until active)
local NearPill = Instance.new("TextButton")
NearPill.Size = UDim2.new(0, 158, 0, 32)
NearPill.Position = UDim2.new(0.72, 0, 0.25, 0)
NearPill.BackgroundColor3 = Config.Bg
NearPill.Font = Enum.Font.GothamBold
NearPill.TextSize = 10
NearPill.TextColor3 = Config.Text
NearPill.Text = "NEAR - Face Bang"
NearPill.Visible = false
NearPill.Parent = Gui
round(NearPill, 10)
stroke(NearPill, Config.Accent, 1, 0.35)
drag(NearPill)

-- Dropdown Menu (CLOSED by default)
local Menu = Instance.new("Frame")
Menu.Name = "DropdownMenu"
Menu.AnchorPoint = Vector2.new(1, 0)
Menu.Size = UDim2.new(0, 404, 0, 0)
Menu.Position = UDim2.new(1, -12, 0, 52)
Menu.BackgroundColor3 = Config.Bg
Menu.ClipsDescendants = true
Menu.Visible = false
Menu.Parent = Gui
round(Menu, 14)
local menuStroke = stroke(Menu, Config.Accent, 1.25, 0.22)

local MenuBanner = Instance.new("ImageLabel")
MenuBanner.Size = UDim2.new(1, 0, 0, 56)
MenuBanner.BackgroundTransparency = 1
MenuBanner.ScaleType = Enum.ScaleType.Crop
MenuBanner.ImageTransparency = 0.65
MenuBanner.ZIndex = 1
MenuBanner.Parent = Menu

-- Safe banner loader with fallback
task.spawn(function()
	local applied = false
	if Config.BannerAssetId ~= "" then
		Banner.Image = Config.BannerAssetId
		MenuBanner.Image = Config.BannerAssetId
		applied = true
	end
	if not applied and isfile and writefile and (getcustomasset or getsynasset) then
		pcall(function()
			local path = "dietcoke_banner.jpg"
			if not isfile(path) and game.HttpGet then
				local data = game:HttpGet(Config.BannerUrl, true)
				if data and #data > 100 then writefile(path, data) end
			end
			if isfile(path) then
				local fn = getcustomasset or getsynasset
				local asset = fn(path)
				if asset and asset ~= "" then
					Banner.Image = asset
					MenuBanner.Image = asset
					applied = true
				end
			end
		end)
	end
	if not applied then
		Banner.ImageTransparency = 1
		MenuBanner.ImageTransparency = 1
	end
end)

local MenuHeader = Instance.new("TextLabel")
MenuHeader.Size = UDim2.new(1, -82, 0, 34)
MenuHeader.Position = UDim2.new(0, 12, 0, 10)
MenuHeader.BackgroundTransparency = 1
MenuHeader.Font = Enum.Font.GothamBold
MenuHeader.TextSize = 12
MenuHeader.TextColor3 = Config.Text
MenuHeader.TextXAlignment = Enum.TextXAlignment.Left
MenuHeader.ZIndex = 3
MenuHeader.Text = "DIETCOKE  •  Home"
MenuHeader.Parent = Menu

local StopPillBtn = Instance.new("TextButton")
StopPillBtn.Size = UDim2.new(0, 62, 0, 24)
StopPillBtn.Position = UDim2.new(1, -74, 0, 15)
StopPillBtn.BackgroundColor3 = Config.Card
StopPillBtn.Font = Enum.Font.GothamBold
StopPillBtn.TextSize = 9
StopPillBtn.TextColor3 = Config.Accent
StopPillBtn.ZIndex = 3
StopPillBtn.Text = "STOP"
StopPillBtn.Parent = Menu
round(StopPillBtn, 7)

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -16, 1, -64)
Scroll.Position = UDim2.new(0, 8, 0, 58)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 3
Scroll.ScrollBarImageColor3 = Config.Accent
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.ZIndex = 3
Scroll.Parent = Menu

local List = Instance.new("UIListLayout")
List.Padding = UDim.new(0, 7)
List.Parent = Scroll

local function setMenuOpen(open)
	State.Open = open
	if open then
		Menu.Visible = true
		tween(Menu, { Size = UDim2.new(0, 404, 0, 324) }, 0.2)
	else
		tween(Menu, { Size = UDim2.new(0, 404, 0, 0) }, 0.14)
		task.delay(0.15, function()
			if not State.Open then Menu.Visible = false end
		end)
	end
end

local function clearScroll()
	for _, v in ipairs(Scroll:GetChildren()) do
		if not v:IsA("UIListLayout") then v:Destroy() end
	end
end

local function makeRowBtn(txt, cb, active)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -4, 0, 30)
	b.BackgroundColor3 = active and Config.Accent or Config.Card
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.TextColor3 = Config.Text
	b.ZIndex = 4
	b.Text = txt
	b.Parent = Scroll
	round(b, 8)
	stroke(b, active and Config.AccentBright or Config.Panel, 1, 0.45)
	b.MouseButton1Click:Connect(cb)
	return b
end

local function renderModule(mod)
	State.ActiveModule = mod
	MenuHeader.Text = "DIETCOKE  •  " .. mod
	clearScroll()

	if mod == "Home" then
		makeRowBtn("User: " .. LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")", function() end)
		makeRowBtn("Rejoin Server", function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
		makeRowBtn("Server Hop", function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
		makeRowBtn("Copy Discord", function() if setclipboard then setclipboard("discord.gg/dietcoke") end end)

	elseif mod == "Target" then
		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -4, 0, 30)
		box.BackgroundColor3 = Config.Card
		box.Font = Enum.Font.GothamMedium
		box.TextSize = 10
		box.TextColor3 = Config.Text
		box.PlaceholderText = "Type jamun -> auto selects BBZ_JAMUN..."
		box.Text = State.Target and State.Target.Name or ""
		box.ClearTextOnFocus = false
		box.ZIndex = 4
		box.Parent = Scroll
		round(box, 8)
		box:GetPropertyChangedSignal("Text"):Connect(function()
			State.Target = smartPick(box.Text)
		end)
		for _, a in ipairs({ "Face Bang", "Backshots", "Headsit", "Kiss", "Backpack", "Headpat", "Propose", "Hug", "Chest Lube", "Spectate", "Unview", "Fling" }) do
			makeRowBtn(a, function()
				runAttach(a)
				NearPill.Text = "NEAR - " .. a
				NearPill.Visible = true
			end, State.NearAction == a and State.AttachConn ~= nil)
		end

	elseif mod == "Move" then
		makeRowBtn("Speed 36: " .. (State.SpeedOn and "ON" or "OFF"), function()
			State.SpeedOn = not State.SpeedOn
			local h = getHum()
			if h then h.WalkSpeed = State.SpeedOn and 36 or 16 end
			renderModule("Move")
		end, State.SpeedOn)
		makeRowBtn("Noclip: " .. (State.Noclip and "ON" or "OFF"), function()
			State.Noclip = not State.Noclip
			renderModule("Move")
		end, State.Noclip)
		makeRowBtn("Toggle Gravity (196 / 60)", function()
			workspace.Gravity = (workspace.Gravity == 196.2) and 60 or 196.2
		end)

	elseif mod == "Protect" then
		for _, k in ipairs({ "AntiVoid", "AntiAFK", "AntiSit" }) do
			makeRowBtn(k .. ": " .. (State[k] and "ON" or "OFF"), function()
				State[k] = not State[k]
				renderModule("Protect")
			end, State[k])
		end

	elseif mod == "Cmds" then
		for _, c in ipairs({ ";tp", ";bring", ";view", ";unview", ";ws 36", ";jp 80", ";noclip", ";re", ";spin", ";orbit", ";stop" }) do
			makeRowBtn("Run " .. c, function()
				local parts = string.split(string.sub(c, 2), " ")
				local cmd, arg = parts[1], tonumber(parts[2])
				local r, h = getRoot(), getHum()
				local tr = State.Target and getRoot(State.Target)
				if cmd == "tp" and r and tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, 3)
				elseif cmd == "bring" and r and tr then tr.CFrame = r.CFrame * CFrame.new(0, 0, -3)
				elseif cmd == "view" and State.Target and getHum(State.Target) then workspace.CurrentCamera.CameraSubject = getHum(State.Target)
				elseif cmd == "unview" and h then workspace.CurrentCamera.CameraSubject = h
				elseif cmd == "ws" and h and arg then h.WalkSpeed = arg
				elseif cmd == "jp" and h and arg then h.UseJumpPower = true h.JumpPower = arg
				elseif cmd == "noclip" then State.Noclip = not State.Noclip
				elseif cmd == "re" and h then h.Health = 0
				elseif cmd == "spin" then
					clearLoops()
					State.SpinConn = RunService.Heartbeat:Connect(function()
						local nr, ntr = getRoot(), State.Target and getRoot(State.Target)
						if nr and ntr then nr.CFrame = ntr.CFrame * CFrame.Angles(0, tick() * 14, 0) end
					end)
				elseif cmd == "orbit" then
					clearLoops()
					State.OrbitConn = RunService.Heartbeat:Connect(function()
						local nr, ntr = getRoot(), State.Target and getRoot(State.Target)
						if nr and ntr then
							local a = tick() * 4
							nr.CFrame = CFrame.new(ntr.Position + Vector3.new(math.cos(a) * 4, 0, math.sin(a) * 4), ntr.Position)
						end
					end)
				elseif cmd == "stop" then clearLoops() NearPill.Visible = false
				end
			end)
		end

	elseif mod == "Chat" then
		makeRowBtn("Send Msg", function() chatSend(State.SpamMsg) end)
		makeRowBtn("Spam: " .. (State.Spamming and "ON" or "OFF"), function()
			State.Spamming = not State.Spamming
			renderModule("Chat")
		end, State.Spamming)

	elseif mod == "Visuals" then
		for _, v in ipairs({ "Default", "Realistic", "Noir" }) do
			makeRowBtn("Preset: " .. v, function()
				applyVisualPreset(v)
				renderModule("Visuals")
			end, State.VisualPreset == v)
		end

	elseif mod == "Options" then
		makeRowBtn("Stop All Loops", function() clearLoops() NearPill.Visible = false end)
		makeRowBtn("Reset Rig", function()
			clearLoops()
			local h = getHum()
			if h then h.Health = 0 end
		end)
	end
end

-- Module Icon Buttons in Top-Right Pill (with fallback tag)
local Modules = {
	{ id = "Home",    tag = "H" },
	{ id = "Target",  tag = "T" },
	{ id = "Move",    tag = "M" },
	{ id = "Protect", tag = "P" },
	{ id = "Cmds",    tag = "</>" },
	{ id = "Chat",    tag = "C" },
	{ id = "Visuals", tag = "V" },
	{ id = "Options", tag = "O" },
}
local iconBtns = {}
for _, m in ipairs(Modules) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 24, 0, 24)
	b.BackgroundColor3 = Config.Card
	b.BackgroundTransparency = 0.25
	b.Text = ""
	b.ZIndex = 4
	b.Parent = IconRow
	round(b, 6)
	iconBtns[m.id] = b

	local img = Instance.new("ImageLabel")
	img.Size = UDim2.new(0, 14, 0, 14)
	img.Position = UDim2.new(0.5, -7, 0.5, -7)
	img.BackgroundTransparency = 1
	img.Image = ModuleIcons[m.id] or ""
	img.ImageColor3 = Config.Text
	img.ZIndex = 5
	img.Parent = b

	local fallback = Instance.new("TextLabel")
	fallback.Size = UDim2.new(1, 0, 1, 0)
	fallback.BackgroundTransparency = 1
	fallback.Font = Enum.Font.GothamBold
	fallback.TextSize = 8
	fallback.TextColor3 = Config.Muted
	fallback.Text = m.tag
	fallback.Visible = (not img.IsLoaded)
	fallback.ZIndex = 6
	fallback.Parent = b

	img:GetPropertyChangedSignal("IsLoaded"):Connect(function()
		fallback.Visible = not img.IsLoaded
	end)

	b.MouseButton1Click:Connect(function()
		if State.Open and State.ActiveModule == m.id then
			setMenuOpen(false)
		else
			renderModule(m.id)
			setMenuOpen(true)
			for k, btn in pairs(iconBtns) do
				btn.BackgroundColor3 = (k == m.id) and Config.AccentDark or Config.Card
			end
		end
	end)
end

BrandBtn.MouseButton1Click:Connect(function()
	if State.Open then
		setMenuOpen(false)
	else
		renderModule(State.ActiveModule)
		setMenuOpen(true)
	end
end)
StopPillBtn.MouseButton1Click:Connect(function()
	clearLoops()
	NearPill.Visible = false
end)
NearPill.MouseButton1Click:Connect(function() runAttach(State.NearAction) end)

-- Loops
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
	local h, r = getHum(), getRoot()
	if h and State.AntiSit then h.Sit = false end
	if r and State.AntiVoid and r.Position.Y < -60 then r.CFrame = CFrame.new(0, 24, 0) end
	if acc >= 1 then
		local ping = 0
		pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
		ClockLbl.Text = os.date("%I:%M %p")
		if State.Open then
			MenuHeader.Text = string.format("DIETCOKE • %s | %d FPS | %dms", State.ActiveModule, frames, ping)
		end
		frames, acc = 0, 0
	end
end)
