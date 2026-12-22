-- DietCoke Modular Entrypoint (Single Heartbeat Scheduler)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local function loadMod(path)
    if type(DietCoke_Modules) == "table" and DietCoke_Modules[path] then
        return DietCoke_Modules[path]()
    end
    local base = "https://raw.githubusercontent.com/freshen6xy-star/DietCoke/main/"
    return loadstring(game:HttpGet(base .. path))()
end

local Config = loadMod("config.lua")
local Core = loadMod("core/state.lua")
local State, Helpers = Core.State, Core.Helpers
local CommandsMod = loadMod("core/commands.lua")
local Motion = loadMod("modules/motion.lua")
local Social = loadMod("modules/social.lua")
local Visuals = loadMod("modules/visuals.lua")
local Window = loadMod("ui/window.lua")

local CmdEngine = CommandsMod.Init(Config, State, Helpers)
local UI = Window.Mount(Config, State, Helpers, CmdEngine)

LocalPlayer.Idled:Connect(function()
    if State.AntiAFK then
        pcall(function()
            local vu = game:GetService("VirtualUser")
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    end
end)

LocalPlayer.CharacterRemoving:Connect(function()
    State.OrbitTarget = nil
    State.FollowTarget = nil
    State.AlignMode = nil
    State.Fly = false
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

Helpers.Notify(Config.Brand, Config.Version .. " modular hub loaded!")
