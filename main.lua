-- DIETCOKE Hub Entrypoint (Jamun UI Extract Rebrand + Modular Loader)
local BASE = "https://raw.githubusercontent.com/freshen6xy-star/DietCoke/main/"

local function fetchModule(rel)
	local ok, src = pcall(function()
		return game:HttpGet(BASE .. rel .. "?t=" .. tostring(os.time()), true)
	end)
	if not ok or type(src) ~= "string" or #src == 0 then return nil end
	local fn = loadstring(src)
	if not fn then return nil end
	local okRun, mod = pcall(fn)
	return okRun and mod or nil
end

local Config = fetchModule("modules/config.lua")
local State  = fetchModule("modules/state.lua")
local Engine = fetchModule("modules/engine.lua")
local UI     = fetchModule("modules/ui.lua")

if not (Config and State and Engine and UI) then
	warn("[DIETCOKE] Missing modules/ files in repo; upload modules/config.lua, state.lua, engine.lua, ui.lua.")
	return
end

local ctx = {
	Config = Config,
	State = State,
	Engine = Engine,
	UI = UI,
}

Engine.bindLoops(Config, State)
UI.build(ctx)
