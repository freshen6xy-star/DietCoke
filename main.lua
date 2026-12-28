-- DIETCOKE Hub (JAMUN-Style White Glow UI, Drift Car BG, Smart Pick, Delayless)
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
	Discord = "https://discord.gg/AJkXtHgY9v",
	-- Upload drift car image (62988_2.jpg) to Roblox Decals/Images for guaranteed load, or keep banner.jpg in repo
	BannerAssetId = "",
	BannerUrl = "https://raw.githubusercontent.com/freshen6xy-star/DietCoke/main/banner.jpg",
	GlowWhite = Color3.fromRGB(242, 244, 250),
	GlowDim = Color3.fromRGB(95, 100, 118),
	Bg = Color3.fromRGB(11, 11, 14),
	Panel = Color3.fromRGB(19, 19, 23),
	Card = Color3.fromRGB(26, 26, 31),
	Accent = Color3.fromRGB(224, 34, 58), -- Used sparingly for active state/badges
	Text = Color3.fromRGB(245, 245, 250),
	Muted = Color3.fromRGB(155, 158, 172),
	Prefix = ";",
}

local ModuleIcons = {
	Home     = "rbxassetid://10723407389",
	Main     = "rbxassetid://10734884548",
	Move     = "rbxassetid://10734982144",
	Protect  = "rbxassetid://10734976739",
	Chat     = "rbxassetid://10723434711",
	Themes   = "rbxassetid://10723346959",
	Commands = "rbxassetid://10734943448",
	Emotes   = "rbxassetid://10734934585",
	Visuals  = "rbxassetid://10734950309",
}

local State = {
	Open = false,
	ActiveTab = "Home",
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
	SavedCFrame = nil,
	FPS = 60,
	Ping = 0,
}

local function round(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = inst
	return c
end

local function whiteGlow(inst, thick, trans)
	local s = Instance.new("UIStroke")
	s.Thickness = thick or 1.25
	s.Transparency = trans or 0.25
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = Config.GlowWhite
	s.Parent = inst

	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Config.GlowWhite),
		ColorSequenceKeypoint.new(0.5, Config.GlowDim),
		ColorSequenceKeypoint.new(1, Config.GlowWhite),
	})
	g.Rotation = 35
	g.Parent = s
	return s, g
end

local function tween(inst, props, t)
	local ok, tw = pcall(function()
		return TweenService:Create(inst, TweenInfo.new(t or 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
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

-- Gui
local Gui = Instance.new("ScreenGui")
Gui.Name = "DietCoke_Hub"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = PlayerGui

-- Top-Right JAMUN-Style Pill (Time + Icons + Drift Car BG + Avatar + DIETCOKE)
local TopPill = Instance.new("Frame")
TopPill.AnchorPoint = Vector2.new(1, 0)
TopPill.Size = UDim2.new(0, 440, 0, 40)
TopPill.Position = UDim2.new(1, -12, 0, 8)
TopPill.BackgroundColor3 = Config.Bg
TopPill.ClipsDescendants = true
TopPill.Parent = Gui
round(TopPill, 20)
whiteGlow(TopPill, 1.25, 0.25)
drag(TopPill)

local PillCarBG = Instance.new("ImageLabel")
PillCarBG.Size = UDim2.new(1, 0, 1, 0)
PillCarBG.BackgroundTransparency = 1
PillCarBG.ScaleType = Enum.ScaleType.Crop
PillCarBG.ImageTransparency = 0.55
PillCarBG.ZIndex = 1
PillCarBG.Parent = TopPill

local TimeLbl = Instance.new("TextLabel")
TimeLbl.Size = UDim2.new(0, 68, 1, 0)
TimeLbl.Position = UDim2.new(0, 12, 0, 0)
TimeLbl.BackgroundTransparency = 1
TimeLbl.Font = Enum.Font.GothamBold
TimeLbl.TextSize = 10
TimeLbl.TextColor3 = Config.Text
TimeLbl.TextXAlignment = Enum.TextXAlignment.Left
TimeLbl.ZIndex = 3
TimeLbl.Text = "7:06 PM"
TimeLbl.Parent = TopPill

local IconRow = Instance.new("Frame")
IconRow.Size = UDim2.new(0, 245, 1, 0)
IconRow.Position = UDim2.new(0, 80, 0, 0)
IconRow.BackgroundTransparency = 1
IconRow.ZIndex = 3
IconRow.Parent = TopPill

local IconLayout = Instance.new("UIListLayout")
IconLayout.FillDirection = Enum.FillDirection.Horizontal
IconLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
IconLayout.VerticalAlignment = Enum.VerticalAlignment.Center
IconLayout.Padding = UDim.new(0, 4)
IconLayout.Parent = IconRow

local BrandChip = Instance.new("TextButton")
BrandChip.Size = UDim2.new(0, 102, 0, 28)
BrandChip.Position = UDim2.new(1, -110, 0.5, -14)
BrandChip.BackgroundColor3 = Config.Panel
BrandChip.Text = ""
BrandChip.ZIndex = 4
BrandChip.Parent = TopPill
round(BrandChip, 14)
whiteGlow(BrandChip, 1, 0.35)

local Avatar = Instance.new("ImageLabel")
Avatar.Size = UDim2.new(0, 22, 0, 22)
Avatar.Position = UDim2.new(0, 3, 0.5, -11)
Avatar.BackgroundColor3 = Config.Card
Avatar.ZIndex = 5
Avatar.Parent = BrandChip
round(Avatar, 11)
pcall(function()
	Avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150"
end)

local BrandText = Instance.new("TextLabel")
BrandText.Size = UDim2.new(1, -30, 1, 0)
BrandText.Position = UDim2.new(0, 28, 0, 0)
BrandText.BackgroundTransparency = 1
BrandText.Font = Enum.Font.GothamBold
BrandText.TextSize = 9.5
BrandText.TextColor3 = Config.Text
BrandText.TextXAlignment = Enum.TextXAlignment.Left
BrandText.ZIndex = 5
BrandText.Text = Config.Brand
BrandText.Parent = BrandChip

-- Floating NEAR Action Pill
local NearPill = Instance.new("TextButton")
NearPill.Size = UDim2.new(0, 152, 0, 34)
NearPill.Position = UDim2.new(0.70, 0, 0.25, 0)
NearPill.BackgroundColor3 = Config.Bg
NearPill.Font = Enum.Font.GothamBold
NearPill.TextSize = 10.5
NearPill.TextColor3 = Config.Text
NearPill.Text = "NEAR - Face Bang"
NearPill.Parent = Gui
round(NearPill, 10)
whiteGlow(NearPill, 1.15, 0.3)
drag(NearPill)

-- Main Window (CLOSED by default)
local Window = Instance.new("Frame")
Window.AnchorPoint = Vector2.new(1, 0)
Window.Size = UDim2.new(0, 440, 0, 336)
Window.Position = UDim2.new(1, -12, 0, 56)
Window.BackgroundColor3 = Config.Bg
Window.ClipsDescendants = true
Window.Visible = false
Window.Parent = Gui
round(Window, 14)
whiteGlow(Window, 1.35, 0.22)

local WinCarBG = Instance.new("ImageLabel")
WinCarBG.Size = UDim2.new(1, 0, 1, 0)
WinCarBG.BackgroundTransparency = 1
WinCarBG.ScaleType = Enum.ScaleType.Crop
WinCarBG.ImageTransparency = 0.78
WinCarBG.ZIndex = 1
WinCarBG.Parent = Window

local WinOverlay = Instance.new("Frame")
WinOverlay.Size = UDim2.new(1, 0, 1, 0)
WinOverlay.BackgroundColor3 = Config.Bg
WinOverlay.BackgroundTransparency = 0.42
WinOverlay.BorderSizePixel = 0
WinOverlay.ZIndex = 2
WinOverlay.Parent = Window

-- Safe Drift Car BG Loader
task.spawn(function()
	local applied = false
	if Config.BannerAssetId ~= "" then
		PillCarBG.Image = Config.BannerAssetId
		WinCarBG.Image = Config.BannerAssetId
		applied = true
	end
	if not applied and isfile and writefile and (getcustomasset or getsynasset) then
		pcall(function()
			local path = "dietcoke_drift.jpg"
			if not isfile(path) and game.HttpGet then
				local data = game:HttpGet(Config.BannerUrl, true)
				if data and #data > 100 then writefile(path, data) end
			end
			if isfile(path) then
				local fn = getcustomasset or getsynasset
				local asset = fn(path)
				if asset and asset ~= "" then
					PillCarBG.Image = asset
					WinCarBG.Image = asset
					applied = true
				end
			end
		end)
	end
	if not applied then
		PillCarBG.ImageTransparency = 1
		WinCarBG.ImageTransparency = 1
	end
end)

local WinTop = Instance.new("Frame")
WinTop.Size = UDim2.new(1, -16, 0, 34)
WinTop.Position = UDim2.new(0, 8, 0, 8)
WinTop.BackgroundTransparency = 1
WinTop.ZIndex = 4
WinTop.Parent = Window

local WinTitle = Instance.new("TextLabel")
WinTitle.Size = UDim2.new(1, -120, 1, 0)
WinTitle.BackgroundTransparency = 1
WinTitle.Font = Enum.Font.GothamBold
WinTitle.TextSize = 12
WinTitle.TextColor3 = Config.Text
WinTitle.TextXAlignment = Enum.TextXAlignment.Left
WinTitle.Text = "DIETCOKE  •  Home"
WinTitle.Parent = WinTop

local StopBtn = Instance.new("TextButton")
StopBtn.Size = UDim2.new(0, 62, 0, 24)
StopBtn.Position = UDim2.new(1, -94, 0.5, -12)
StopBtn.BackgroundColor3 = Config.Card
StopBtn.Font = Enum.Font.GothamBold
StopBtn.TextSize = 9
StopBtn.TextColor3 = Config.Text
StopBtn.Text = "STOP"
StopBtn.Parent = WinTop
round(StopBtn, 7)
whiteGlow(StopBtn, 0.9, 0.45)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Position = UDim2.new(1, -24, 0.5, -12)
CloseBtn.BackgroundColor3 = Config.Card
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 10
CloseBtn.TextColor3 = Config.Text
CloseBtn.Text = "X"
CloseBtn.Parent = WinTop
round(CloseBtn, 12)
whiteGlow(CloseBtn, 0.9, 0.45)

local TabStrip = Instance.new("ScrollingFrame")
TabStrip.Size = UDim2.new(1, -16, 0, 28)
TabStrip.Position = UDim2.new(0, 8, 0, 44)
TabStrip.BackgroundTransparency = 1
TabStrip.ScrollBarThickness = 2
TabStrip.CanvasSize = UDim2.new(0, 650, 0, 0)
TabStrip.ZIndex = 4
TabStrip.Parent = Window

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 5)
TabLayout.Parent = TabStrip

local Body = Instance.new("ScrollingFrame")
Body.Size = UDim2.new(1, -16, 1, -82)
Body.Position = UDim2.new(0, 8, 0, 78)
Body.BackgroundTransparency = 1
Body.ScrollBarThickness = 3
Body.ScrollBarImageColor3 = Config.GlowWhite
Body.CanvasSize = UDim2.new(0, 0, 0, 0)
Body.AutomaticCanvasSize = Enum.AutomaticSize.Y
Body.ZIndex = 4
Body.Parent = Window

local BodyList = Instance.new("UIListLayout")
BodyList.Padding = UDim.new(0, 7)
BodyList.Parent = Body

local function clearBody()
	for _, ch in ipairs(Body:GetChildren()) do
		if not ch:IsA("UIListLayout") then ch:Destroy() end
	end
end

local function makeCard(h)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -4, 0, h)
	f.BackgroundColor3 = Config.Card
	f.BackgroundTransparency = 0.22
	f.ZIndex = 5
	f.Parent = Body
	round(f, 10)
	whiteGlow(f, 0.95, 0.45)
	return f
end

local function makeBtn(parent, txt, pos, size, cb, active)
	local b = Instance.new("TextButton")
	b.Position = pos
	b.Size = size
	b.BackgroundColor3 = active and Config.Accent or Config.Panel
	b.BackgroundTransparency = active and 0.12 or 0.22
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.TextColor3 = Config.Text
	b.Text = txt
	b.ZIndex = 6
	b.Parent = parent
	round(b, 8)
	whiteGlow(b, 0.85, active and 0.2 or 0.52)
	b.MouseButton1Click:Connect(cb)
	return b
end

local function renderTab(tab)
	State.ActiveTab = tab
	WinTitle.Text = "DIETCOKE  •  " .. tab
	clearBody()

	if tab == "Home" then
		local card = makeCard(112)
		local av = Instance.new("ImageLabel")
		av.Size = UDim2.new(0, 56, 0, 56)
		av.Position = UDim2.new(0, 12, 0, 12)
		av.BackgroundColor3 = Config.Panel
		av.ZIndex = 6
		av.Parent = card
		round(av, 28)
		whiteGlow(av, 1, 0.35)
		pcall(function() av.Image = Avatar.Image end)

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -86, 0, 24)
		title.Position = UDim2.new(0, 78, 0, 14)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBold
		title.TextSize = 14
		title.TextColor3 = Config.Text
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Text = "DietCoke  •  " .. LocalPlayer.DisplayName
		title.Parent = card

		local sub = Instance.new("TextLabel")
		sub.Size = UDim2.new(1, -86, 0, 20)
		sub.Position = UDim2.new(0, 78, 0, 38)
		sub.BackgroundTransparency = 1
		sub.Font = Enum.Font.GothamMedium
		sub.TextSize = 10
		sub.TextColor3 = Config.Muted
		sub.TextXAlignment = Enum.TextXAlignment.Left
		sub.Text = "@" .. LocalPlayer.Name .. "  |  Target: " .. (State.Target and State.Target.Name or "Nearest")
		sub.Parent = card

		makeBtn(card, "Copy Discord", UDim2.new(0, 12, 0, 76), UDim2.new(0.32, -8, 0, 26), function()
			if setclipboard then setclipboard(Config.Discord) end
		end, true)
		makeBtn(card, "Rejoin", UDim2.new(0.34, 0, 0, 76), UDim2.new(0.32, -8, 0, 26), function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end)
		makeBtn(card, "Server Hop", UDim2.new(0.68, 0, 0, 76), UDim2.new(0.32, -14, 0, 26), function()
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		end)

		local statsCard = makeCard(62)
		local stLbl = Instance.new("TextLabel")
		stLbl.Size = UDim2.new(1, -20, 1, 0)
		stLbl.Position = UDim2.new(0, 10, 0, 0)
		stLbl.BackgroundTransparency = 1
		stLbl.Font = Enum.Font.GothamBold
		stLbl.TextSize = 11
		stLbl.TextColor3 = Config.Text
		stLbl.TextXAlignment = Enum.TextXAlignment.Left
		stLbl.Text = string.format("FPS: %d   |   Ping: %dms   |   Players: %d/%d", State.FPS, State.Ping, #Players:GetPlayers(), Players.MaxPlayers)
		stLbl.Parent = statsCard

	elseif tab == "Main" then
		local card = makeCard(234)
		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -124, 0, 28)
		box.Position = UDim2.new(0, 10, 0, 10)
		box.BackgroundColor3 = Config.Panel
		box.Font = Enum.Font.GothamMedium
		box.TextSize = 10
		box.TextColor3 = Config.Text
		box.PlaceholderText = "Type jamun -> auto picks BBZ_JAMUN..."
		box.Text = State.Target and State.Target.Name or ""
		box.ClearTextOnFocus = false
		box.ZIndex = 6
		box.Parent = card
		round(box, 7)

		local tag = Instance.new("TextLabel")
		tag.Size = UDim2.new(0, 108, 0, 28)
		tag.Position = UDim2.new(1, -118, 0, 10)
		tag.BackgroundColor3 = Config.Panel
		tag.Font = Enum.Font.GothamBold
		tag.TextSize = 9
		tag.TextColor3 = Config.Text
		tag.Text = State.Target and State.Target.Name or "AUTO NEAREST"
		tag.Parent = card
		round(tag, 7)
		whiteGlow(tag, 0.8, 0.45)

		box:GetPropertyChangedSignal("Text"):Connect(function()
			local m = smartPick(box.Text)
			if m then State.Target = m tag.Text = m.Name
			elseif box.Text == "" then State.Target = nil tag.Text = "AUTO NEAREST" end
		end)

		local acts = { "Face Bang", "Backshots", "Headsit", "Kiss", "Backpack", "Headpat", "Propose", "Hug", "Chest Lube", "Spectate", "Unview", "Fling" }
		for i, a in ipairs(acts) do
			local c = (i - 1) % 3
			local r = math.floor((i - 1) / 3)
			makeBtn(card, a, UDim2.new(c / 3, 10, 0, 48 + r * 44), UDim2.new(1 / 3, -14, 0, 34), function()
				runAttach(a)
				NearPill.Text = "NEAR - " .. a
			end, State.NearAction == a and State.AttachConn ~= nil)
		end

	elseif tab == "Move" then
		local card = makeCard(112)
		makeBtn(card, "Speed 36: " .. (State.SpeedOn and "ON" or "OFF"), UDim2.new(0, 10, 0, 14), UDim2.new(0.48, -12, 0, 36), function()
			State.SpeedOn = not State.SpeedOn
			local h = getHum()
			if h then h.WalkSpeed = State.SpeedOn and 36 or 16 end
			renderTab("Move")
		end, State.SpeedOn)
		makeBtn(card, "Noclip: " .. (State.Noclip and "ON" or "OFF"), UDim2.new(0.52, 2, 0, 14), UDim2.new(0.48, -12, 0, 36), function()
			State.Noclip = not State.Noclip
			renderTab("Move")
		end, State.Noclip)
		makeBtn(card, "Toggle Gravity (196 / 60)", UDim2.new(0, 10, 0, 60), UDim2.new(1, -20, 0, 36), function()
			workspace.Gravity = (workspace.Gravity == 196.2) and 60 or 196.2
		end)

	elseif tab == "Protect" then
		local card = makeCard(132)
		for i, k in ipairs({ "AntiVoid", "AntiAFK", "AntiSit" }) do
			makeBtn(card, k .. ": " .. (State[k] and "ON" or "OFF"), UDim2.new(0, 10, 0, 12 + (i - 1) * 38), UDim2.new(1, -20, 0, 32), function()
				State[k] = not State[k]
				renderTab("Protect")
			end, State[k])
		end

	elseif tab == "Chat" then
		local card = makeCard(104)
		makeBtn(card, "Send", UDim2.new(0, 10, 0, 32), UDim2.new(0.32, -8, 0, 36), function() chatSend(State.SpamMsg) end)
		makeBtn(card, "Spam", UDim2.new(0.34, 0, 0, 32), UDim2.new(0.32, -8, 0, 36), function() State.Spamming = true end, State.Spamming)
		makeBtn(card, "Stop", UDim2.new(0.68, 0, 0, 32), UDim2.new(0.32, -14, 0, 36), function() State.Spamming = false end)

	elseif tab == "Commands" then
		local card = makeCard(210)
		local cmds = { ";tp", ";bring", ";view", ";unview", ";ws 36", ";jp 80", ";noclip", ";re", ";spin", ";orbit", ";stop" }
		for i, c in ipairs(cmds) do
			local col = (i - 1) % 3
			local row = math.floor((i - 1) / 3)
			makeBtn(card, c, UDim2.new(col / 3, 10, 0, 12 + row * 46), UDim2.new(1 / 3, -14, 0, 36), function()
				local p = string.split(string.sub(c, 2), " ")
				local cmd, arg = p[1], tonumber(p[2])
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
				elseif cmd == "stop" then clearLoops() end
			end)
		end

	elseif tab == "Visuals" then
		local card = makeCard(104)
		for i, v in ipairs({ "Default", "Realistic", "Noir" }) do
			makeBtn(card, v, UDim2.new((i - 1) / 3, 10, 0, 32), UDim2.new(1 / 3, -14, 0, 36), function()
				pcall(function()
					if v == "Realistic" then Lighting.Brightness = 2.4 Lighting.GlobalShadows = true
					elseif v == "Noir" then Lighting.Brightness = 0.9 Lighting.GlobalShadows = true
					else Lighting.Brightness = 1.6 end
				end)
			end)
		end

	elseif tab == "Themes" or tab == "Emotes" then
		local card = makeCard(92)
		makeBtn(card, "Clear Loops & Reset Rig", UDim2.new(0, 10, 0, 26), UDim2.new(1, -20, 0, 40), function()
			clearLoops()
			local h = getHum()
			if h then h.Health = 0 end
		end)
	end
end

-- Top Pill Icon Buttons
local tabOrder = { "Home", "Main", "Move", "Protect", "Chat", "Themes", "Commands", "Emotes", "Visuals" }
local tabButtons = {}
for _, name in ipairs(tabOrder) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 24, 0, 24)
	b.BackgroundColor3 = Config.Card
	b.BackgroundTransparency = 0.25
	b.Text = ""
	b.ZIndex = 4
	b.Parent = IconRow
	round(b, 6)
	tabButtons[name] = b

	local img = Instance.new("ImageLabel")
	img.Size = UDim2.new(0, 13, 0, 13)
	img.Position = UDim2.new(0.5, -6.5, 0.5, -6.5)
	img.BackgroundTransparency = 1
	img.Image = ModuleIcons[name] or ""
	img.ImageColor3 = Config.Text
	img.ZIndex = 5
	img.Parent = b

	local tb = Instance.new("TextButton")
	tb.Size = UDim2.new(0, 72, 1, 0)
	tb.BackgroundColor3 = (name == "Home") and Config.Accent or Config.Card
	tb.Font = Enum.Font.GothamBold
	tb.TextSize = 9.5
	tb.TextColor3 = Config.Text
	tb.Text = name
	tb.Parent = TabStrip
	round(tb, 7)
	whiteGlow(tb, 0.8, 0.45)
	tabButtons[name] = { pill = b, tab = tb }

	local function openTab()
		State.Open = true
		Window.Visible = true
		renderTab(name)
		for k, pair in pairs(tabButtons) do
			local on = (k == name)
			pair.tab.BackgroundColor3 = on and Config.Accent or Config.Card
			pair.pill.BackgroundColor3 = on and Config.Accent or Config.Card
		end
	end
	b.MouseButton1Click:Connect(openTab)
	tb.MouseButton1Click:Connect(openTab)
end

local function toggleWindow()
	State.Open = not State.Open
	Window.Visible = State.Open
	if State.Open then renderTab(State.ActiveTab) end
end
BrandChip.MouseButton1Click:Connect(toggleWindow)
CloseBtn.MouseButton1Click:Connect(toggleWindow)
StopBtn.MouseButton1Click:Connect(clearLoops)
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
		State.FPS, State.Ping = frames, ping
		TimeLbl.Text = os.date("%I:%M %p")
		frames, acc = 0, 0
	end
end)
