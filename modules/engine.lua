local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer
local Engine = {}

function Engine.getChar(plr) return (plr or LP).Character end
function Engine.getHum(plr)
	local c = Engine.getChar(plr)
	return c and c:FindFirstChildOfClass("Humanoid")
end
function Engine.getRoot(plr)
	local c = Engine.getChar(plr)
	return c and c:FindFirstChild("HumanoidRootPart")
end

-- Smart Pick: exact Name -> exact DisplayName -> Name prefix -> DisplayName prefix -> substring
function Engine.smartPick(query)
	if typeof(query) == "Instance" and query:IsA("Player") then return query end
	if type(query) ~= "string" then return nil end
	local q = string.lower(query:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^@+", ""))
	if q == "" then return nil end

	local list = Players:GetPlayers()
	for _, p in ipairs(list) do
		if p ~= LP and string.lower(p.Name) == q then return p end
	end
	for _, p in ipairs(list) do
		if p ~= LP and string.lower(p.DisplayName) == q then return p end
	end
	for _, p in ipairs(list) do
		if p ~= LP and string.sub(string.lower(p.Name), 1, #q) == q then return p end
	end
	for _, p in ipairs(list) do
		if p ~= LP and string.sub(string.lower(p.DisplayName), 1, #q) == q then return p end
	end
	for _, p in ipairs(list) do
		if p ~= LP and (string.find(string.lower(p.Name), q, 1, true) or string.find(string.lower(p.DisplayName), q, 1, true)) then
			return p
		end
	end
	return nil
end

function Engine.nearest()
	local r = Engine.getRoot()
	if not r then return nil end
	local best, dist = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then
			local tr = Engine.getRoot(p)
			if tr then
				local d = (tr.Position - r.Position).Magnitude
				if d < dist then dist, best = d, p end
			end
		end
	end
	return best
end

local WeldOffsets = {
	facebang  = CFrame.new(0, 0, -1.9) * CFrame.Angles(0, math.pi, 0),
	backshots = CFrame.new(0, 0, 1.9),
	headsit   = CFrame.new(0, 2.35, 0.1),
	kiss      = CFrame.new(0, 0.15, -1.55) * CFrame.Angles(0, math.pi, 0),
	backpack  = CFrame.new(0, 1.15, 1.25),
	headpat   = CFrame.new(0, 2.7, -1.3) * CFrame.Angles(0, math.pi, 0),
	propose   = CFrame.new(0, 0, -2.9) * CFrame.Angles(0, math.pi, 0),
	lawl      = CFrame.new(0, -0.4, -1.9),
	hug       = CFrame.new(0, 0, -1.5) * CFrame.Angles(0, math.pi, 0),
	chootlelo = CFrame.new(0, -0.2, -1.75) * CFrame.Angles(0, math.pi, 0),
	gojo      = CFrame.new(0, 0.8, -2.4) * CFrame.Angles(0, math.pi, 0),
}

function Engine.stopWeld(State)
	if State.WeldConn then State.WeldConn:Disconnect() State.WeldConn = nil end
	if State.SpinConn then State.SpinConn:Disconnect() State.SpinConn = nil end
	if State.OrbitConn then State.OrbitConn:Disconnect() State.OrbitConn = nil end
	State.WeldActive = false
end

function Engine.startWeld(State, presetKey, targetArg)
	local target = Engine.smartPick(targetArg) or State.Target or Engine.nearest()
	if not target then return false end
	State.Target = target
	State.TargetName = target.Name
	State.TargetDisplay = target.DisplayName
	State.TargetId = target.UserId
	State.WeldPreset = presetKey or "facebang"

	if presetKey == "spectate" then
		local th = Engine.getHum(target)
		if th then workspace.CurrentCamera.CameraSubject = th end
		return true
	end
	if presetKey == "unview" then
		local h = Engine.getHum()
		if h then workspace.CurrentCamera.CameraSubject = h end
		return true
	end
	if presetKey == "fling" then
		Engine.stopWeld(State)
		local r, tr = Engine.getRoot(), Engine.getRoot(target)
		if r and tr then
			r.CFrame = tr.CFrame
			r.AssemblyAngularVelocity = Vector3.new(0, 9999, 0)
		end
		return true
	end

	Engine.stopWeld(State)
	State.WeldActive = true
	local base = WeldOffsets[State.WeldPreset] or WeldOffsets.facebang

	State.WeldConn = RunService.RenderStepped:Connect(function()
		local r = Engine.getRoot()
		local char = Engine.getChar(target)
		local anchor = char and (
			(State.WeldAttachMode == "head" and char:FindFirstChild("Head"))
			or char:FindFirstChild("UpperTorso")
			or char:FindFirstChild("Torso")
			or char:FindFirstChild("HumanoidRootPart")
		)
		if not r or not anchor then
			Engine.stopWeld(State)
			return
		end
		local yOff = State.WeldOffsetY[State.WeldPreset] or 0
		local pulse = (State.WeldPreset == "facebang" or State.WeldPreset == "backshots" or State.WeldPreset == "chootlelo")
			and (math.sin(tick() * 26) * 0.55) or 0
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
		r.CFrame = anchor.CFrame * CFrame.new(base.X, base.Y + yOff, base.Z + pulse) * (base - base.Position)
	end)
	return true
end

function Engine.setSpeed(State, on, val)
	if val then State.CustomSpeed = math.clamp(tonumber(val) or 200, 0, 1000) end
	State.SpeedOn = on and true or false
	local h = Engine.getHum()
	if h then h.WalkSpeed = State.SpeedOn and State.CustomSpeed or 16 end
end

function Engine.setFly(State, on)
	State.FlyOn = on and true or false
	if State.FlyConn then State.FlyConn:Disconnect() State.FlyConn = nil end
	local h, r = Engine.getHum(), Engine.getRoot()
	if not State.FlyOn then
		if h then h.PlatformStand = false end
		if r then r.AssemblyLinearVelocity = Vector3.zero end
		return
	end
	if not h or not r then return end
	h.PlatformStand = true
	State.FlyConn = RunService.RenderStepped:Connect(function()
		local ch, hr, cam = Engine.getHum(), Engine.getRoot(), workspace.CurrentCamera
		if not ch or not hr or not cam then return end
		local dir = Vector3.zero
		if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
			local md = ch.MoveDirection
			if md.Magnitude > 0.05 then
				local look = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
				local right = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
				if look.Magnitude > 0 then look = look.Unit end
				if right.Magnitude > 0 then right = right.Unit end
				dir = (cam.CFrame.LookVector * md:Dot(look)) + (cam.CFrame.RightVector * md:Dot(right))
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
		hr.AssemblyLinearVelocity = dir * (State.FlySpeed or 120)
		local pitch = dir.Magnitude > 0.01 and -0.35 or 0
		hr.CFrame = CFrame.lookAt(hr.Position, hr.Position + cam.CFrame.LookVector) * CFrame.Angles(pitch, 0, 0)
	end)
end

function Engine.sendChat(msg)
	if type(msg) ~= "string" or msg == "" then return false end
	local ok = false
	pcall(function()
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			local ch = TextChatService.TextChannels:FindFirstChild("RBXGeneral")
			if ch then ch:SendAsync(msg) ok = true end
		else
			local ev = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
			if ev and ev:FindFirstChild("SayMessageRequest") then
				ev.SayMessageRequest:FireServer(msg, "All")
				ok = true
			end
		end
	end)
	return ok
end

function Engine.execChatCommand(Config, State, raw)
	if type(raw) ~= "string" then return end
	local prefix = Config.Prefix or ";"
	local line = raw:gsub("^%s+", ""):gsub("%s+$", "")
	if line:sub(1, #prefix) ~= prefix then return end
	local parts = string.split(line:sub(#prefix + 1), " ")
	local cmd = string.lower(parts[1] or "")
	local arg = parts[2]
	local r, h = Engine.getRoot(), Engine.getHum()

	if cmd == "tp" or cmd == "to" or cmd == "goto" then
		local p = Engine.smartPick(arg) or State.Target or Engine.nearest()
		if p and r and Engine.getRoot(p) then
			State.Target = p
			State.TargetName = p.Name
			r.CFrame = Engine.getRoot(p).CFrame * CFrame.new(0, 0, 3)
		end
	elseif cmd == "bring" then
		local p = Engine.smartPick(arg) or State.Target or Engine.nearest()
		if p and r and Engine.getRoot(p) then
			Engine.getRoot(p).CFrame = r.CFrame * CFrame.new(0, 0, -3)
		end
	elseif cmd == "view" then
		local p = Engine.smartPick(arg) or State.Target or Engine.nearest()
		if p and Engine.getHum(p) then workspace.CurrentCamera.CameraSubject = Engine.getHum(p) end
	elseif cmd == "unview" and h then
		workspace.CurrentCamera.CameraSubject = h
	elseif cmd == "ws" and tonumber(arg) then
		Engine.setSpeed(State, true, tonumber(arg))
	elseif cmd == "jp" and h and tonumber(arg) then
		h.UseJumpPower = true
		h.JumpPower = tonumber(arg)
	elseif cmd == "fly" then
		Engine.setFly(State, true)
	elseif cmd == "unfly" then
		Engine.setFly(State, false)
	elseif cmd == "noclip" then
		State.Noclip = not State.Noclip
	elseif cmd == "spin" then
		local p = Engine.smartPick(arg) or State.Target or Engine.nearest()
		if p then
			Engine.stopWeld(State)
			State.Target = p
			State.TargetName = p.Name
			State.SpinConn = RunService.RenderStepped:Connect(function()
				local nr, ntr = Engine.getRoot(), Engine.getRoot(p)
				if nr and ntr then nr.CFrame = ntr.CFrame * CFrame.Angles(0, tick() * 18, 0) end
			end)
		end
	elseif cmd == "orbit" then
		local p = Engine.smartPick(arg) or State.Target or Engine.nearest()
		if p then
			Engine.stopWeld(State)
			State.Target = p
			State.TargetName = p.Name
			State.OrbitConn = RunService.RenderStepped:Connect(function()
				local nr, ntr = Engine.getRoot(), Engine.getRoot(p)
				if nr and ntr then
					local a = tick() * 6
					nr.CFrame = CFrame.new(ntr.Position + Vector3.new(math.cos(a) * 4, 0, math.sin(a) * 4), ntr.Position)
				end
			end)
		end
	elseif cmd == "re" or cmd == "reset" then
		Engine.stopWeld(State)
		Engine.setFly(State, false)
		if h then h.Health = 0 end
	elseif cmd == "stop" then
		Engine.stopWeld(State)
		Engine.setFly(State, false)
	end
end

function Engine.bindLoops(Config, State)
	RunService.Stepped:Connect(function()
		local h = Engine.getHum()
		if h then
			if State.SpeedOn and not State.FlyOn then h.WalkSpeed = State.CustomSpeed end
			if State.AntiSit then h.Sit = false end
		end
		if State.Noclip then
			local c = Engine.getChar()
			if c then
				for _, p in ipairs(c:GetDescendants()) do
					if p:IsA("BasePart") then p.CanCollide = false end
				end
			end
		end
	end)

	RunService.Heartbeat:Connect(function()
		local r = Engine.getRoot()
		if r and State.AntiVoid and r.Position.Y < -60 then r.CFrame = CFrame.new(0, 24, 0) end
		if r and State.AntiFling and r.AssemblyAngularVelocity.Magnitude > 140 then
			r.AssemblyAngularVelocity = Vector3.zero
		end
	end)

	LP.Idled:Connect(function()
		if State.AntiAFK then
			pcall(function()
				local vu = game:GetService("VirtualUser")
				vu:CaptureController()
				vu:ClickButton2(Vector2.new())
			end)
		end
	end)

	pcall(function()
		TextChatService.MessageReceived:Connect(function(m)
			if m.TextSource and m.TextSource.UserId == LP.UserId then
				Engine.execChatCommand(Config, State, m.Text)
			end
		end)
	end)
	LP.Chatted:Connect(function(m) Engine.execChatCommand(Config, State, m) end)

	task.spawn(function()
		while true do
			if State.ChatSpamOn then Engine.sendChat(State.ChatMessage) end
			task.wait(2)
		end
	end)
end

return Engine
