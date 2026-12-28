local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local Stats = game:GetService("Stats")

local LP = Players.LocalPlayer
local UI = {}

local function corner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = inst
	return c
end

local function whiteGlow(Col, inst, thick, trans)
	local s = Instance.new("UIStroke")
	s.Color = Col.GlowWhite
	s.Thickness = thick or 1.2
	s.Transparency = trans or 0.25
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst

	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Col.GlowWhite),
		ColorSequenceKeypoint.new(0.5, Col.GlowDim),
		ColorSequenceKeypoint.new(1, Col.GlowWhite),
	})
	g.Rotation = 40
	g.Parent = s
	return s, g
end

local function tween(inst, props, t)
	local ok, tw = pcall(function()
		return TweenService:Create(inst, TweenInfo.new(t or 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	end)
	if ok and tw then tw:Play() end
end

local function applyBanner(Config, State, targets)
	task.spawn(function()
		local ok = false
		if Config.BannerAssetId and Config.BannerAssetId ~= "" then
			for _, img in ipairs(targets) do
				img.Image = Config.BannerAssetId
				img.ImageTransparency = State.BannerOpacity or 0.48
			end
			ok = true
		end
		if not ok and isfile and writefile and (getcustomasset or getsynasset) then
			pcall(function()
				local path = "dietcoke_drift_bg.jpg"
				if not isfile(path) and game.HttpGet then
					local data = game:HttpGet(Config.BannerUrl, true)
					if data and #data > 100 then writefile(path, data) end
				end
				if isfile(path) then
					local asset = (getcustomasset or getsynasset)(path)
					if asset and asset ~= "" then
						for _, img in ipairs(targets) do
							img.Image = asset
							img.ImageTransparency = State.BannerOpacity or 0.48
						end
						ok = true
					end
				end
			end)
		end
		if not ok then
			for _, img in ipairs(targets) do img.ImageTransparency = 1 end
		end
	end)
end

-- Safe tap binder for mobile + PC Executors (Delta/Codex/Fluxus)
local function bindTap(btn, fn)
	local last = 0
	local function fire()
		local now = tick()
		if now - last < 0.08 then return end
		last = now
		fn()
	end
	btn.Active = true
	btn.Selectable = true
	btn.Activated:Connect(fire)
	btn.MouseButton1Click:Connect(fire)
end

function UI.build(ctx)
	local Config, State, Engine, AnimCopy, Col = ctx.Config, ctx.State, ctx.Engine, ctx.AnimCopy, ctx.Config.Colors
	local PG = LP:WaitForChild("PlayerGui", 10)
	if not PG then return end

	pcall(function()
		local old = PG:FindFirstChild("DietCokeJamunUI")
		if old then old:Destroy() end
	end)

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "DietCokeJamunUI"
	ScreenGui.ResetOnSpawn = false
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.DisplayOrder = 100
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Parent = PG

	-- Compact Jamun-Style Panel (small, clean, zero overlap below TopCapsule)
	local W, H = 316, 326
	local Panel = Instance.new("Frame")
	Panel.Name = "MainGUI"
	Panel.Size = UDim2.fromOffset(W, H)
	Panel.AnchorPoint = Vector2.new(1, 0)
	Panel.Position = UDim2.new(1, -12, 0, 50)
	Panel.BackgroundColor3 = Col.Bg
	Panel.BackgroundTransparency = 0.08
	Panel.BorderSizePixel = 0
	Panel.Visible = false
	Panel.Active = true
	Panel.ClipsDescendants = true
	Panel.ZIndex = 20
	Panel.Parent = ScreenGui
	corner(Panel, 14)

	local PanelScale = Instance.new("UIScale")
	PanelScale.Scale = 1
	PanelScale.Parent = Panel

	local PanelBg = Instance.new("ImageLabel")
	PanelBg.Name = "DriftBg"
	PanelBg.Size = UDim2.fromScale(1, 1)
	PanelBg.BackgroundTransparency = 1
	PanelBg.ImageColor3 = Col.Text
	PanelBg.ImageTransparency = 1
	PanelBg.ScaleType = Enum.ScaleType.Crop
	PanelBg.ZIndex = 20
	PanelBg.Parent = Panel
	corner(PanelBg, 14)

	local PanelShade = Instance.new("Frame")
	PanelShade.Size = UDim2.fromScale(1, 1)
	PanelShade.BackgroundColor3 = Col.Bg
	PanelShade.BackgroundTransparency = 0.52
	PanelShade.BorderSizePixel = 0
	PanelShade.ZIndex = 21
	PanelShade.Parent = Panel

	local _, panelShim = whiteGlow(Col, Panel, 1.25, 0.25)

	-- Compact TitleBar
	local TitleBar = Instance.new("Frame")
	TitleBar.Size = UDim2.new(1, 0, 0, 34)
	TitleBar.BackgroundColor3 = Col.Panel
	TitleBar.BackgroundTransparency = 0.25
	TitleBar.BorderSizePixel = 0
	TitleBar.ZIndex = 30
	TitleBar.Parent = Panel
	corner(TitleBar, 14)

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Size = UDim2.new(1, -124, 1, 0)
	TitleLbl.Position = UDim2.fromOffset(12, 0)
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Font = Enum.Font.GothamBlack
	TitleLbl.TextSize = 11.5
	TitleLbl.TextColor3 = Col.Text
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	TitleLbl.Text = Config.TitleText
	TitleLbl.ZIndex = 31
	TitleLbl.Parent = TitleBar

	local StopBtn = Instance.new("TextButton")
	StopBtn.Size = UDim2.fromOffset(46, 20)
	StopBtn.Position = UDim2.new(1, -102, 0.5, -10)
	StopBtn.BackgroundColor3 = State.AccentOverride or Col.Accent
	StopBtn.Font = Enum.Font.GothamBold
	StopBtn.TextSize = 8.5
	StopBtn.TextColor3 = Col.Text
	StopBtn.Text = "STOP"
	StopBtn.ZIndex = 32
	StopBtn.Parent = TitleBar
	corner(StopBtn, 6)

	local MinBtn = Instance.new("TextButton")
	MinBtn.Size = UDim2.fromOffset(20, 20)
	MinBtn.Position = UDim2.new(1, -50, 0.5, -10)
	MinBtn.BackgroundColor3 = Col.Input
	MinBtn.Font = Enum.Font.GothamBold
	MinBtn.TextSize = 11
	MinBtn.TextColor3 = Col.Text2
	MinBtn.Text = "—"
	MinBtn.ZIndex = 32
	MinBtn.Parent = TitleBar
	corner(MinBtn, 10)

	local CloseBtn = Instance.new("TextButton")
	CloseBtn.Size = UDim2.fromOffset(20, 20)
	CloseBtn.Position = UDim2.new(1, -26, 0.5, -10)
	CloseBtn.BackgroundColor3 = State.AccentOverride or Col.Accent
	CloseBtn.Font = Enum.Font.GothamBold
	CloseBtn.TextSize = 12
	CloseBtn.TextColor3 = Col.Text
	CloseBtn.Text = "×"
	CloseBtn.ZIndex = 32
	CloseBtn.Parent = TitleBar
	corner(CloseBtn, 10)

	-- Compact Scroll Body
	local Content = Instance.new("ScrollingFrame")
	Content.Size = UDim2.new(1, -14, 1, -42)
	Content.Position = UDim2.fromOffset(7, 38)
	Content.BackgroundTransparency = 1
	Content.ScrollBarThickness = 2
	Content.ScrollBarImageColor3 = Col.GlowWhite
	Content.CanvasSize = UDim2.fromOffset(0, 0)
	Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Content.ZIndex = 25
	Content.Parent = Panel

	local ContentLayout = Instance.new("UIListLayout")
	ContentLayout.Padding = UDim.new(0, 6)
	ContentLayout.Parent = Content

	-- TopCapsule (Compact Island — High ZIndex for reliable Mobile Taps)
	local TopCapsule = Instance.new("Frame")
	TopCapsule.Name = "TopCapsule"
	TopCapsule.AnchorPoint = Vector2.new(1, 0)
	TopCapsule.Size = UDim2.fromOffset(210, 32)
	TopCapsule.Position = UDim2.new(1, -12, 0, 10)
	TopCapsule.BackgroundColor3 = Col.Bg
	TopCapsule.BackgroundTransparency = 0.08
	TopCapsule.ClipsDescendants = true
	TopCapsule.ZIndex = 100
	TopCapsule.Active = false
	TopCapsule.Parent = ScreenGui
	corner(TopCapsule, 16)
	local _, topShim = whiteGlow(Col, TopCapsule, 1.25, 0.22)

	local TopBg = Instance.new("ImageLabel")
	TopBg.Size = UDim2.fromScale(1, 1)
	TopBg.BackgroundTransparency = 1
	TopBg.Image = Config.TopBarAssetId
	TopBg.ImageTransparency = 0.5
	TopBg.ScaleType = Enum.ScaleType.Crop
	TopBg.Active = false
	TopBg.ZIndex = 100
	TopBg.Parent = TopCapsule
	corner(TopBg, 16)

	applyBanner(Config, State, { PanelBg, TopBg })

	local Inner = Instance.new("Frame")
	Inner.Size = UDim2.fromScale(1, 1)
	Inner.BackgroundTransparency = 1
	Inner.Active = false
	Inner.ZIndex = 110
	Inner.Parent = TopCapsule

	local InnerLayout = Instance.new("UIListLayout")
	InnerLayout.FillDirection = Enum.FillDirection.Horizontal
	InnerLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	InnerLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	InnerLayout.Padding = UDim.new(0, 4)
	InnerLayout.SortOrder = Enum.SortOrder.LayoutOrder
	InnerLayout.Parent = Inner

	local InnerPad = Instance.new("UIPadding")
	InnerPad.PaddingLeft = UDim.new(0, 8)
	InnerPad.PaddingRight = UDim.new(0, 8)
	InnerPad.Parent = Inner

	local WelcomeLbl = Instance.new("TextLabel")
	WelcomeLbl.BackgroundTransparency = 1
	WelcomeLbl.AutomaticSize = Enum.AutomaticSize.X
	WelcomeLbl.Size = UDim2.fromOffset(0, 18)
	WelcomeLbl.Font = Enum.Font.GothamMedium
	WelcomeLbl.TextSize = 10
	WelcomeLbl.TextColor3 = Col.Text2
	WelcomeLbl.Text = "Welcome, " .. tostring(LP.DisplayName or LP.Name)
	WelcomeLbl.LayoutOrder = 0
	WelcomeLbl.ZIndex = 115
	WelcomeLbl.Parent = Inner

	local ClockLbl = Instance.new("TextLabel")
	ClockLbl.BackgroundTransparency = 1
	ClockLbl.AutomaticSize = Enum.AutomaticSize.X
	ClockLbl.Size = UDim2.fromOffset(0, 18)
	ClockLbl.Font = Enum.Font.GothamBold
	ClockLbl.TextSize = 9.5
	ClockLbl.TextColor3 = Col.Text2
	ClockLbl.Text = os.date("%I:%M %p")
	ClockLbl.Visible = false
	ClockLbl.LayoutOrder = 1
	ClockLbl.ZIndex = 115
	ClockLbl.Parent = Inner

	local tabDefs = {
		{ "home", "⌂" },
		{ "target", "◎" },
		{ "character", "C" },
		{ "chat", "✦" },
		{ "commands", "</>" },
		{ "themes", "◈" },
	}
	local tabBtns = {}
	for i, def in ipairs(tabDefs) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(22, 22)
		b.BackgroundTransparency = 1
		b.Font = Enum.Font.GothamBold
		b.TextSize = 11
		b.TextColor3 = Col.Text
		b.Text = def[2]
		b.Visible = false
		b.LayoutOrder = 2 + i
		b.ZIndex = 125
		b.Parent = Inner
		tabBtns[def[1]] = b
	end

	local CapAv = Instance.new("ImageLabel")
	CapAv.Size = UDim2.fromOffset(18, 18)
	CapAv.BackgroundColor3 = Col.Card
	CapAv.LayoutOrder = 10
	CapAv.ZIndex = 120
	CapAv.Parent = Inner
	corner(CapAv, 9)
	pcall(function()
		CapAv.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=150&h=150"
	end)

	local BrandBtn = Instance.new("TextButton")
	BrandBtn.Size = UDim2.fromOffset(60, 22)
	BrandBtn.BackgroundTransparency = 1
	BrandBtn.Font = Enum.Font.GothamBlack
	BrandBtn.TextSize = 9.5
	BrandBtn.TextColor3 = Col.Text
	BrandBtn.Text = Config.Brand
	BrandBtn.LayoutOrder = 11
	BrandBtn.ZIndex = 125
	BrandBtn.Parent = Inner

	-- MinimizedCapsule
	local MinCap = Instance.new("TextButton")
	MinCap.Name = "MinimizedCapsule"
	MinCap.AnchorPoint = Vector2.new(0.5, 1)
	MinCap.Size = UDim2.fromOffset(154, 26)
	MinCap.Position = UDim2.new(0.5, 0, 1, -12)
	MinCap.BackgroundColor3 = Col.Panel
	MinCap.Text = Config.Brand .. "  •  " .. LP.DisplayName
	MinCap.Font = Enum.Font.GothamBold
	MinCap.TextSize = 9.5
	MinCap.TextColor3 = Col.Text
	MinCap.Visible = false
	MinCap.ZIndex = 130
	MinCap.Parent = ScreenGui
	corner(MinCap, 13)
	whiteGlow(Col, MinCap, 1.1, 0.25)

	local function resizeCapsule()
		local w = InnerLayout.AbsoluteContentSize.X + InnerPad.PaddingLeft.Offset + InnerPad.PaddingRight.Offset
		tween(TopCapsule, { Size = UDim2.fromOffset(math.max(w, 132), 32) }, 0.24)
	end
	InnerLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resizeCapsule)

	local function clearContent()
		for _, ch in ipairs(Content:GetChildren()) do
			if not ch:IsA("UIListLayout") then ch:Destroy() end
		end
	end

	local function card(h)
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, -2, 0, h)
		f.BackgroundColor3 = Col.Card
		f.BackgroundTransparency = 0.24
		f.BorderSizePixel = 0
		f.ZIndex = 26
		f.Parent = Content
		corner(f, 10)
		whiteGlow(Col, f, 0.9, 0.65)
		return f
	end

	local function btn(parent, txt, pos, size, cb, active)
		local b = Instance.new("TextButton")
		b.Position = pos
		b.Size = size
		b.BackgroundColor3 = active and (State.AccentOverride or Col.Accent) or Col.Input
		b.Font = Enum.Font.GothamBold
		b.TextSize = 9.5
		b.TextColor3 = Col.Text
		b.Text = txt
		b.ZIndex = 28
		b.Parent = parent
		corner(b, 7)
		bindTap(b, cb)
		return b
	end

	local function renderTab(name)
		State.ActiveTab = name
		TitleLbl.Text = Config.TitleText .. "  ·  " .. name:upper()
		clearContent()

		if name == "home" then
			local c = card(112)
			local av = Instance.new("ImageLabel")
			av.Size = UDim2.fromOffset(48, 48)
			av.Position = UDim2.fromOffset(10, 10)
			av.BackgroundColor3 = Col.Input
			av.ZIndex = 27
			av.Parent = c
			corner(av, 24)
			pcall(function() av.Image = CapAv.Image end)

			local t1 = Instance.new("TextLabel")
			t1.Size = UDim2.new(1, -72, 0, 20)
			t1.Position = UDim2.fromOffset(66, 10)
			t1.BackgroundTransparency = 1
			t1.Font = Enum.Font.GothamBlack
			t1.TextSize = 13
			t1.TextColor3 = Col.Text
			t1.TextXAlignment = Enum.TextXAlignment.Left
			t1.Text = LP.DisplayName
			t1.ZIndex = 27
			t1.Parent = c

			local t2 = Instance.new("TextLabel")
			t2.Size = UDim2.new(1, -72, 0, 28)
			t2.Position = UDim2.fromOffset(66, 30)
			t2.BackgroundTransparency = 1
			t2.Font = Enum.Font.GothamMedium
			t2.TextSize = 9.5
			t2.TextColor3 = Col.Text3
			t2.TextXAlignment = Enum.TextXAlignment.Left
			t2.Text = string.format("@%s | FPS %d | %dms", LP.Name, State.FPS, State.Ping)
			t2.ZIndex = 27
			t2.Parent = c

			btn(c, "Discord", UDim2.fromOffset(10, 72), UDim2.new(0.33, -10, 0, 28), function()
				if setclipboard then setclipboard(Config.Discord) end
			end, true)
			btn(c, "Rejoin", UDim2.new(0.34, 0, 0, 72), UDim2.new(0.32, -6, 0, 28), function()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
			end)
			btn(c, "Hop", UDim2.new(0.67, 0, 0, 72), UDim2.new(0.33, -12, 0, 28), function()
				TeleportService:Teleport(game.PlaceId, LP)
			end)

		elseif name == "target" then
			local c = card(224)
			local box = Instance.new("TextBox")
			box.Size = UDim2.new(1, -96, 0, 28)
			box.Position = UDim2.fromOffset(8, 8)
			box.BackgroundColor3 = Col.Input
			box.Font = Enum.Font.GothamMedium
			box.TextSize = 10
			box.TextColor3 = Col.Text
			box.PlaceholderText = "jamun -> BBZ_JAMUN"
			box.Text = State.TargetName or ""
			box.ClearTextOnFocus = false
			box.ZIndex = 28
			box.Parent = c
			corner(box, 7)

			local badge = Instance.new("TextLabel")
			badge.Size = UDim2.fromOffset(76, 28)
			badge.Position = UDim2.new(1, -84, 0, 8)
			badge.BackgroundColor3 = Col.Input
			badge.Font = Enum.Font.GothamBold
			badge.TextSize = 8.5
			badge.TextColor3 = Col.Good
			badge.Text = State.TargetName or "NEAR"
			badge.ZIndex = 28
			badge.Parent = c
			corner(badge, 7)

			box:GetPropertyChangedSignal("Text"):Connect(function()
				local p = Engine.smartPick(box.Text)
				if p then
					State.Target = p
					State.TargetName = p.Name
					badge.Text = p.Name
				end
			end)

			local acts = {
				{ "facebang", "Face Bang" }, { "backshots", "Backshots" }, { "headsit", "Headsit" },
				{ "kiss", "Kiss" }, { "backpack", "Backpack" }, { "headpat", "Headpat" },
				{ "propose", "Propose" }, { "lawl", "Loot" }, { "hug", "Hug" },
				{ "chootlelo", "Chest Lube" }, { "spectate", "View" }, { "unview", "Unview" },
				{ "fling", "Fling" }, { "animcopy", "Anim Copy" }, { "stop", "Stop" },
			}
			for i, a in ipairs(acts) do
				local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
				btn(c, a[2], UDim2.new(col / 3, 8, 0, 42 + row * 35), UDim2.new(1 / 3, -11, 0, 29), function()
					if a[1] == "stop" then
						Engine.stopWeld(State)
						if AnimCopy then AnimCopy.stop() end
					elseif a[1] == "animcopy" then
						if AnimCopy then AnimCopy.start(State.Target or Engine.smartPick(box.Text)) end
					else
						Engine.startWeld(State, a[1], box.Text)
					end
					renderTab("target")
				end, State.WeldActive and State.WeldPreset == a[1])
			end

		elseif name == "character" then
			local c = card(166)
			local box = Instance.new("TextBox")
			box.Size = UDim2.new(0.48, -10, 0, 28)
			box.Position = UDim2.fromOffset(8, 8)
			box.BackgroundColor3 = Col.Input
			box.Font = Enum.Font.GothamBold
			box.TextSize = 10.5
			box.TextColor3 = Col.Text
			box.Text = tostring(State.CustomSpeed)
			box.ClearTextOnFocus = false
			box.ZIndex = 28
			box.Parent = c
			corner(box, 7)
			box.FocusLost:Connect(function()
				local n = tonumber(box.Text)
				if n then Engine.setSpeed(State, State.SpeedOn, n) end
			end)

			btn(c, State.SpeedOn and "Speed: ON" or "Speed: OFF", UDim2.new(0.51, 0, 0, 8), UDim2.new(0.49, -10, 0, 28), function()
				Engine.setSpeed(State, not State.SpeedOn, tonumber(box.Text) or State.CustomSpeed)
				renderTab("character")
			end, State.SpeedOn)

			btn(c, State.FlyOn and "Fly: ON" or "Fly: OFF", UDim2.new(0, 8, 0, 44), UDim2.new(0.48, -10, 0, 30), function()
				Engine.setFly(State, not State.FlyOn)
				renderTab("character")
			end, State.FlyOn)

			btn(c, State.Noclip and "Noclip: ON" or "Noclip: OFF", UDim2.new(0.51, 0, 0, 44), UDim2.new(0.49, -10, 0, 30), function()
				State.Noclip = not State.Noclip
				renderTab("character")
			end, State.Noclip)

			for i, k in ipairs({ "AntiVoid", "AntiFling", "AntiAFK", "AntiSit" }) do
				local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
				btn(c, k .. ": " .. (State[k] and "ON" or "OFF"), UDim2.new(col * 0.5, 8, 0, 84 + row * 38), UDim2.new(0.5, -12, 0, 30), function()
					State[k] = not State[k]
					renderTab("character")
				end, State[k])
			end

		elseif name == "chat" then
			local c = card(98)
			local box = Instance.new("TextBox")
			box.Size = UDim2.new(1, -16, 0, 28)
			box.Position = UDim2.fromOffset(8, 10)
			box.BackgroundColor3 = Col.Input
			box.Font = Enum.Font.GothamMedium
			box.TextSize = 10
			box.TextColor3 = Col.Text
			box.Text = State.ChatMessage
			box.ClearTextOnFocus = false
			box.ZIndex = 28
			box.Parent = c
			corner(box, 7)
			box.FocusLost:Connect(function() State.ChatMessage = box.Text end)

			btn(c, "Send", UDim2.fromOffset(8, 48), UDim2.new(0.33, -8, 0, 30), function() Engine.sendChat(box.Text) end)
			btn(c, "Spam", UDim2.new(0.34, 0, 0, 48), UDim2.new(0.32, -6, 0, 30), function() State.ChatSpamOn = true renderTab("chat") end, State.ChatSpamOn)
			btn(c, "Stop", UDim2.new(0.67, 0, 0, 48), UDim2.new(0.33, -10, 0, 30), function() State.ChatSpamOn = false renderTab("chat") end)

		elseif name == "commands" then
			local c = card(156)
			local box = Instance.new("TextBox")
			box.Size = UDim2.new(1, -68, 0, 28)
			box.Position = UDim2.fromOffset(8, 8)
			box.BackgroundColor3 = Col.Input
			box.Font = Enum.Font.GothamMedium
			box.TextSize = 9.5
			box.TextColor3 = Col.Text
			box.PlaceholderText = ";tp jamun | ;ws 200 | ;fly"
			box.Text = ""
			box.ClearTextOnFocus = false
			box.ZIndex = 28
			box.Parent = c
			corner(box, 7)
			btn(c, "RUN", UDim2.new(1, -54, 0, 8), UDim2.new(0, 46, 0, 28), function()
				Engine.execChatCommand(Config, State, box.Text)
			end, true)

			local quick = { ";tp", ";bring", ";view", ";ws 200", ";fly", ";unfly", ";noclip", ";spin", ";orbit", ";re", ";stop" }
			for i, q in ipairs(quick) do
				local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
				btn(c, q, UDim2.new(col / 3, 8, 0, 42 + row * 28), UDim2.new(1 / 3, -11, 0, 24), function()
					Engine.execChatCommand(Config, State, q)
				end)
			end

		elseif name == "themes" then
			local c = card(128)
			for i, sw in ipairs(Config.Swatches) do
				local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
				btn(c, sw.name, UDim2.new(col * 0.5, 8, 0, 10 + row * 38), UDim2.new(0.5, -12, 0, 32), function()
					State.AccentOverride = sw.color
					StopBtn.BackgroundColor3 = sw.color
					CloseBtn.BackgroundColor3 = sw.color
					renderTab("themes")
				end, State.AccentOverride == sw.color)
			end
		end
	end

	local function setOpen(open, tabName)
		State.MenuOpen = open
		if open then
			renderTab(tabName or State.ActiveTab)
			Panel.Visible = true
			PanelScale.Scale = 0.94
			tween(PanelScale, { Scale = 1 }, 0.16)
		else
			tween(PanelScale, { Scale = 0.95 }, 0.12)
			task.delay(0.13, function()
				if not State.MenuOpen then Panel.Visible = false end
			end)
		end
	end

	for id, b in pairs(tabBtns) do
		bindTap(b, function()
			if State.MenuOpen and State.ActiveTab == id then
				setOpen(false)
			else
				setOpen(true, id)
			end
		end)
	end

	bindTap(BrandBtn, function() setOpen(not State.MenuOpen, State.ActiveTab) end)
	bindTap(CloseBtn, function() setOpen(false) end)
	bindTap(MinBtn, function() setOpen(false) MinCap.Visible = true end)
	bindTap(MinCap, function() MinCap.Visible = false setOpen(true, State.ActiveTab) end)
	bindTap(StopBtn, function()
		Engine.stopWeld(State)
		Engine.setFly(State, false)
		if AnimCopy then AnimCopy.stop() end
	end)

	task.spawn(function()
		resizeCapsule()
		task.wait(1.8)
		WelcomeLbl.Visible = false
		ClockLbl.Visible = true
		for _, b in pairs(tabBtns) do b.Visible = true end
		resizeCapsule()
		while ClockLbl.Parent do
			ClockLbl.Text = os.date("%I:%M %p")
			task.wait(15)
		end
	end)

	local frames, acc = 0, 0
	RunService.RenderStepped:Connect(function(dt)
		frames += 1
		acc += dt
		panelShim.Rotation = (panelShim.Rotation + 28 * dt) % 360
		topShim.Rotation = panelShim.Rotation
		if acc >= 1 then
			local ping = 0
			pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
			State.FPS, State.Ping = frames, ping
			frames, acc = 0, 0
		end
	end)
end

return UI
