-- Visuals & Telemetry Module
local Stats = game:GetService("Stats")
local Players = game:GetService("Players")

local Visuals = {}

function Visuals.FormatTelemetry(dt)
    local fps = math.floor(1 / math.max(dt, 0.001))
    local ping = 0
    pcall(function()
        ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
    end)
    return string.format("FPS: %d  |  Ping: %d ms  |  Players: %d", fps, ping, #Players:GetPlayers())
end

return Visuals
