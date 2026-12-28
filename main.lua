-- DIETCOKE Hub (Tap DIETCOKE -> Sidebar with Car BG + Home Details & Discord)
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
	-- Upload 62988_2.jpg to Roblox Decals/Images and put "rbxassetid://ID" here for instant load
	BannerAssetId = "",
	-- Or upload 62988_2.jpg as banner.jpg in freshen6xy-star/DietCoke (main)
	BannerUrl = "https://raw.githubusercontent.com/freshen6xy-star/DietCoke/main/banner.jpg",
	Accent = Color3.fromRGB(224, 34, 58),
	AccentBright = Color3.fromRGB(255, 92, 116),
	AccentDark = Color3.fromRGB(92, 16, 28),
	Bg = Color3.fromRGB(10, 10, 13),
	Panel = Color3.fromRGB(18, 16, 21),
	Card = Color3.fromRGB(26, 22, 28),
	Text = Color3.fromRGB(246, 245, 248),
	Muted = Color3.fromRGB(165, 160, 174),
	Prefix = ";",
}

local State = {
	SidebarOpen = false,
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
	FPS = 60,
	Ping = 0,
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

-- Minimal Top-Right Pill (Only DIETCOKE tap opens the Sidebar Menu)
local TopPill = Instance.new("Frame")
TopPill.AnchorPoint = Vector2.new(1, 0)
TopPill.Size = UDim2.new(0, 152, 0, 36)
TopPill.Position = UDim2.new(1, -12, 0, 8)
TopPill.BackgroundColor3 = Config.Bg
TopPill.ClipsDescendants = true
TopPill.Parent = Gui
round(TopPill, 18)
stroke(TopPill, Config.Accent, 1.25, 0.2)
drag(TopPill)

local BrandBtn = Instance.new("TextButton")
BrandBtn.Size = UDim2.new(1, -8, 1, -8)
BrandBtn.Position = UDim2.new(0, 4, 0, 4)
BrandBtn.BackgroundColor3 = Config.Accent
BrandBtn.Font = Enum.Font.GothamBold
BrandBtn.TextSize = 11
BrandBtn.TextColor3 = Config.Text
BrandBtn.Text = Config.Brand
BrandBtn.Parent = TopPill
round(BrandBtn, 14)

-- Floating NEAR Pill (hidden until active)
local NearPill = Instance.new("TextButton")
NearPill.Size = UDim2.new(0, 156, 0, 32)
NearPill.Position = UDim2.new(0.70, 0, 0.24, 0)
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

-- Sidebar Menu (CLOSED by default, Car BG Image)
local SidebarMenu = Instance.new("Frame")
SidebarMenu.Name = "SidebarMenu"
SidebarMenu.AnchorPoint = Vector2.new(1, 0)
SidebarMenu.Size = UDim2.new(0, 360, 0, 0)
SidebarMenu.Position = UDim2.new(1, -12, 0, 50)
SidebarMenu.BackgroundColor3 = Config.Bg
SidebarMenu.ClipsDescendants = true
SidebarMenu.Visible = false
SidebarMenu.Parent = Gui
round(SidebarMenu, 14)
stroke(SidebarMenu, Config.Accent, 1.3, 0.2)

local SidebarBG = Instance.new("ImageLabel")
SidebarBG.Name = "CarBackground"
SidebarBG.Size = UDim2.new(1, 0, 1, 0)
SidebarBG.BackgroundTransparency = 1
SidebarBG.ScaleType = Enum.ScaleType.Crop
SidebarBG.ImageTransparency = 0.42
SidebarBG.ZIndex = 1
SidebarBG.Parent = SidebarMenu

local BGShade = Instance.new("Frame")
BGShade.Size = UDim2.new(1, 0, 1, 0)
BGShade.BackgroundColor3 = Config.Bg
BGShade.BackgroundTransparency = 0.48
BGShade.BorderSizePixel = 0
BGShade.ZIndex = 2
BGShade.Parent = SidebarMenu

-- Safe car banner loader
task.spawn(function()
	local okAsset = false
	if Config.BannerAssetId ~= "" then
		SidebarBG.Image = Config.BannerAssetId
		okAsset = true
	end
	if not okAsset and isfile and writefile and (getcustomasset or getsynasset) then
		pcall(function()
			local path = "dietcoke_car_bg.jpg"
			if not isfile(path) and game.HttpGet then
				local data = game:HttpGet(Config.BannerUrl, true)
				if data and #data > 100 then writefile(path, data) end
			end
			if isfile(path) then
				local fn = getcustomasset or getsynasset
				local asset = fn(path)
				if asset and asset ~= "" then
					SidebarBG.Image = asset
					okAsset = true
				end
			end
		end)
	end
	if not okAsset then
		SidebarBG.ImageTransparency = 1
	end
end)

local MenuTop = Instance.new("Frame")
MenuTop.Size = UDim2.new(1, -16, 0, 34)
MenuTop.Position = UDim2.new(0, 8, 0, 8)
MenuTop.BackgroundTransparency = 1
MenuTop.ZIndex = 4
MenuTop.Parent = SidebarMenu

local MenuTitle = Instance.new("TextLabel")
MenuTitle.Size = UDim2.new(1, -76, 1, 0)
MenuTitle.BackgroundTransparency = 1
MenuTitle.Font = Enum.Font.GothamBold
MenuTitle.TextSize = 12
MenuTitle.TextColor3 = Config.Text
MenuTitle.TextXAlignment = Enum.TextXAlignment.Left
MenuTitle.Text = "DIETCOKE  •  Home"
MenuTitle.Parent = MenuTop

local StopBtn = Instance.new("TextButton")
StopBtn.Size = UDim2.new(0, 66, 0, 26)
StopBtn.Position = UDim2.new(1, -66, 0.5, -13)
StopBtn.BackgroundColor3 = Config.AccentDark
StopBtn.Font = Enum.Font.GothamBold
StopBtn.TextSize = 9
StopBtn.TextColor3 = Config.Text
StopBtn.Text = "STOP"
StopBtn.Parent = MenuTop
round(StopBtn, 7)

-- Module Strip inside Sidebar Menu
local ModStrip = Instance.new("ScrollingFrame")
ModStrip.Size = UDim2.new(1, -16, 0, 30)
ModStrip.Position = UDim2.new(0, 8, 0, 44)
ModStrip.BackgroundTransparency = 1
ModStrip.ScrollBarThickness = 2
ModStrip.CanvasSize = UDim2.new(0, 560, 0, 0)
ModStrip.ZIndex = 4
ModStrip.Parent = SidebarMenu

local ModLayout = Instance.new("UIListLayout")
ModLayout.FillDirection = Enum.FillDirection.Horizontal
ModLayout.Padding = UDim.new(0, 5)
ModLayout.Parent = ModStrip

-- Module Body
local Body = Instance.new("ScrollingFrame")
Body.Size = UDim2.new(1, -16, 1, -84)
Body.Position = UDim2.new(0, 8, 0, 80)
Body.BackgroundTransparency = 1
Body.ScrollBarThickness = 3
Body.ScrollBarImageColor3 = Config.Accent
Body.CanvasSize = UDim2.new(0, 0, 0, 0)
Body.AutomaticCanvasSize = Enum.AutomaticSize.Y
Body.ZIndex = 4
Body.Parent = SidebarMenu

local BodyList = Instance.new("UIListLayout")
BodyList.Padding = UDim.new(0, 7)
BodyList.Parent = Body

local function clearBody()
	for _, ch in ipairs(Body:GetChildren()) do
		if not ch:IsA("UIListLayout") then ch:Destroy() end
	end
end

local function makeCard(txt)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -4, 0, 66)
	f.BackgroundColor3 = Config.Card
	f.BackgroundTransparency = 0.2
	f.ZIndex = 5
	f.Parent = Body
	round(f, 9)
	stroke(f, Config.Panel, 1, 0.4)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -14, 1, -10)
	l.Position = UDim2.new(0, 7, 0, 5)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamMedium
	l.TextSize = 10
	l.TextColor3 = Config.Text
	l.TextWrapped = true
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Top
	l.Text = txt
	l.Parent = f
	return f
