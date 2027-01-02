local BASE = "https://raw.githubusercontent.com/x02l/WorthHub/main/"
local env = (getgenv and getgenv()) or _G

local function fetch(path)
	local src = game:HttpGet(BASE .. path .. "?t=" .. os.time())
	local fn, err = loadstring(src, "=" .. path)
	if not fn then
		error("Failed to compile " .. path .. ": " .. tostring(err), 0)
	end
	return fn()
end

local Core = fetch("core/ui.lua")
Core.fetch = fetch
Core.baseUrl = BASE
Core.loadLogo()
for _, path in ipairs({
	"core/window.lua",
	"core/components.lua",
	"core/loading.lua",
	"core/selector.lua",
	"core/hub.lua",
	"core/updater.lua",
}) do
	fetch(path)(Core)
end

local Registry = fetch("games/registry.lua")
local detected = Registry.detect(game.Name)

local selectorConfig

local function launch(choice)
	local ok, err = pcall(function()
		local mod
		if choice == "universal" then
			mod = fetch("universal/init.lua")
		else
			mod = fetch(choice.file)
		end
		Core.openHub(mod)
	end)
	if not ok then
		warn("[WorthHUB] " .. tostring(err))
		Core.notify("Load failed", tostring(err), 6, "err")
		Core.showSelector(selectorConfig)
	end
end

selectorConfig = { games = Registry.list, detected = detected, onPick = launch }
Core.selectorConfig = selectorConfig
Core.startUpdater()

local function resolveAuto()
	local want = env.WorthAutoPick
	env.WorthAutoPick = nil
	if want == "Universal" then return "universal" end
	if want then
		for _, g in ipairs(Registry.list) do
			if g.name == want then return g end
		end
	end
	local mode = Core.SetState.startupMode
	if mode == "Universal" then return "universal" end
	if mode == "Detected Game" and detected then return detected end
	return nil
end

local function begin()
	local auto = resolveAuto()
	if auto then
		launch(auto)
	else
		Core.showSelector(selectorConfig)
	end
end

local reload = env.WorthReload
env.WorthReload = nil
if reload then
	begin()
else
	Core.runLoading(begin)
end
