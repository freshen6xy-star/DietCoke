-- DietCoke (Jamun-Style Layout, Red Theme, Delayless)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("DietCokeHub")
if old then old:Destroy() end

local Config = {
	Name = "DIETCOKE",
	Accent = Color3.fromRGB(220, 38, 60),
	Bg = Color3.fromRGB(11, 11, 13),
	Panel = Color3.fromRGB(18, 17, 20),
	Card = Color3.fromRGB(26, 24, 29),
	Text = Color3.fromRGB(244, 244, 248),
	Muted = Color3.fromRGB(155, 152, 162),
	Target = nil,
	WalkSpeed = 16,
	SpeedOn = false,
	FlyOn = false,
	FlyMode = "Glide",
	AntiVoid = false,
	AntiFling = false,
	AntiAFK = true,
	AntiSit = false,
	Spamming = false,
	SpamText = "DietCoke",
	ActiveTab = "Main",
	ActiveDrawer = "None",
	TopBarFixed = true,
}

local function round(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = inst
end

local function border(inst, color, t)
	local s = Instance.new("UIStroke")
	s.Color = color or Color3.fromRGB(65, 30, 38)
	s.Thickness = t or 1
	s.Transparency = 0.25
	s.Parent = inst
end

local function drag(frame, handle)
	handle = handle or frame
	local active, startInput, startPos
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			if frame.Name == "MainWindow" and Config.TopBarFixed then return end
			active = true
			startInput = i.Position
			startPos = frame.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then active = false end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if active and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startInput
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

local function chatSend(msg)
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

local function getRoot(plr)
	plr = plr or LocalPlayer
	return plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
end

local function getHum(plr)
	plr = plr or LocalPlayer
	return plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "DietCokeHub"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.Parent = PlayerGui

-- Top HUD Bar (Clock + Brand + Quick Toggles)
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(0, 340, 0, 34)
TopBar.Position = UDim2.new(0.5, -170, 0, 10)
TopBar.BackgroundColor3 = Config.Bg
TopBar.Parent = Gui
round(TopBar, 10)
border(TopBar, Config.Accent, 1.2)

local TopText = Instance.new("TextLabel")
TopText.Size = UDim2.new(1, -16, 1, 0)
TopText.Position = UDim2.new(0, 8, 0, 0)
TopText.BackgroundTransparency = 1
TopText.Font = Enum.Font.GothamBold
TopText.TextSize = 11
TopText.TextColor3 = Config.Text
TopText.TextXAlignment = Enum.TextXAlignment.Left
TopText.Text = "DIETCOKE  |  --:--  |  FPS --"
TopText.Parent = TopBar

-- Floating Action Pill (Video's "NEAR - Face Bang" equivalent)
local NearPill = Instance.new("TextButton")
NearPill.Size = UDim2.new(0, 152, 0, 34)
NearPill.Position = UDim2.new(0.68, 0, 0.25, 0)
NearPill.BackgroundColor3 = Config.Panel
NearPill.Font = Enum.Font.GothamBold
NearPill.TextSize = 11
NearPill.TextColor3 = Config.Text
NearPill.Text = "NEAR - Face Bump"
NearPill.Parent = Gui
round(NearPill, 10)
border(NearPill, Config.Accent, 1.2)
drag(NearPill)

-- Right-Upper Floating Rail (7 Modules + Home)
local Rail = Instance.new("Frame")
Rail.Name = "RightUpperRail"
Rail.AnchorPoint = Vector2.new(1, 0)
Rail.Size = UDim2.new(0, 56, 0, 310)
Rail.Position = UDim2.new(1, -10, 0, 54)
Rail.BackgroundColor3 = Config.Bg
Rail.Parent = Gui
round(Rail, 12)
border(Rail, Config.Accent, 1.2)
drag(Rail)

local RailList = Instance.new("UIListLayout")
RailList.Padding = UDim.new(0, 4)
RailList.HorizontalAlignment = Enum.HorizontalAlignment.Center
RailList.Parent = Rail

local RailPad = Instance.new("UIPadding")
RailPad.PaddingTop = UDim.new(0, 6)
RailPad.Parent = Rail

-- Main Window
local Main = Instance.new("Frame")
Main.Name = "MainWindow"
Main.Size = UDim2.new(0, 470, 0, 330)
Main.Position = UDim2.new(0.5, -235, 0.5, -165)
Main.BackgroundColor3 = Config.Bg
Main.Parent = Gui
round(Main, 12)
border(Main, Config.Accent, 1.3)
drag(Main)

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 38)
Header.BackgroundColor3 = Config.Panel
Header.Parent = Main
round(Header, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.5, 0, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextColor3 = Config.Text
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Text = "DIETCOKE"
Title.Parent = Header

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -16, 0, 30)
TabBar.Position = UDim2.new(0, 8, 0, 44)
TabBar.BackgroundTransparency = 1
TabBar.Parent = Main

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 6)
TabLayout.Parent = TabBar

