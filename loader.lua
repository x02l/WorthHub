local BASE = "https://raw.githubusercontent.com/x02l/WorthHUB/main/"
local function fetch(path)
  return loadstring(game:HttpGet(BASE .. path .. "?t=" .. os.time()))()
end

local Core     = fetch("core/ui.lua")
local Registry = fetch("games/registry.lua")

local detected = Registry.detect(game.Name)

Core.runLoading(function()
  Core.showSelector({
    games    = Registry.list,
    detected = detected,
    onPick = function(choice)
      local mod
      if choice == "universal" then
        mod = fetch("universal/init.lua")
      else
        mod = fetch(choice.file)
      end
      Core.openHub(mod)
    end,
  })
end)