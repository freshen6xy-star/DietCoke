-- Command Registry (No Admin Commands)
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

local Commands = {}
local Docs = {}

local function reg(syntax, desc, fn)
    local key = syntax:match("^;([%w_]+)")
    if key then
        Commands[key:lower()] = fn
        table.insert(Docs, {Syntax = syntax, Desc = desc})
    end
end

function Commands.Init(Config, State, Helpers)
    reg(";tp <t>", "Teleport to target", function(a)
        local t = Helpers.FindPlayer(a[1] or State.TargetName) or Helpers.GetNearestPlayer()
        local r, tr = Helpers.GetRoot(LocalPlayer), t and Helpers.GetRoot(t)
        if r and tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, -3.5) end
    end)
    reg(";ws <n>", "WalkSpeed", function(a)
        local _, h = Helpers.GetRoot(LocalPlayer)
        if h and tonumber(a[1]) then h.WalkSpeed = tonumber(a[1]) end
    end)
    reg(";jp <n>", "JumpPower", function(a)
        local _, h = Helpers.GetRoot(LocalPlayer)
        if h and tonumber(a[1]) then h.UseJumpPower = true; h.JumpPower = tonumber(a[1]) end
    end)
    reg(";hh <n>", "HipHeight", function(a)
        local _, h = Helpers.GetRoot(LocalPlayer)
        if h and tonumber(a[1]) then h.HipHeight = tonumber(a[1]) end
    end)
    reg(";gravity <n>", "Gravity", function(a)
        if tonumber(a[1]) then workspace.Gravity = tonumber(a[1]) end
    end)
    reg(";fly / ;unfly", "Toggle Fly", function(a)
        State.Fly = (a[0] ~= "unfly") and not State.Fly or false
        if not State.Fly then Helpers.ClearFly() end
    end)
    reg(";noclip / ;clip", "Toggle Noclip", function(a)
        State.Noclip = (a[0] ~= "clip") and not State.Noclip or false
    end)
    reg(";spin <n>", "Spin speed", function(a)
        State.SpinSpeed = tonumber(a[1]) or 12
    end)
    reg(";orbit <t>", "Orbit target", function(a)
        State.OrbitTarget = a[1] and (Helpers.FindPlayer(a[1]) or Helpers.GetNearestPlayer()) or nil
    end)
    reg(";unorbit", "Stop orbit", function() State.OrbitTarget = nil end)
    reg(";follow <t>", "Follow target", function(a)
        State.FollowTarget = a[1] and (Helpers.FindPlayer(a[1]) or Helpers.GetNearestPlayer()) or nil
    end)
    reg(";facebang <t>", "Front align", function(a)
        local t = Helpers.FindPlayer(a[1] or State.TargetName) or Helpers.GetNearestPlayer()
        if t then State.TargetName = t.Name; State.AlignMode = "Face"; State.FollowTarget = t; State.AlignOffset = Vector3.new(0, 0, -2.1) end
    end)
    reg(";backshots <t>", "Back align", function(a)
        local t = Helpers.FindPlayer(a[1] or State.TargetName) or Helpers.GetNearestPlayer()
        if t then State.TargetName = t.Name; State.AlignMode = "Back"; State.FollowTarget = t; State.AlignOffset = Vector3.new(0, 0, 2.1) end
    end)
    reg(";backpack <t>", "Backpack align", function(a)
        local t = Helpers.FindPlayer(a[1] or State.TargetName) or Helpers.GetNearestPlayer()
        if t then State.TargetName = t.Name; State.AlignMode = "Static"; State.FollowTarget = t; State.AlignOffset = Vector3.new(0, 1.3, 1.6) end
    end)
    reg(";unweld", "Stop target actions", function()
        State.AlignMode = nil; State.FollowTarget = nil; State.OrbitTarget = nil; State.CopySync = false
    end)
    reg(";blur <n>", "Blur", function(a)
        local b = Lighting:FindFirstChild("DCBlur") or Instance.new("BlurEffect")
        b.Name = "DCBlur"; b.Size = tonumber(a[1]) or 16; b.Parent = Lighting
    end)
    reg(";unblur", "Clear blur", function()
        local b = Lighting:FindFirstChild("DCBlur"); if b then b:Destroy() end
    end)
    reg(";say <msg>", "Chat message", function(a) Helpers.SendChat(table.concat(a, " ")) end)
    reg(";rejoin", "Rejoin", function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
    reg(";hop", "Server hop", function()
        pcall(function()
            local res = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
            for _, s in ipairs(res.data or {}) do
                if s.id ~= game.JobId and s.playing < s.maxPlayers then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
                    return
                end
            end
        end)
    end)
    reg(";stopall", "Reset all", function() Helpers.ResetAll(Config.Brand) end)

    return {
        Docs = Docs,
        Run = function(raw)
            local s = tostring(raw or ""):gsub("^%s+", "")
            if s == "" then return end
            if s:sub(1, #Config.Prefix) == Config.Prefix then
                s = s:sub(#Config.Prefix + 1)
            end
            local parts = string.split(s, " ")
            local k = (parts[1] or ""):lower()
            table.remove(parts, 1)
            parts[0] = k
            local fn = Commands[k]
            if fn then
                task.spawn(fn, parts)
            else
                Helpers.Notify(Config.Brand, "Unknown cmd: " .. k)
            end
        end,
    }
end

return Commands
