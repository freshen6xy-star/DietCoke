-- Shared State & Safe Helpers
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

local State = {
    TargetName = "",
    SavedTargets = {},
    AlignMode = nil,
    AlignOffset = Vector3.new(0, 0, -2.2),
    CopySync = false,
    CopyDirection = "Right",
    CopyDistance = 3.5,
    OrbitTarget = nil,
    OrbitRadius = 6,
    OrbitSpeed = 3.5,
    FollowTarget = nil,
    SpinSpeed = 0,
    Noclip = false,
    Fly = false,
    FlySpeed = 60,
    AntiAFK = true,
    AntiSit = false,
    SpamRunning = false,
    SpamText = "DietCoke on top",
    SpamDelay = 3.0,
    SpamCounter = 0,
    NearMode = "Orbit",
    FlingActive = false,
    FlingPower = 9000,
    ShaderMode = "Off",
    TagsEnabled = true,
    ActiveTab = "Home",
    ActiveSub = "Overview",
    Angle = 0,
}

local Helpers = {}

function Helpers.Notify(brand, msg)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = brand or "DietCoke",
            Text = tostring(msg),
            Duration = 2.1,
        })
    end)
end

function Helpers.GetRoot(plr)
    local char = plr and plr.Character
    if not char then return nil, nil end
    return char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
end

function Helpers.FindPlayer(query)
    if not query or query == "" then return nil end
    local q = query:lower()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if plr.Name:lower():sub(1, #q) == q or plr.DisplayName:lower():sub(1, #q) == q then
                return plr
            end
        end
    end
    return nil
end

function Helpers.GetNearestPlayer()
    local root = Helpers.GetRoot(LocalPlayer)
    if not root then return nil end
    local best, bestDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local pRoot = Helpers.GetRoot(plr)
            if pRoot then
                local d = (pRoot.Position - root.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = plr
                end
            end
        end
    end
    return best
end

function Helpers.CopyText(brand, txt, label)
    if setclipboard then
        setclipboard(txt)
        Helpers.Notify(brand, (label or "Link") .. " copied!")
    else
        Helpers.Notify(brand, txt)
    end
end

function Helpers.SendChat(msg)
    if not msg or msg == "" then return end
    State.SpamCounter += 1
    local suffix = (State.SpamCounter % 4 == 0 and " !")
        or (State.SpamCounter % 4 == 1 and " .")
        or (State.SpamCounter % 4 == 2 and " ~")
        or ""
    local out = msg .. suffix
    local ok = pcall(function()
        local channels = TextChatService:FindFirstChild("TextChannels")
        local rbx = channels and channels:FindFirstChild("RBXGeneral")
        if rbx then rbx:SendAsync(out) end
    end)
    if not ok then
        pcall(function()
            local ev = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
            local req = ev and ev:FindFirstChild("SayMessageRequest")
            if req then req:FireServer(out, "All") end
        end)
    end
end

function Helpers.ClearFly()
    local root = Helpers.GetRoot(LocalPlayer)
    if not root then return end
    for _, n in ipairs({"DC_BV", "DC_BG"}) do
        local obj = root:FindFirstChild(n)
        if obj then obj:Destroy() end
    end
end

function Helpers.ApplyShader(brand, mode)
    State.ShaderMode = mode
    for _, n in ipairs({"DC_CC", "DC_BL"}) do
        local old = Lighting:FindFirstChild(n)
        if old then old:Destroy() end
    end
    if mode == "Off" then
        Lighting.Brightness = 2
        return
    end
    local cc = Instance.new("ColorCorrectionEffect")
    cc.Name = "DC_CC"
    local bl = Instance.new("BloomEffect")
    bl.Name = "DC_BL"
    if mode == "Realistic" then
        cc.Contrast = 0.12; cc.Saturation = 0.12; bl.Intensity = 0.35; Lighting.Brightness = 2.35
    elseif mode == "Cinematic" then
        cc.Contrast = 0.22; cc.Saturation = -0.1; bl.Intensity = 0.45; Lighting.Brightness = 2.05
    elseif mode == "Super" then
        cc.Contrast = 0.25; cc.Saturation = 0.28; bl.Intensity = 0.6; Lighting.Brightness = 2.65
    end
    cc.Parent = Lighting
    bl.Parent = Lighting
    Helpers.Notify(brand, "Shader: " .. mode)
end

function Helpers.ResetAll(brand)
    State.Noclip = false
    State.Fly = false
    State.SpinSpeed = 0
    State.FlingActive = false
    State.SpamRunning = false
    State.OrbitTarget = nil
    State.FollowTarget = nil
    State.CopySync = false
    State.AlignMode = nil
    Helpers.ClearFly()
    workspace.Gravity = 196.2
    local _, hum = Helpers.GetRoot(LocalPlayer)
    if hum then
        hum.WalkSpeed = 16
        hum.JumpPower = 50
        hum.HipHeight = 0
    end
    local blur = Lighting:FindFirstChild("DCBlur")
    if blur then blur:Destroy() end
    Helpers.ApplyShader(brand, "Off")
    Helpers.Notify(brand, "All effects reset")
end

return {State = State, Helpers = Helpers}