local Body = Instance.new("ScrollingFrame")
Body.Size = UDim2.new(1, -20, 1, -86)
Body.Position = UDim2.new(0, 10, 0, 80)
Body.BackgroundTransparency = 1
Body.ScrollBarThickness = 3
Body.CanvasSize = UDim2.new(0, 0, 0, 0)
Body.AutomaticCanvasSize = Enum.AutomaticSize.Y
Body.Parent = Main

local BodyGrid = Instance.new("UIGridLayout")
BodyGrid.CellSize = UDim2.new(0, 140, 0, 34)
BodyGrid.CellPadding = UDim2.new(0, 8, 0, 8)
BodyGrid.Parent = Body

local function clearBody()
	for _, v in ipairs(Body:GetChildren()) do
		if v:IsA("GuiObject") then v:Destroy() end
	end
end

local function addBtn(label, cb)
	local b = Instance.new("TextButton")
	b.BackgroundColor3 = Config.Card
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.TextColor3 = Config.Text
	b.Text = label
	b.Parent = Body
	round(b, 7)
	border(b, Config.Accent, 0.8)
	b.MouseButton1Click:Connect(cb)
	return b
end

local function renderTab(tab)
	Config.ActiveTab = tab
	Title.Text = "DIETCOKE  •  " .. tab
	clearBody()

	if tab == "Main" then
		local actions = {
			"Face Bump", "Backshots", "Headsit", "Kiss", "Backpack", "Headpat",
			"Propose", "Loot", "Hug", "Chest Lube", "Spectate", "Fling"
		}
		for _, act in ipairs(actions) do
			addBtn(act, function()
				local r, tr = getRoot(), getRoot(Config.Target)
				if r and tr then
					if act == "Spectate" then
						workspace.CurrentCamera.CameraSubject = getHum(Config.Target)
					elseif act == "Fling" then
						r.CFrame = tr.CFrame
						r.AssemblyAngularVelocity = Vector3.new(0, 9999, 0)
					else
						r.CFrame = tr.CFrame * CFrame.new(0, 0, 2.5)
					end
				end
			end)
		end
		addBtn("Click Target Tool", function()
			local tool = Instance.new("Tool")
			tool.Name = "DietCoke Target"
			tool.RequiresHandle = false
			tool.Activated:Connect(function()
				local mouse = LocalPlayer:GetMouse()
				local hit = mouse.Target
				if hit and hit.Parent then
					local plr = Players:GetPlayerFromCharacter(hit.Parent) or Players:GetPlayerFromCharacter(hit.Parent.Parent)
					if plr then Config.Target = plr end
				end
			end)
			tool.Parent = LocalPlayer.Backpack
		end)
	elseif tab == "Move" then
		addBtn("Speed 36", function()
			Config.SpeedOn = not Config.SpeedOn
			local h = getHum()
			if h then h.WalkSpeed = Config.SpeedOn and 36 or 16 end
		end)
		for _, mode in ipairs({ "Glide", "HoverCraft", "Aura", "Caravan" }) do
			addBtn("Mode: " .. mode, function() Config.FlyMode = mode end)
		end
	elseif tab == "Protection" then
		for _, name in ipairs({ "AntiVoid", "AntiFling", "AntiSit" }) do
			addBtn(name .. " Toggle", function()
				Config[name] = not Config[name]
			end)
		end
	elseif tab == "VC Bypass" then
		addBtn("VC Status Check", function() chatSend("VC check ready") end)
	elseif tab == "Auto Radio" then
		for _, p in ipairs({ "SuperPass", "Zombie", "Ninja", "Mage", "Astronaut", "Rivals" }) do
			addBtn("Pack: " .. p, function() end)
		end
	elseif tab == "Chat" then
		addBtn("Send Msg", function() chatSend(Config.SpamText) end)
		addBtn("Toggle Spam", function() Config.Spamming = not Config.Spamming end)
	elseif tab == "Themes" then
		local swatches = {
			{ "DietCoke Red", Color3.fromRGB(220, 38, 60) },
			{ "Pink UI", Color3.fromRGB(236, 72, 153) },
			{ "Crimson", Color3.fromRGB(153, 27, 27) },
			{ "Slate", Color3.fromRGB(148, 163, 184) },
		}
		for _, s in ipairs(swatches) do
			addBtn(s[1], function()
				Config.Accent = s[2]
				border(TopBar, Config.Accent, 1.2)
				border(Rail, Config.Accent, 1.2)
				border(Main, Config.Accent, 1.3)
				border(NearPill, Config.Accent, 1.2)
			end)
		end
	elseif tab == "Settings" then
		addBtn("Fixed TopBar", function() Config.TopBarFixed = not Config.TopBarFixed end)
		addBtn("Reset Rig Limbs", function()
			local char = LocalPlayer.Character
			if not char then return end
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") then p.LocalTransparencyModifier = 0 end
			end
		end)
	end
