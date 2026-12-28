-- DIETCOKE Hub FINAL (Isolated Modules, Exact Pill Toggle, White Glow, Drift Car BG, Chat Cmds, Custom Speed & Fly/Run Anims)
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
	Prefix = ";",
	-- Upload drift car image to Roblox Decals/Images for guaranteed load, or keep banner.jpg in repo root
	BannerAssetId = "",
	BannerUrl = "https://raw.githubusercontent.com/freshen6xy-star/DietCoke/main/banner.jpg",
	GlowWhite = Color3.fromRGB(244, 246, 252),
	GlowDim = Color3.fromRGB(115, 120, 138),
	Bg = Color3.fromRGB(10, 10, 13),
	Panel = Color3.fromRGB(18, 18, 22),
	Card = Color3.fromRGB(25, 25, 30),
	Active = Color3.fromRGB(224, 34, 58),
	Text = Color3.fromRGB(246, 246, 250),
	Muted = Color3.fromRGB(160, 162, 176),
}

local ModuleIcons = {
	Home     = "rbxassetid://10723407389",
	Main     = "rbxassetid://10734884548",
	Move     = "rbxassetid://10734982144",
	Protect  = "rbxassetid://10734976739",
	Chat     = "rbxassetid://10723434711",
	Commands = "rbxassetid://10734943448",
	Emotes   = "rbxassetid://10734934585",
	Visuals  = "rbxassetid://10723346959",
	Themes   = "rbxassetid://10734950309",
}

local State = {
	MenuOpen = false,
	ActiveModule = "Home",
	Target = nil,
	NearAction = "Face Bang",
	AttachConn = nil,
	SpinConn = nil,
	OrbitConn = nil,
	FlyConn = nil,
	RunAnimConn = nil,
	SpeedOn = false,
	CustomSpeed = 200,
	FlyOn = false,
	FlySpeed = 85,
	RunAnimOn = true,
	Noclip = false,
	AntiVoid = false,
	AntiAFK = true,
	AntiSit = false,
	Spamming = false,
	SpamMsg = "DietCoke",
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
	s.Thickness = thick or 1.2
	s.Transparency = trans or 0.28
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
	return s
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

local function getChar(p) return (p or LocalPlayer).Character end
local function getHum(p)
	local c = getChar(p)
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function getRoot(p)
	local c = getChar(p)
	return c and c:FindFirstChild("HumanoidRootPart")
end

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

local function setFly(enabled)
	State.FlyOn = enabled
	if State.FlyConn then State.FlyConn:Disconnect() State.FlyConn = nil end
	local h, r = getHum(), getRoot()
	if not enabled then
		if h then h.PlatformStand = false end
		if r then r.AssemblyLinearVelocity = Vector3.zero end
		return
	end
	if not h or not r then return end
	h.PlatformStand = true
	State.FlyConn = RunService.RenderStepped:Connect(function()
		local ch, hr, cam = getHum(), getRoot(), workspace.CurrentCamera
		if not ch or not hr or not cam then return end
		local dir = Vector3.zero
		if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
			dir = ch.MoveDirection
			if dir.Magnitude > 0.05 then
				local look = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z).Unit
				local right = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z).Unit
				local f = dir:Dot(look)
				local s = dir:Dot(right)
				dir = (cam.CFrame.LookVector * f + cam.CFrame.RightVector * s)
			end
		else
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
		end
		if dir.Magnitude > 0.01 then dir = dir.Unit end
		hr.AssemblyLinearVelocity = dir * State.FlySpeed
		local pitch = dir.Magnitude > 0.01 and -0.35 or 0
		hr.CFrame = CFrame.lookAt(hr.Position, hr.Position + cam.CFrame.LookVector) * CFrame.Angles(pitch, 0, 0)
	end)
end

