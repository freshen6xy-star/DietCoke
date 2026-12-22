-- Social, Target Align, Orbit & Copy Module
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Social = {}

function Social.Step(dt, State, Helpers)
    local root = Helpers.GetRoot(LocalPlayer)
    if not root then return end

    if State.CopySync then
        local targetRoot = Helpers.GetRoot(Helpers.FindPlayer(State.TargetName) or Helpers.GetNearestPlayer())
        if targetRoot then
            local d = State.CopyDistance
            local off = (State.CopyDirection == "Left" and Vector3.new(-d, 0, 0))
                or (State.CopyDirection == "Front" and Vector3.new(0, 0, -d))
                or (State.CopyDirection == "Back" and Vector3.new(0, 0, d))
                or Vector3.new(d, 0, 0)
            root.CFrame = targetRoot.CFrame * CFrame.new(off)
            return true
        end
    end

    if State.OrbitTarget and State.OrbitTarget.Character then
        local tRoot = State.OrbitTarget.Character:FindFirstChild("HumanoidRootPart")
        if tRoot then
            State.Angle += dt * State.OrbitSpeed
            local off = Vector3.new(
                math.cos(State.Angle) * State.OrbitRadius,
                0,
                math.sin(State.Angle) * State.OrbitRadius
            )
            root.CFrame = CFrame.lookAt(tRoot.Position + off, tRoot.Position)
            return true
        end
    end

    if State.FollowTarget and State.FollowTarget.Character then
        local tRoot = State.FollowTarget.Character:FindFirstChild("HumanoidRootPart")
        if tRoot then
            local pulse = (State.AlignMode == "Face" or State.AlignMode == "Back")
                and Vector3.new(0, 0, math.sin(tick() * 14) * 0.85)
                or Vector3.zero
            root.CFrame = tRoot.CFrame * CFrame.new(State.AlignOffset + pulse)
            return true
        end
    end

    if State.SpinSpeed ~= 0 then
        root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(State.SpinSpeed * dt * 60), 0)
    end

    return false
end

return Social