end

local function makeBtn(txt, cb, active)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -4, 0, 30)
	b.BackgroundColor3 = active and Config.Accent or Config.Card
	b.BackgroundTransparency = active and 0.05 or 0.18
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.TextColor3 = Config.Text
	b.ZIndex = 5
	b.Text = txt
	b.Parent = Body
	round(b, 8)
	stroke(b, active and Config.AccentBright or Config.Panel, 1, 0.4)
	b.MouseButton1Click:Connect(cb)
	return b
end

local function renderModule(mod)
	State.ActiveModule = mod
	MenuTitle.Text = "DIETCOKE  •  " .. mod
	clearBody()

	if mod == "Home" then
		makeCard(string.format(
			"Player: %s (@%s)\nUserId: %d  |  PlaceId: %d\nTarget: %s",
			LocalPlayer.DisplayName,
			LocalPlayer.Name,
			LocalPlayer.UserId,
			game.PlaceId,
			State.Target and (State.Target.DisplayName .. " (@" .. State.Target.Name .. ")") or "Nearest"
		))
		makeBtn("Copy Discord: " .. Config.Discord, function()
			if setclipboard then setclipboard(Config.Discord) end
		end, true)
		makeBtn("Rejoin Server", function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end)
		makeBtn("Server Hop", function()
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		end)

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
		box.ZIndex = 5
		box.Parent = Body
		round(box, 8)
		box:GetPropertyChangedSignal("Text"):Connect(function()
			State.Target = smartPick(box.Text)
		end)
		for _, a in ipairs({ "Face Bang", "Backshots", "Headsit", "Kiss", "Backpack", "Headpat", "Propose", "Hug", "Chest Lube", "Spectate", "Unview", "Fling" }) do
			makeBtn(a, function()
				runAttach(a)
				NearPill.Text = "NEAR - " .. a
				NearPill.Visible = true
			end, State.NearAction == a and State.AttachConn ~= nil)
		end

	elseif mod == "Move" then
		makeBtn("Speed 36: " .. (State.SpeedOn and "ON" or "OFF"), function()
			State.SpeedOn = not State.SpeedOn
			local h = getHum()
			if h then h.WalkSpeed = State.SpeedOn and 36 or 16 end
			renderModule("Move")
		end, State.SpeedOn)
		makeBtn("Noclip: " .. (State.Noclip and "ON" or "OFF"), function()
			State.Noclip = not State.Noclip
			renderModule("Move")
		end, State.Noclip)
		makeBtn("Toggle Gravity (196 / 60)", function()
			workspace.Gravity = (workspace.Gravity == 196.2) and 60 or 196.2
		end)

	elseif mod == "Protect" then
		for _, k in ipairs({ "AntiVoid", "AntiAFK", "AntiSit" }) do
			makeBtn(k .. ": " .. (State[k] and "ON" or "OFF"), function()
				State[k] = not State[k]
				renderModule("Protect")
			end, State[k])
		end

	elseif mod == "Cmds" then
		for _, c in ipairs({ ";tp", ";bring", ";view", ";unview", ";ws 36", ";jp 80", ";noclip", ";re", ";spin", ";orbit", ";stop" }) do
			makeBtn("Run " .. c, function()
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
		makeBtn("Send Msg", function() chatSend(State.SpamMsg) end)
		makeBtn("Spam: " .. (State.Spamming and "ON" or "OFF"), function()
			State.Spamming = not State.Spamming
			renderModule("Chat")
		end, State.Spamming)

	elseif mod == "Visuals" then
		for _, v in ipairs({ "Default", "Realistic", "Noir" }) do
			makeBtn("Preset: " .. v, function()
				State.VisualPreset = v
				pcall(function()
					if v == "Realistic" then Lighting.Brightness = 2.4 Lighting.GlobalShadows = true
					elseif v == "Noir" then Lighting.Brightness = 0.9 Lighting.GlobalShadows = true
					else Lighting.Brightness = 1.6 end
				end)
				renderModule("Visuals")
			end, State.VisualPreset == v)
		end

	elseif mod == "Options" then
		makeBtn("Stop All Loops", function() clearLoops() NearPill.Visible = false end)
		makeBtn("Reset Rig", function()
			clearLoops()
			local h = getHum()
			if h then h.Health = 0 end
		end)
	end
end

local modButtons = {}
for _, name in ipairs({ "Home", "Target", "Move", "Protect", "Cmds", "Chat", "Visuals", "Options" }) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 66, 1, 0)
	b.BackgroundColor3 = (name == "Home") and Config.Accent or Config.Card
	b.Font = Enum.Font.GothamBold
	b.TextSize = 9
	b.TextColor3 = Config.Text
	b.Text = name
	b.Parent = ModStrip
	round(b, 7)
	modButtons[name] = b
	b.MouseButton1Click:Connect(function()
		for k, btn in pairs(modButtons) do
			btn.BackgroundColor3 = (k == name) and Config.Accent or Config.Card
		end
		renderModule(name)
	end)
end

local function setSidebar(open)
	State.SidebarOpen = open
	if open then
		renderModule(State.ActiveModule)
		SidebarMenu.Visible = true
		tween(SidebarMenu, { Size = UDim2.new(0, 360, 0, 330) }, 0.2)
	else
		tween(SidebarMenu, { Size = UDim2.new(0, 360, 0, 0) }, 0.14)
		task.delay(0.15, function()
			if not State.SidebarOpen then SidebarMenu.Visible = false end
		end)
	end
end

BrandBtn.MouseButton1Click:Connect(function() setSidebar(not State.SidebarOpen) end)
StopBtn.MouseButton1Click:Connect(function() clearLoops() NearPill.Visible = false end)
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
		frames, acc = 0, 0
	end
end)