end

local Tabs = { "Main", "Move", "Protection", "VC Bypass", "Auto Radio", "Chat", "Themes", "Settings" }
for _, t in ipairs(Tabs) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 54, 1, 0)
	btn.BackgroundColor3 = Config.Card
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 9
	btn.TextColor3 = Config.Text
	btn.Text = t
	btn.Parent = TabBar
	round(btn, 6)
	btn.MouseButton1Click:Connect(function() renderTab(t) end)
end

local RailModules = { "Home", "Anim", "Grav", "Mod", "Rag", "Tool", "Voice", "Opt" }
for _, rm in ipairs(RailModules) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 46, 0, 32)
	b.BackgroundColor3 = Config.Card
	b.Font = Enum.Font.GothamBold
	b.TextSize = 9
	b.TextColor3 = Config.Text
	b.Text = rm
	b.Parent = Rail
	round(b, 7)
	border(b, Config.Accent, 0.7)
	b.MouseButton1Click:Connect(function()
		if rm == "Home" then renderTab("Main")
		elseif rm == "Anim" then renderTab("Main")
		elseif rm == "Grav" then workspace.Gravity = (workspace.Gravity == 196.2) and 60 or 196.2
		elseif rm == "Mod" then renderTab("Move")
		elseif rm == "Rag" then renderTab("Protection")
		elseif rm == "Tool" then renderTab("Main")
		elseif rm == "Voice" then renderTab("VC Bypass")
		elseif rm == "Opt" then renderTab("Settings")
		end
	end)
end

NearPill.MouseButton1Click:Connect(function()
	local r, tr = getRoot(), getRoot(Config.Target)
	if r and tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, 2.5) end
end)

renderTab("Main")

-- Anti-Void, Anti-Sit & HUD Loop
task.spawn(function()
	while Gui.Parent do
		if Config.Spamming then chatSend(Config.SpamText) end
		task.wait(2)
	end
end)

local acc, frames = 0, 0
RunService.RenderStepped:Connect(function(dt)
	frames += 1
	acc += dt
	local h = getHum()
	local r = getRoot()
	if h and Config.AntiSit then h.Sit = false end
	if r and Config.AntiVoid and r.Position.Y < -50 then
		r.CFrame = CFrame.new(0, 20, 0)
	end
	if acc >= 1 then
		local ping = 0
		pcall(function()
			ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
		end)
		TopText.Text = string.format("DIETCOKE  |  %s  |  FPS %d  |  %dms", os.date("%H:%M"), frames, ping)
		acc, frames = 0, 0
	end
end)
