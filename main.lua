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
			local ev = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents
