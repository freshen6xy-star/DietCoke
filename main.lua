-- DietCoke Entrypoint (Flat Root Compatible)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local function loadMod(fileName)
    local base = "https://raw.githubusercontent.com/freshen6xy-star/DietCoke/main/"
    return loadstring(game:HttpGet(base .. fileName))()
end

local Config = loadMod("config.lua")
local Core = loadMod("state.lua")
local State, Helpers = Core.State, Core.Helpers
local CommandsMod = loadMod("commands.lua")
local Motion = loadMod("motion.lua")
local Social = loadMod("social.lua")
local Visuals = loadMod("visuals.lua")
local Window = loadMod("window.lua")

local CmdEngine = CommandsMod.Init(Config, State, Helpers)
local UI = Window.Mount(Config, State, Helpers, CmdEngine)

LocalPlayer.Idled:Connect(function()
    if State.AntiAFK then
        pcall(function()
            local vu = game:GetService("VirtualUser")
            vu:CaptureController(); vu:ClickButton2(Vector2.new())
        end)
    end
end)

LocalPlayer.CharacterRemoving:Connect(function()
    State.OrbitTarget = nil; State.FollowTarget = nil; State.AlignMode = nil; State.Fly = false
    Helpers.ClearFly()
end)

local statsTimer = 0
RunService.Heartbeat:Connect(function(dt)
    statsTimer += dt
    if statsTimer >= 0.5 then
        statsTimer = 0
        UI.SetStats(Visuals.FormatTelemetry(dt))
    end
    Motion.Step(dt, State, Helpers)
    Social.Step(dt, State, Helpers)
end)

Helpers.Notify(Config.Brand, Config.Version .. " loaded!")