local Offsets = {
	["Face Bang"]  = CFrame.new(0, 0, -2.0) * CFrame.Angles(0, math.pi, 0),
	["Backshots"]  = CFrame.new(0, 0, 2.0),
	["Headsit"]    = CFrame.new(0, 2.35, 0.1),
	["Kiss"]       = CFrame.new(0, 0.15, -1.6) * CFrame.Angles(0, math.pi, 0),
	["Backpack"]   = CFrame.new(0, 1.15, 1.3),
	["Headpat"]    = CFrame.new(0, 2.7, -1.35) * CFrame.Angles(0, math.pi, 0),
	["Propose"]    = CFrame.new(0, 0, -3.0) * CFrame.Angles(0, math.pi, 0),
	["Hug"]        = CFrame.new(0, 0, -1.55) * CFrame.Angles(0, math.pi, 0),
	["Chest Lube"] = CFrame.new(0, -0.2, -1.8) * CFrame.Angles(0, math.pi, 0),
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

	local off = Offsets[mode] or CFrame.new(0, 0, 2.0)
	State.AttachConn = RunService.RenderStepped:Connect(function()
		local r, tr = getRoot(), getRoot(t)
		if not r or not tr then clearLoops() return end
		local pulse = (mode == "Face Bang" or mode == "Backshots") and (math.sin(tick() * 24) * 0.55) or 0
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

local function execChatCmd(raw)
	if typeof(raw) ~= "string" then return end
	local line = string.match(raw, "^%s*(.-)%s*$")
	if string.sub(line, 1, #Config.Prefix) ~= Config.Prefix then return end
	local body = string.sub(line, #Config.Prefix + 1)
	local parts = string.split(body, " ")
	local cmd = string.lower(parts[1] or "")
	local arg = parts[2]
	local r, h = getRoot(), getHum()

	if cmd == "tp" or cmd == "to" or cmd == "goto" then
		local p = smartPick(arg) or State.Target or nearestPlayer()
		if p then State.Target = p end
		if r and p and getRoot(p) then r.CFrame = getRoot(p).CFrame * CFrame.new(0, 0, 3) end
	elseif cmd == "bring" then
		local p = smartPick(arg) or State.Target or nearestPlayer()
		if r and p and getRoot(p) then getRoot(p).CFrame = r.CFrame * CFrame.new(0, 0, -3) end
	elseif cmd == "view" then
		local p = smartPick(arg) or State.Target or nearestPlayer()
		if p and getHum(p) then workspace.CurrentCamera.CameraSubject = getHum(p) end
	elseif cmd == "unview" and h then
		workspace.CurrentCamera.CameraSubject = h
	elseif cmd == "ws" and tonumber(arg) then
		State.CustomSpeed = math.clamp(tonumber(arg), 1, 500)
		State.SpeedOn = true
		if h then h.WalkSpeed = State.CustomSpeed end
	elseif cmd == "jp" and h and tonumber(arg) then
		h.UseJumpPower = true
		h.JumpPower = tonumber(arg)
	elseif cmd == "fly" then
		setFly(true)
	elseif cmd == "unfly" then
		setFly(false)
	elseif cmd == "noclip" then
		State.Noclip = not State.Noclip
	elseif cmd == "re" or cmd == "reset" then
		clearLoops()
		setFly(false)
		if h then h.Health = 0 end
	elseif cmd == "spin" then
		local p = smartPick(arg) or State.Target or nearestPlayer()
		State.Target = p
		clearLoops()
		State.SpinConn = RunService.RenderStepped:Connect(function()
			local nr, ntr = getRoot(), getRoot(p)
			if nr and ntr then nr.CFrame = ntr.CFrame * CFrame.Angles(0, tick() * 18, 0) end
		end)
	elseif cmd == "orbit" then
		local p = smartPick(arg) or State.Target or nearestPlayer()
		State.Target = p
		clearLoops()
		State.OrbitConn = RunService.RenderStepped:Connect(function()
			local nr, ntr = getRoot(), getRoot(p)
			if nr and ntr then
				local a = tick() * 6
				nr.CFrame = CFrame.new(ntr.Position + Vector3.new(math.cos(a) * 4, 0, math.sin(a) * 4), ntr.Position)
			end
		end)
	elseif cmd == "stop" then
		clearLoops()
		setFly(false)
	end
end

-- Chat listener (New TextChatService + Legacy)
pcall(function()
	TextChatService.MessageReceived:Connect(function(msg)
		if msg.TextSource and msg.TextSource.UserId == LocalPlayer.UserId then
			execChatCmd(msg.Text)
		end
	end)
end)
LocalPlayer.Chatted:Connect(execChatCmd)

-- Gui
local Gui = Instance.new("ScreenGui")
Gui.Name = "DietCoke_Hub"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = PlayerGui

-- Top Pill (Time + Module Icons + Avatar + DIETCOKE)
local TopPill = Instance.new("Frame")
TopPill.AnchorPoint = Vector2.new(1, 0)
TopPill.Size = UDim2.new(0, 446, 0, 40)
TopPill.Position = UDim2.new(1, -12, 0, 8)
TopPill.BackgroundColor3 = Config.Bg
TopPill.ClipsDescendants = true
TopPill.Parent = Gui
round(TopPill, 20)
whiteGlow(TopPill, 1.2, 0.25)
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
TimeLbl.Text = os.date("%I:%M %p")
TimeLbl.Parent = TopPill

local IconRow = Instance.new("Frame")
IconRow.Size = UDim2.new(0, 248, 1, 0)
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

local BrandChip = Instance.new("TextButton")
BrandChip.Size = UDim2.new(0, 104, 0, 28)
BrandChip.Position = UDim2.new(1, -112, 0.5, -14)
BrandChip.BackgroundColor3 = Config.Panel
BrandChip.Text = ""
BrandChip.ZIndex = 4
BrandChip.Parent = TopPill
round(BrandChip, 14)
whiteGlow(BrandChip, 1, 0.32)

local Avatar = Instance.new("ImageLabel")
Avatar.Size = UDim2.new(0, 22, 0, 22)
Avatar.Position = UDim2.new(0, 3, 0.5, -11)
Avatar.BackgroundColor3 = Config.Card
Avatar.ZIndex = 5
Avatar.Parent = BrandChip
round(Avatar, 11)
pcall(function() Avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150" end)

local BrandLbl = Instance.new("TextLabel")
BrandLbl.Size = UDim2.new(1, -30, 1, 0)
BrandLbl.Position = UDim2.new(0, 28, 0, 0)
BrandLbl.BackgroundTransparency = 1
BrandLbl.Font = Enum.Font.GothamBold
BrandLbl.TextSize = 9.5
BrandLbl.TextColor3 = Config.Text
BrandLbl.TextXAlignment = Enum.TextXAlignment.Left
BrandLbl.ZIndex = 5
BrandLbl.Text = Config.Brand
BrandLbl.Parent = BrandChip

-- Single Isolated Module Panel (NO multi-tab bar inside)
local Panel = Instance.new("Frame")
Panel.AnchorPoint = Vector2.new(1, 0)
Panel.Size = UDim2.new(0, 446, 0, 0)
Panel.Position = UDim2.new(1, -12, 0, 56)
Panel.BackgroundColor3 = Config.Bg
Panel.ClipsDescendants = true
Panel.Visible = false
Panel.Parent = Gui
round(Panel, 14)
whiteGlow(Panel, 1.3, 0.22)

local PanelCarBG = Instance.new("ImageLabel")
PanelCarBG.Size = UDim2.new(1, 0, 1, 0)
PanelCarBG.BackgroundTransparency = 1
PanelCarBG.ScaleType = Enum.ScaleType.Crop
PanelCarBG.ImageTransparency = 0.62
PanelCarBG.ZIndex = 1
PanelCarBG.Parent = Panel

local PanelShade = Instance.new("Frame")
PanelShade.Size = UDim2.new(1, 0, 1, 0)
PanelShade.BackgroundColor3 = Config.Bg
PanelShade.BackgroundTransparency = 0.45
PanelShade.BorderSizePixel = 0
PanelShade.ZIndex = 2
PanelShade.Parent = Panel

-- Banner Loader (AssetId -> HttpGet/Cache -> Fallback)
task.spawn(function()
	local okAsset = false
	if Config.BannerAssetId ~= "" then
		PillCarBG.Image = Config.BannerAssetId
		PanelCarBG.Image = Config.BannerAssetId
		okAsset = true
	end
	if not okAsset and isfile and writefile and (getcustomasset or getsynasset) then
		pcall(function()
			local path = "dietcoke_drift.jpg"
			if not isfile(path) and game.HttpGet then
				local body = game:HttpGet(Config.BannerUrl, true)
				if body and #body > 100 then writefile(path, body) end
			end
			if isfile(path) then
				local fn = getcustomasset or getsynasset
				local asset = fn(path)
				if asset and asset ~= "" then
					PillCarBG.Image = asset
					PanelCarBG.Image = asset
					okAsset = true
				end
			end
		end)
	end
	if not okAsset then
		PillCarBG.ImageTransparency = 1
		PanelCarBG.ImageTransparency = 1
	end
end)

local PanelHeader = Instance.new("Frame")
PanelHeader.Size = UDim2.new(1, -16, 0, 34)
PanelHeader.Position = UDim2.new(0, 8, 0, 8)
PanelHeader.BackgroundTransparency = 1
PanelHeader.ZIndex = 4
PanelHeader.Parent = Panel

local PanelTitle = Instance.new("TextLabel")
PanelTitle.Size = UDim2.new(1, -110, 1, 0)
PanelTitle.BackgroundTransparency = 1
PanelTitle.Font = Enum.Font.GothamBold
PanelTitle.TextSize = 12
PanelTitle.TextColor3 = Config.Text
PanelTitle.TextXAlignment = Enum.TextXAlignment.Left
PanelTitle.Text = "DIETCOKE  •  Home"
PanelTitle.Parent = PanelHeader

local StopBtn = Instance.new("TextButton")
StopBtn.Size = UDim2.new(0, 62, 0, 24)
StopBtn.Position = UDim2.new(1, -94, 0.5, -12)
StopBtn.BackgroundColor3 = Config.Card
StopBtn.Font = Enum.Font.GothamBold
StopBtn.TextSize = 9
StopBtn.TextColor3 = Config.Text
StopBtn.Text = "STOP"
StopBtn.Parent = PanelHeader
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
CloseBtn.Parent = PanelHeader
round(CloseBtn, 12)
whiteGlow(CloseBtn, 0.9, 0.45)

local Body = Instance.new("ScrollingFrame")
Body.Size = UDim2.new(1, -16, 1, -50)
Body.Position = UDim2.new(0, 8, 0, 46)
Body.BackgroundTransparency = 1
Body.ScrollBarThickness = 3
Body.ScrollBarImageColor3 = Config.GlowWhite
Body.CanvasSize = UDim2.new(0, 0, 0, 0)
Body.AutomaticCanvasSize = Enum.AutomaticSize.Y
Body.ZIndex = 4
Body.Parent = Panel

local BodyList = Instance.new("UIListLayout")
BodyList.Padding = UDim.new(0, 7)
BodyList.Parent = Body

local NearPill = Instance.new("TextButton")
NearPill.Size = UDim2.new(0, 152, 0, 34)
NearPill.Position = UDim2.new(0.70, 0, 0.25, 0)
NearPill.BackgroundColor3 = Config.Bg
NearPill.Font = Enum.Font.GothamBold
NearPill.TextSize = 10.5
NearPill.TextColor3 = Config.Text
NearPill.Text = "NEAR - Face Bang"
NearPill.Visible = false
NearPill.Parent = Gui
round(NearPill, 10)
whiteGlow(NearPill, 1.1, 0.3)
drag(NearPill)

local function clearBody()
	for _, ch in ipairs(Body:GetChildren()) do
		if not ch:IsA("UIListLayout") then ch:Destroy() end
	end
end

local function makeCard(h)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -4, 0, h)
	f.BackgroundColor3 = Config.Card
	f.BackgroundTransparency = 0.25
	f.ZIndex = 5
	f.Parent = Body
	round(f, 10)
	whiteGlow(f, 0.9, 0.48)
	return f
end

local function makeBtn(parent, txt, pos, size, cb, active)
	local b = Instance.new("TextButton")
	b.Position = pos
	b.Size = size
	b.BackgroundColor3 = active and Config.Active or Config.Panel
	b.BackgroundTransparency = active and 0.1 or 0.2
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.TextColor3 = Config.Text
	b.Text = txt
	b.ZIndex = 6
	b.Parent = parent
	round(b, 8)
	whiteGlow(b, 0.85, active and 0.2 or 0.55)
	b.MouseButton1Click:Connect(cb)
	return b
end

local function renderModule(mod)
	State.ActiveModule = mod
	PanelTitle.Text = "DIETCOKE  •  " .. mod
	clearBody()

	if mod == "Home" then
		local c = makeCard(124)
		local av = Instance.new("ImageLabel")
		av.Size = UDim2.new(0, 56, 0, 56)
		av.Position = UDim2.new(0, 12, 0, 12)
		av.BackgroundColor3 = Config.Panel
		av.ZIndex = 6
		av.Parent = c
		round(av, 28)
		whiteGlow(av, 1, 0.35)
		pcall(function() av.Image = Avatar.Image end)

		local l1 = Instance.new("TextLabel")
		l1.Size = UDim2.new(1, -84, 0, 22)
		l1.Position = UDim2.new(0, 78, 0, 12)
		l1.BackgroundTransparency = 1
		l1.Font = Enum.Font.GothamBold
		l1.TextSize = 13
		l1.TextColor3 = Config.Text
		l1.TextXAlignment = Enum.TextXAlignment.Left
		l1.Text = LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")"
		l1.Parent = c

		local l2 = Instance.new("TextLabel")
		l2.Size = UDim2.new(1, -84, 0, 34)
		l2.Position = UDim2.new(0, 78, 0, 34)
		l2.BackgroundTransparency = 1
		l2.Font = Enum.Font.GothamMedium
		l2.TextSize = 10
		l2.TextColor3 = Config.Muted
		l2.TextXAlignment = Enum.TextXAlignment.Left
		l2.TextWrapped = true
		l2.Text = string.format("ID: %d | Place: %d\nFPS: %d | Ping: %dms", LocalPlayer.UserId, game.PlaceId, State.FPS, State.Ping)
		l2.Parent = c

		makeBtn(c, "Copy Discord", UDim2.new(0, 12, 0, 82), UDim2.new(0.32, -8, 0, 28), function()
			if setclipboard then setclipboard(Config.Discord) end
		end, true)
		makeBtn(c, "Rejoin", UDim2.new(0.34, 0, 0, 82), UDim2.new(0.32, -8, 0, 28), function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end)
		makeBtn(c, "Server Hop", UDim2.new(0.68, 0, 0, 82), UDim2.new(0.32, -14, 0, 28), function()
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		end)

	elseif mod == "Main" then
		local c = makeCard(234)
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
		box.Parent = c
		round(box, 7)

		local tag = Instance.new("TextLabel")
		tag.Size = UDim2.new(0, 108, 0, 28)
		tag.Position = UDim2.new(1, -118, 0, 10)
		tag.BackgroundColor3 = Config.Panel
		tag.Font = Enum.Font.GothamBold
		tag.TextSize = 9
		tag.TextColor3 = Config.Text
		tag.Text = State.Target and State.Target.Name or "AUTO NEAREST"
		tag.Parent = c
		round(tag, 7)
		whiteGlow(tag, 0.8, 0.45)

		box:GetPropertyChangedSignal("Text"):Connect(function()
			local m = smartPick(box.Text)
			if m then State.Target = m tag.Text = m.Name
			elseif box.Text == "" then State.Target = nil tag.Text = "AUTO NEAREST" end
		end)

		local acts = { "Face Bang", "Backshots", "Headsit", "Kiss", "Backpack", "Headpat", "Propose", "Hug", "Chest Lube", "Spectate", "Unview", "Fling" }
		for i, a in ipairs(acts) do
			local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
			makeBtn(c, a, UDim2.new(col / 3, 10, 0, 48 + row * 44), UDim2.new(1 / 3, -14, 0, 34), function()
				runAttach(a)
				NearPill.Text = "NEAR - " .. a
				NearPill.Visible = true
			end, State.NearAction == a and State.AttachConn ~= nil)
		end

	elseif mod == "Move" then
		local c = makeCard(178)
		local spdBox = Instance.new("TextBox")
		spdBox.Size = UDim2.new(0.48, -12, 0, 32)
		spdBox.Position = UDim2.new(0, 10, 0, 12)
		spdBox.BackgroundColor3 = Config.Panel
		spdBox.Font = Enum.Font.GothamBold
		spdBox.TextSize = 11
		spdBox.TextColor3 = Config.Text
		spdBox.Text = tostring(State.CustomSpeed)
		spdBox.ClearTextOnFocus = false
		spdBox.ZIndex = 6
		spdBox.Parent = c
		round(spdBox, 8)
		spdBox.FocusLost:Connect(function()
			local n = tonumber(spdBox.Text)
			if n then State.CustomSpeed = math.clamp(n, 1, 500) end
		end)

		makeBtn(c, State.SpeedOn and "Speed: ON" or "Speed: OFF", UDim2.new(0.52, 2, 0, 12), UDim2.new(0.48, -12, 0, 32), function()
			State.SpeedOn = not State.SpeedOn
			local h = getHum()
			if h then h.WalkSpeed = State.SpeedOn and State.CustomSpeed or 16 end
			renderModule("Move")
		end, State.SpeedOn)

		makeBtn(c, State.FlyOn and "Fly: ON" or "Fly: OFF", UDim2.new(0, 10, 0, 54), UDim2.new(0.48, -12, 0, 34), function()
			setFly(not State.FlyOn)
			renderModule("Move")
		end, State.FlyOn)

		makeBtn(c, State.Noclip and "Noclip: ON" or "Noclip: OFF", UDim2.new(0.52, 2, 0, 54), UDim2.new(0.48, -12, 0, 34), function()
			State.Noclip = not State.Noclip
			renderModule("Move")
		end, State.Noclip)

		makeBtn(c, State.RunAnimOn and "Run Anim: ON" or "Run Anim: OFF", UDim2.new(0, 10, 0, 98), UDim2.new(0.48, -12, 0, 34), function()
			State.RunAnimOn = not State.RunAnimOn
			renderModule("Move")
		end, State.RunAnimOn)

		makeBtn(c, "Gravity 196 / 60", UDim2.new(0.52, 2, 0, 98), UDim2.new(0.48, -12, 0, 34), function()
			workspace.Gravity = (workspace.Gravity == 196.2) and 60 or 196.2
		end)

	elseif mod == "Protect" then
		local c = makeCard(132)
		for i, k in ipairs({ "AntiVoid", "AntiAFK", "AntiSit" }) do
			makeBtn(c, k .. ": " .. (State[k] and "ON" or "OFF"), UDim2.new(0, 10, 0, 12 + (i - 1) * 38), UDim2.new(1, -20, 0, 32), function()
				State[k] = not State[k]
				renderModule("Protect")
			end, State[k])
		end

	elseif mod == "Chat" then
		local c = makeCard(112)
		makeBtn(c, "Send", UDim2.new(0, 10, 0, 34), UDim2.new(0.32, -8, 0, 36), function() chatSend(State.SpamMsg) end)
		makeBtn(c, "Spam", UDim2.new(0.34, 0, 0, 34), UDim2.new(0.32, -8, 0, 36), function() State.Spamming = true end, State.Spamming)
		makeBtn(c, "Stop", UDim2.new(0.68, 0, 0, 34), UDim2.new(0.32, -14, 0, 36), function() State.Spamming = false end)

	elseif mod == "Commands" then
		local c = makeCard(176)
		local list = { ";tp <u", ";bring <u", ";view <u", ";ws 200", ";jp 90", ";fly", ";unfly", ";noclip", ";re", ";spin", ";orbit", ";stop" }
		for i, lbl in ipairs(list) do
			local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
			makeBtn(c, lbl, UDim2.new(col / 3, 10, 0, 10 + row * 40), UDim2.new(1 / 3, -14, 0, 32), function()
				local raw = string.gsub(lbl, " <u", "")
				execChatCmd(raw)
			end)
		end

	elseif mod == "Visuals" or mod == "Themes" or mod == "Emotes" then
		local c = makeCard(104)
		makeBtn(c, "Realistic Light", UDim2.new(0, 10, 0, 32), UDim2.new(0.48, -12, 0, 36), function()
			pcall(function() Lighting.Brightness = 2.4 Lighting.GlobalShadows = true end)
		end)
		makeBtn(c, "Clear Loops & Reset", UDim2.new(0.52, 2, 0, 32), UDim2.new(0.48, -12, 0, 36), function()
			clearLoops()
			setFly(false)
			local h = getHum()
			if h then h.Health = 0 end
		end)
	end
end

local function openModule(mod, forceToggle)
	if forceToggle and State.MenuOpen and State.ActiveModule == mod then
		State.MenuOpen = false
		tween(Panel, { Size = UDim2.new(0, 446, 0, 0) }, 0.16)
		task.delay(0.17, function() if not State.MenuOpen then Panel.Visible = false end end)
		return
	end
	State.MenuOpen = true
	Panel.Visible = true
	renderModule(mod)
	tween(Panel, { Size = UDim2.new(0, 446, 0, 316) }, 0.2)
end

local order = { "Home", "Main", "Move", "Protect", "Chat", "Commands", "Emotes", "Visuals", "Themes" }
for _, name in ipairs(order) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 24, 0, 24)
	b.BackgroundColor3 = Config.Card
	b.BackgroundTransparency = 0.25
	b.Text = ""
	b.ZIndex = 4
	b.Parent = IconRow
	round(b, 6)

	local img = Instance.new("ImageLabel")
	img.Size = UDim2.new(0, 13, 0, 13)
	img.Position = UDim2.new(0.5, -6.5, 0.5, -6.5)
	img.BackgroundTransparency = 1
	img.Image = ModuleIcons[name] or ""
	img.ImageColor3 = Config.Text
	img.ZIndex = 5
	img.Parent = b

	b.MouseButton1Click:Connect(function() openModule(name, true) end)
end

BrandChip.MouseButton1Click:Connect(function()
	if State.MenuOpen then
		State.MenuOpen = false
		tween(Panel, { Size = UDim2.new(0, 446, 0, 0) }, 0.16)
		task.delay(0.17, function() if not State.MenuOpen then Panel.Visible = false end end)
	else
		openModule(State.ActiveModule, false)
	end
end)

CloseBtn.MouseButton1Click:Connect(function()
	State.MenuOpen = false
	tween(Panel, { Size = UDim2.new(0, 446, 0, 0) }, 0.16)
	task.delay(0.17, function() if not State.MenuOpen then Panel.Visible = false end end)
end)

StopBtn.MouseButton1Click:Connect(function()
	clearLoops()
	setFly(false)
	NearPill.Visible = false
end)

NearPill.MouseButton1Click:Connect(function() runAttach(State.NearAction) end)

-- Run Anim + Noclip + Speed + Anti-AFK + HUD
RunService.Stepped:Connect(function()
	local h = getHum()
	if h then
		if State.SpeedOn and not State.FlyOn then h.WalkSpeed = State.CustomSpeed end
		if State.AntiSit then h.Sit = false end
		if State.RunAnimOn and not State.FlyOn and h.MoveDirection.Magnitude > 0.1 then
			h.HipHeight = math.clamp(h.HipHeight, 0, 2.5)
		end
	end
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
	local r = getRoot()
	if r and State.AntiVoid and r.Position.Y < -60 then r.CFrame = CFrame.new(0, 24, 0) end
	if acc >= 1 then
		local ping = 0
		pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
		State.FPS, State.Ping = frames, ping
		TimeLbl.Text = os.date("%I:%M %p")
		frames, acc = 0, 0
	end
end)
