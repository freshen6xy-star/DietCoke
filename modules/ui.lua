local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local Stats = game:GetService("Stats")

local LP = Players.LocalPlayer
local UI = {}

local function corner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 14)
	c.Parent = inst
	return c
end

local function stroke(inst, col, thick, trans)
	local s = Instance.new("UIStroke")
	s.Color = col
	s.Thickness = thick or 1.4
	s.Transparency = trans or 0.15
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function tween(inst, props, t)
	local ok, tw = pcall(function()
		return TweenService:Create(inst, TweenInfo.new(t or 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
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
	ScreenGui.Parent = PG

	local Backdrop = Instance.new("Frame")
	Backdrop.Size = UDim2.fromScale(1, 1)
	Backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	Backdrop.BackgroundTransparency = 0.68
	Backdrop.BorderSizePixel = 0
	Backdrop.Visible = false
	Backdrop.Parent = ScreenGui

	-- Positioned strictly BELOW TopCapsule so nothing overlaps or clips
	local W, H = 468, 360
	local Panel = Instance.new("Frame")
	Panel.Name = "MainGUI"
	Panel.Size = UDim2.fromOffset(W, H)
	Panel.AnchorPoint = Vector2.new(1, 0)
	Panel.Position = UDim2.new(1, -12, 0, 54)
	Panel.BackgroundColor3 = Col.Bg
	Panel.BackgroundTransparency = 0.06
	Panel.BorderSizePixel = 0
	Panel.Visible = false
	Panel.ClipsDescendants = true
	Panel.Parent = ScreenGui
	corner(Panel, 18)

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
	PanelBg.ZIndex = 0
	PanelBg.Parent = Panel
	corner(PanelBg, 18)

	local PanelShade = Instance.new("Frame")
	PanelShade.Size = UDim2.fromScale(1, 1)
	PanelShade.BackgroundColor3 = Col.Bg
	PanelShade.BackgroundTransparency = 0.48
	PanelShade.BorderSizePixel = 0
	PanelShade.ZIndex = 1
	PanelShade.Parent = Panel

	local panelStroke = stroke(Panel, Col.Text, 1.4, 0.2)
	local shim = Instance.new("UIGradient")
	shim.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.6),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.75, 0.6),
		NumberSequenceKeypoint.new(1, 1),
	})
	shim.Rotation = 45
	shim.Parent = panelStroke

	local TitleBar = Instance.new("Frame")
	TitleBar.Size = UDim2.new(1, 0, 0, 40)
	TitleBar.BackgroundColor3 = Col.Panel
	TitleBar.BackgroundTransparency = 0.22
	TitleBar.BorderSizePixel = 0
	TitleBar.ZIndex = 10
	TitleBar.Parent = Panel
	corner(TitleBar, 18)

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Size = UDim2.new(0.56, 0, 1, 0)
	TitleLbl.Position = UDim2.fromOffset(14, 0)
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Font = Enum.Font.GothamBlack
	TitleLbl.TextSize = 13
	TitleLbl.TextColor3 = Col.Text
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	TitleLbl.Text = Config.TitleText
	TitleLbl.ZIndex = 11
	TitleLbl.Parent = TitleBar

	local StopBtn = Instance.new("TextButton")
	StopBtn.Size = UDim2.fromOffset(62, 24)
	StopBtn.Position = UDim2.new(1, -124, 0.5, -12)
	StopBtn.BackgroundColor3 = State.AccentOverride or Col.Accent
	StopBtn.Font = Enum.Font.GothamBold
	StopBtn.TextSize = 10
	StopBtn.TextColor3 = Col.Text
	StopBtn.Text = "STOP"
	StopBtn.ZIndex = 11
	StopBtn.Parent = TitleBar
	corner(StopBtn, 8)

	local MinBtn = Instance.new("TextButton")
	MinBtn.Size = UDim2.fromOffset(24, 24)
	MinBtn.Position = UDim2.new(1, -56, 0.5, -12)
	MinBtn.BackgroundColor3 = Col.Input
	MinBtn.Font = Enum.Font.GothamBold
	MinBtn.TextSize = 12
	MinBtn.TextColor3 = Col.Text2
	MinBtn.Text = "—"
	MinBtn.ZIndex = 11
	MinBtn.Parent = TitleBar
	corner(MinBtn, 12)

	local CloseBtn = Instance.new("TextButton")
	CloseBtn.Size = UDim2.fromOffset(24, 24)
	CloseBtn.Position = UDim2.new(1, -28, 0.5, -12)
	CloseBtn.BackgroundColor3 = State.AccentOverride or Col.Accent
	CloseBtn.Font = Enum.Font.GothamBold
	CloseBtn.TextSize = 14
	CloseBtn.TextColor3 = Col.Text
	CloseBtn.Text = "×"
	CloseBtn.ZIndex = 11
	CloseBtn.Parent = TitleBar
	corner(CloseBtn, 12)

	local Content = Instance.new("ScrollingFrame")
	Content.Size = UDim2.new(1, -20, 1, -50)
	Content.Position = UDim2.fromOffset(10, 46)
	Content.BackgroundTransparency = 1
	Content.ScrollBarThickness = 3
	Content.ScrollBarImageColor3 = Col.Text
	Content.CanvasSize = UDim2.fromOffset(0, 0)
	Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Content.ZIndex = 5
	Content.Parent = Panel

	local ContentLayout = Instance.new("UIListLayout")
	ContentLayout.Padding = UDim.new(0, 8)
	ContentLayout.Parent = Content

	-- TopCapsule (Jamun Island)
	local TopCapsule = Instance.new("Frame")
	TopCapsule.Name = "TopCapsule"
	TopCapsule.AnchorPoint = Vector2.new(1, 0)
	TopCapsule.Size = UDim2.fromOffset(240, 34)
	TopCapsule.Position = UDim2.new(1, -12, 0, 10)
	TopCapsule.BackgroundColor3 = Col.Bg
	TopCapsule.BackgroundTransparency = 0.06
	TopCapsule.ClipsDescendants = true
	TopCapsule.ZIndex = 100
	TopCapsule.Parent = ScreenGui
	corner(TopCapsule, 17)
	local topStroke = stroke(TopCapsule, Col.Text, 1.4, 0.18)
	local topGrad = Instance.new("UIGradient")
	topGrad.Transparency = shim.Transparency
	topGrad.Parent = topStroke

	local TopBg = Instance.new("ImageLabel")
	TopBg.Size = UDim2.fromScale(1, 1)
	TopBg.BackgroundTransparency = 1
	TopBg.Image = Config.TopBarAssetId
	TopBg.ImageTransparency = 0.45
	TopBg.ScaleType = Enum.ScaleType.Crop
	TopBg.ZIndex = 100
	TopBg.Parent = TopCapsule
	corner(TopBg, 17)

	applyBanner(Config, State, { PanelBg, TopBg })

	local Inner = Instance.new("Frame")
	Inner.Size = UDim2.fromScale(1, 1)
	Inner.BackgroundTransparency = 1
	Inner.ZIndex = 102
	Inner.Parent = TopCapsule

	local InnerLayout = Instance.new("UIListLayout")
	InnerLayout.FillDirection = Enum.FillDirection.Horizontal
	InnerLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	InnerLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	InnerLayout.Padding = UDim.new(0, 5)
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
	WelcomeLbl.TextSize = 11
	WelcomeLbl.TextColor3 = Col.Text2
	WelcomeLbl.Text = "Welcome, " .. tostring(LP.DisplayName or LP.Name)
	WelcomeLbl.LayoutOrder = 0
	WelcomeLbl.ZIndex = 103
	WelcomeLbl.Parent = Inner

	local ClockLbl = Instance.new("TextLabel")
	ClockLbl.BackgroundTransparency = 1
	ClockLbl.AutomaticSize = Enum.AutomaticSize.X
	ClockLbl.Size = UDim2.fromOffset(0, 18)
	ClockLbl.Font = Enum.Font.GothamBold
	ClockLbl.TextSize = 10
	ClockLbl.TextColor3 = Col.Text2
	ClockLbl.Text = os.date("%I:%M %p")
	ClockLbl.Visible = false
	ClockLbl.LayoutOrder = 1
	ClockLbl.ZIndex = 103
	ClockLbl.Parent = Inner

	local tabDefs = {
		{ "home", "⌂" },
		{ "target", "◎" },
		{ "character", "C" },
		{ "chat", "✦" },
		{ "commands", "</>" },
		{ "themes", "👁" },
	}
	local tabBtns = {}
	for i, def in ipairs(tabDefs) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(22, 20)
		b.BackgroundTransparency = 1
		b.Font = Enum.Font.GothamBold
		b.TextSize = 12
		b.TextColor3 = Col.Text
		b.Text = def[2]
		b.Visible = false
		b.LayoutOrder = 2 + i
		b.ZIndex = 105
		b.Parent = Inner
		tabBtns[def[1]] = b
	end

	local CapAv = Instance.new("ImageLabel")
	CapAv.Size = UDim2.fromOffset(20, 20)
	CapAv.BackgroundColor3 = Col.Card
	CapAv.LayoutOrder = 10
	CapAv.ZIndex = 104
	CapAv.Parent = Inner
	corner(CapAv, 10)
	pcall(function()
		CapAv.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=150&h=150"
	end)

	local BrandBtn = Instance.new("TextButton")
	BrandBtn.Size = UDim2.fromOffset(68, 20)
	BrandBtn.BackgroundTransparency = 1
	BrandBtn.Font = Enum.Font.GothamBlack
	BrandBtn.TextSize = 10
	BrandBtn.TextColor3 = Col.Text
	BrandBtn.Text = Config.Brand
	BrandBtn.LayoutOrder = 11
	BrandBtn.ZIndex = 104
	BrandBtn.Parent = Inner

	local MinCap = Instance.new("TextButton")
	MinCap.Name = "MinimizedCapsule"
	MinCap.AnchorPoint = Vector2.new(0.5, 1)
	MinCap.Size = UDim2.fromOffset(170, 28)
	MinCap.Position = UDim2.new(0.5, 0, 1, -12)
	MinCap.BackgroundColor3 = Col.Panel
	MinCap.Text = Config.Brand .. "  •  " .. LP.DisplayName
	MinCap.Font = Enum.Font.GothamBold
	MinCap.TextSize = 10
	MinCap.TextColor3 = Col.Text
	MinCap.Visible = false
	MinCap.ZIndex = 120
	MinCap.Parent = ScreenGui
	corner(MinCap, 14)
	stroke(MinCap, Col.Text, 1.2, 0.25)

	local function resizeCapsule()
		local w = InnerLayout.AbsoluteContentSize.X + InnerPad.PaddingLeft.Offset + InnerPad.PaddingRight.Offset
		tween(TopCapsule, { Size = UDim2.fromOffset(math.max(w, 140), 34) }, 0.28)
	end
	InnerLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resizeCapsule)

	local function clearContent()
		for _, ch in ipairs(Content:GetChildren()) do
			if not ch:IsA("UIListLayout") then ch:Destroy() end
		end
	end

	local function card(h)
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, -4, 0, h)
		f.BackgroundColor3 = Col.Card
		f.BackgroundTransparency = 0.22
		f.BorderSizePixel = 0
		f.Parent = Content
		corner(f, 12)
		stroke(f, Col.Text, 1, 0.68)
		return f
	end

	local function btn(parent, txt, pos, size, cb, active)
		local b = Instance.new("TextButton")
		b.Position = pos
		b.Size = size
		b.BackgroundColor3 = active and (State.AccentOverride or Col.Accent) or Col.Input
		b.Font = Enum.Font.GothamBold
		b.TextSize = 11
		b.TextColor3 = Col.Text
		b.Text = txt
		b.Parent = parent
		corner(b, 8)
		b.MouseButton1Click:Connect(cb)
		return b
	end

	local function renderTab(name)
		State.ActiveTab = name
		TitleLbl.Text = Config.TitleText .. "  ·  " .. name:upper()
		clearContent()

		if name == "home" then
			local c = card(132)
			local av = Instance.new("ImageLabel")
			av.Size = UDim2.fromOffset(60, 60)
			av.Position = UDim2.fromOffset(14, 14)
			av.BackgroundColor3 = Col.Input
			av.Parent = c
			corner(av, 30)
			pcall(function() av.Image = CapAv.Image end)

			local t1 = Instance.new("TextLabel")
			t1.Size = UDim2.new(1, -92, 0, 22)
			t1.Position = UDim2.fromOffset(84, 14)
			t1.BackgroundTransparency = 1
			t1.Font = Enum.Font.GothamBlack
			t1.TextSize = 15
			t1.TextColor3 = Col.Text
			t1.TextXAlignment = Enum.TextXAlignment.Left
			t1.Text = LP.DisplayName
			t1.Parent = c

			local t2 = Instance.new("TextLabel")
			t2.Size = UDim2.new(1, -92, 0, 32)
			t2.Position = UDim2.fromOffset(84, 38)
			t2.BackgroundTransparency = 1
			t2.Font = Enum.Font.GothamMedium
			t2.TextSize = 11
			t2.TextColor3 = Col.Text3
			t2.TextXAlignment = Enum.TextXAlignment.Left
			t2.Text = string.format("@%s  |  FPS %d  |  %dms", LP.Name, State.FPS, State.Ping)
			t2.Parent = c

			btn(c, "Copy Discord", UDim2.fromOffset(14, 90), UDim2.new(0.33, -12, 0, 28), function()
				if setclipboard then setclipboard(Config.Discord) end
			end, true)
			btn(c, "Rejoin", UDim2.new(0.34, 0, 0, 90), UDim2.new(0.32, -8, 0, 28), function()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
			end)
			btn(c, "Server Hop", UDim2.new(0.67, 0, 0, 90), UDim2.new(0.33, -18, 0, 28), function()
				TeleportService:Teleport(game.PlaceId, LP)
			end)

		elseif name == "target" then
			local c = card(256)
			local box = Instance.new("TextBox")
			box.Size = UDim2.new(1, -130, 0, 32)
			box.Position = UDim2.fromOffset(12, 12)
			box.BackgroundColor3 = Col.Input
			box.Font = Enum.Font.GothamMedium
			box.TextSize = 11
			box.TextColor3 = Col.Text
			box.PlaceholderText = "Type jamun -> auto picks BBZ_JAMUN..."
			box.Text = State.TargetName or ""
			box.ClearTextOnFocus = false
			box.Parent = c
			corner(box, 8)

			local badge = Instance.new("TextLabel")
			badge.Size = UDim2.fromOffset(104, 32)
			badge.Position = UDim2.new(1, -116, 0, 12)
			badge.BackgroundColor3 = Col.Input
			badge.Font = Enum.Font.GothamBold
			badge.TextSize = 10
			badge.TextColor3 = Col.Good
			badge.Text = State.TargetName or "NEAREST"
			badge.Parent = c
			corner(badge, 8)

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
				{ "chootlelo", "Chest Lube" }, { "animcopy", "Anim Copy" }, { "stop", "Unattach" },
			}
			for i, a in ipairs(acts) do
				local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
				btn(c, a[2], UDim2.new(col / 3, 12, 0, 52 + row * 48), UDim2.new(1 / 3, -18, 0, 38), function()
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
			local c = card(206)
			local box = Instance.new("TextBox")
			box.Size = UDim2.new(0.48, -16, 0, 34)
			box.Position = UDim2.fromOffset(12, 12)
			box.BackgroundColor3 = Col.Input
			box.Font = Enum.Font.GothamBold
			box.TextSize = 12
			box.TextColor3 = Col.Text
			box.Text = tostring(State.CustomSpeed)
			box.ClearTextOnFocus = false
			box.Parent = c
			corner(box, 8)
			box.FocusLost:Connect(function()
				local n = tonumber(box.Text)
				if n then Engine.setSpeed(State, State.SpeedOn, n) end
			end)

			btn(c, State.SpeedOn and "Speed: ON" or "Speed: OFF", UDim2.new(0.51, 0, 0, 12), UDim2.new(0.49, -16, 0, 34), function()
				Engine.setSpeed(State, not State.SpeedOn, tonumber(box.Text) or State.CustomSpeed)
				renderTab("character")
			end, State.SpeedOn)

			btn(c, State.FlyOn and "Fly: ON" or "Fly: OFF", UDim2.new(0, 12, 0, 56), UDim2.new(0.48, -16, 0, 36), function()
				Engine.setFly(State, not State.FlyOn)
				renderTab("character")
			end, State.FlyOn)

			btn(c, State.Noclip and "Noclip: ON" or "Noclip: OFF", UDim2.new(0.51, 0, 0, 56), UDim2.new(0.49, -16, 0, 36), function()
				State.Noclip = not State.Noclip
				renderTab("character")
			end, State.Noclip)

			for i, k in ipairs({ "AntiVoid", "AntiFling", "AntiAFK", "AntiSit" }) do
				local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
				btn(c, k .. ": " .. (State[k] and "ON" or "OFF"), UDim2.new(col * 0.5, 12, 0, 102 + row * 46), UDim2.new(0.5, -18, 0, 36), function()
					State[k] = not State[k]
					renderTab("character")
				end, State[k])
			end

		elseif name == "chat" then
			local c = card(132)
			local box = Instance.new("TextBox")
			box.Size = UDim2.new(1, -24, 0, 34)
			box.Position = UDim2.fromOffset(12, 12)
			box.BackgroundColor3 = Col.Input
			box.Font = Enum.Font.GothamMedium
			box.TextSize = 11
			box.TextColor3 = Col.Text
			box.Text = State.ChatMessage
			box.ClearTextOnFocus = false
			box.Parent = c
			corner(box, 8)
			box.FocusLost:Connect(function() State.ChatMessage = box.Text end)

			btn(c, "Send", UDim2.fromOffset(12, 56), UDim2.new(0.33, -12, 0, 36), function() Engine.sendChat(box.Text) end)
			btn(c, "Spam", UDim2.new(0.34, 0, 0, 56), UDim2.new(0.32, -8, 0, 36), function() State.ChatSpamOn = true renderTab("chat") end, State.ChatSpamOn)
			btn(c, "Stop", UDim2.new(0.67, 0, 0, 56), UDim2.new(0.33, -18, 0, 36), function() State.ChatSpamOn = false renderTab("chat") end)

		elseif name == "commands" then
			local c = card(120)
			local box = Instance.new("TextBox")
			box.Size = UDim2.new(1, -96, 0, 34)
			box.Position = UDim2.fromOffset(12, 12)
			box.BackgroundColor3 = Col.Input
			box.Font = Enum.Font.GothamMedium
			box.TextSize = 11
			box.TextColor3 = Col.Text
			box.PlaceholderText = ";tp jamun | ;ws 200 | ;fly | ;noclip"
			box.Text = ""
			box.ClearTextOnFocus = false
			box.Parent = c
			corner(box, 8)
			btn(c, "RUN", UDim2.new(1, -78, 0, 12), UDim2.new(0, 66, 0, 34), function()
				Engine.execChatCommand(Config, State, box.Text)
			end, true)

		elseif name == "themes" then
			local c = card(156)
			local swatches = {
				{ "Crimson", Color3.fromRGB(224, 34, 58) },
				{ "Monochrome", Color3.fromRGB(235, 238, 245) },
				{ "Neon", Color3.fromRGB(56, 189, 248) },
				{ "Sakura", Color3.fromRGB(236, 72, 153) },
			}
			for i, sw in ipairs(swatches) do
				local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
				btn(c, sw[1], UDim2.new(col * 0.5, 12, 0, 14 + row * 64), UDim2.new(0.5, -18, 0, 50), function()
					State.AccentOverride = sw[2]
					StopBtn.BackgroundColor3 = sw[2]
					CloseBtn.BackgroundColor3 = sw[2]
					renderTab("themes")
				end, State.AccentOverride == sw[2])
			end
		end
	end

	local function setOpen(open, tabName)
		State.MenuOpen = open
		if open then
			renderTab(tabName or State.ActiveTab)
			Backdrop.Visible = true
			Panel.Visible = true
			PanelScale.Scale = 0.94
			tween(PanelScale, { Scale = 1 }, 0.18)
		else
			tween(PanelScale, { Scale = 0.95 }, 0.14)
			task.delay(0.15, function()
				if not State.MenuOpen then
					Panel.Visible = false
					Backdrop.Visible = false
				end
			end)
		end
	end

	for id, b in pairs(tabBtns) do
		b.MouseButton1Click:Connect(function()
			if State.MenuOpen and State.ActiveTab == id then
				setOpen(false)
			else
				setOpen(true, id)
			end
		end)
	end

	BrandBtn.MouseButton1Click:Connect(function() setOpen(not State.MenuOpen, State.ActiveTab) end)
	CloseBtn.MouseButton1Click:Connect(function() setOpen(false) end)
	MinBtn.MouseButton1Click:Connect(function() setOpen(false) MinCap.Visible = true end)
	MinCap.MouseButton1Click:Connect(function() MinCap.Visible = false setOpen(true, State.ActiveTab) end)
	StopBtn.MouseButton1Click:Connect(function()
		Engine.stopWeld(State)
		Engine.setFly(State, false)
		if AnimCopy then AnimCopy.stop() end
	end)

	task.spawn(function()
		resizeCapsule()
		task.wait(2.2)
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
		shim.Rotation = (shim.Rotation + 28 * dt) % 360
		topGrad.Rotation = shim.Rotation
		if acc >= 1 then
			local ping = 0
			pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
			State.FPS, State.Ping = frames, ping
			frames, acc = 0, 0
		end
	end)
end

return UI
