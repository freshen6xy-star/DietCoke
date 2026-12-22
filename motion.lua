-- Motion & Physics Module
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Motion = {}

function Motion.Step(dt, State, Helpers)
    local root, hum = Helpers.GetRoot(LocalPlayer)
    if not root or not hum then return end

    if State.AntiSit and hum.Sit then
        hum.Sit = false
    end

    if State.Noclip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end

    if State.Fly then
        local bv = root:FindFirstChild("DC_BV") or Instance.new("BodyVelocity")
        bv.Name = "DC_BV"
        bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bv.Parent = root

        local bg = root:FindFirstChild("DC_BG") or Instance.new("BodyGyro")
        bg.Name = "DC_BG"
        bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        bg.Parent = root

        local move = hum.MoveDirection * State.FlySpeed
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            move += Vector3.yAxis * State.FlySpeed
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            move -= Vector3.yAxis * State.FlySpeed
        end
        bv.Velocity = move
        bg.CFrame = workspace.CurrentCamera.CFrame
    else
        Helpers.ClearFly()
    end

    if State.FlingActive then
        root.AssemblyAngularVelocity = Vector3.new(0, State.FlingPower, 0)
    end
end

return Motion
