local NEEDS = { "Hungry", "Thirsty", "Sleepy", "Bored", "Dirty", "Sick", "Toilet" }
local ACTIVITIES = { "Camping", "Beach Party", "School", "Pizza Party", "Salon", "Pool Party", "Zoo", "Playground", "Walk", "Ride", "Mystery" }
local EGGS = { ["Cracked Egg"] = "cracked_egg", ["Pet Egg"] = "pet_egg", ["Royal Egg"] = "royal_egg" }
local EGG_NAMES = { "Cracked Egg", "Pet Egg", "Royal Egg" }
local PET_AGES = { "Newborn", "Junior", "Pre-Teen", "Teen", "Post-Teen", "Full-Grown" }
local EVENT_WORDS = { "gingerbread", "candy", "present", "snow", "advent", "christmas", "xmas", "ornament", "holiday", "mistletoe", "carrot" }

local function rows(list)
	local out = {}
	for _, n in ipairs(list) do
		out[#out + 1] = { type = "status", name = n }
	end
	return out
end

return {
	Name = "Adopt Me",

	Tabs = {
		{ Name = "OVERVIEW", Section = "Status" },
		{ Name = "PETS", Section = "Status" },
		{ Name = "EVENT", Section = "Gameplay" },
		{ Name = "FARM", Section = "Gameplay" },
		{ Name = "TOOLS", Section = "Gameplay" },
	},

	Pages = {
		OVERVIEW = {
			{ Title = "PLAYER", Icon = "◈", Sub = "Live", Rows = rows({ "Bucks", "Equipped Pet", "Pet Age", "Pet Type" }) },
			{ Title = "SESSION", Icon = "▷", Sub = "This session", Rows = {
				{ type = "info", name = "Session Time" },
				{ type = "info", name = "Bucks Gained" },
				{ type = "info", name = "Bucks / Hour" },
			} },
			{ Title = "COMPATIBILITY", Icon = "⁝", Sub = "Game API checks", Rows = rows({ "Data Module", "Router API", "Pet Data", "Ailment Data" }) },
		},
		PETS = {
			{ Title = "NEEDS", Icon = "◉", Sub = "Cross = needs attention", Rows = rows(NEEDS) },
			{ Title = "ACTIVITIES", Icon = "◆", Sub = "Cross = task active", Rows = rows(ACTIVITIES) },
		},
		EVENT = {
			{ Title = "CHRISTMAS STATUS", Icon = "◈", Sub = "Gingerbread", Rows = {
				{ type = "status", name = "Gingerbread" },
				{ type = "status", name = "Pickups Nearby" },
				{ type = "info", name = "Collected" },
				{ type = "info", name = "Collector" },
			} },
			{ Title = "GINGERBREAD", Icon = "▷", Sub = "Ice skating / minigames", Rows = {
				{ type = "toggle", name = "Auto Collect Gingerbread", key = "autoGinger" },
				{ type = "slider", name = "Collect Delay (ms)", key = "collectDelay", min = 100, max = 1500, default = 300 },
				{ type = "slider", name = "Search Radius", key = "radius", min = 100, max = 3000, default = 900 },
				{ type = "button", name = "Learn Pickup" },
				{ type = "button", name = "Collect Now" },
				{ type = "info", name = "Learned Name" },
			} },
			{ Title = "ADVENT", Icon = "◆", Sub = "Calendar", Rows = {
				{ type = "button", name = "Try Claim Advent" },
				{ type = "info", name = "Last Advent" },
			} },
		},
		FARM = {
			{ Title = "REWARDS", Icon = "◈", Sub = "Daily login", Rows = {
				{ type = "toggle", name = "Auto Claim Daily Reward", key = "autoDaily" },
				{ type = "button", name = "Claim Daily Now" },
				{ type = "info", name = "Last Daily" },
			} },
			{ Title = "EGGS", Icon = "▷", Sub = "Shop purchase", Rows = {
				{ type = "toggle", name = "Auto Buy Egg", key = "autoEgg" },
				{ type = "dropdown", name = "Egg", key = "egg", options = EGG_NAMES },
				{ type = "slider", name = "Buy Delay (s)", key = "eggDelay", min = 5, max = 120, default = 30 },
				{ type = "button", name = "Buy Egg Now" },
				{ type = "info", name = "Last Egg" },
			} },
			{ Title = "SAFETY", Icon = "◎", Sub = "Session", Rows = {
				{ type = "toggle", name = "Anti-AFK", key = "antiAfk" },
			} },
		},
		TOOLS = {
			{ Title = "DIAGNOSTICS", Icon = "⁝", Sub = "Report problems", Rows = {
				{ type = "button", name = "API Dump" },
				{ type = "button", name = "Scan Event Objects" },
				{ type = "info", name = "Dump File" },
			} },
		},
	},

	StartTab = "EVENT",

	Start = function(UI)
		local Players = game:GetService("Players")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local Workspace = game:GetService("Workspace")
		local HttpService = game:GetService("HttpService")
		local VirtualUser = game:GetService("VirtualUser")

		local LocalPlayer = Players.LocalPlayer
		local Alive = true
		local Connections = {}
		local Threads = {}

		local CONFIG_FILE = "WorthHUB_AdoptMe.json"
		local DUMP_FILE = "WorthHUB_adoptme_dump.txt"

		local State = {
			autoDaily = false,
			autoEgg = false,
			antiAfk = true,
			autoGinger = false,
			pickupName = "",
			egg = "Cracked Egg",
			eggDelay = 30,
			collectDelay = 300,
			radius = 900,
		}

		pcall(function()
			if isfile and readfile and isfile(CONFIG_FILE) then
				local d = HttpService:JSONDecode(readfile(CONFIG_FILE))
				if type(d) == "table" then
					for k, v in pairs(State) do
						if type(d[k]) == type(v) then
							State[k] = d[k]
						end
					end
				end
			end
		end)
		if not EGGS[State.egg] then
			State.egg = "Cracked Egg"
		end

		local function SaveConfig()
			pcall(function()
				if writefile then
					writefile(CONFIG_FILE, HttpService:JSONEncode(State))
				end
			end)
		end
		UI.hooks.state = State
		UI.hooks.save = SaveConfig

		local function Spawn(fn)
			local t = task.spawn(fn)
			Threads[#Threads + 1] = t
			return t
		end
		local function Notify(title, msg, duration, kind)
			if Alive then
				pcall(UI.notify, title, msg, duration, kind)
			end
		end

		local function Fmt(n)
			if type(n) ~= "number" then
				return "?"
			end
			local s = tostring(math.floor(n))
			local formatted = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
			return (formatted:gsub("^,", ""))
		end

		local function Prettify(s)
			s = tostring(s or "")
			s = s:gsub("_", " ")
			return (s:gsub("(%a)([%w']*)", function(a, b)
				return a:upper() .. b
			end))
		end

		local function Short(v)
			local s = tostring(v)
			if #s > 34 then
				s = string.sub(s, 1, 31) .. "..."
			end
			return s
		end

		local ClientData, Router = nil, nil
		local nextResolve = 0

		local function FindModule(name)
			local ok, m = pcall(function()
				local inst = ReplicatedStorage:FindFirstChild(name, true)
				if inst and inst:IsA("ModuleScript") then
					return require(inst)
				end
				return nil
			end)
			if ok and type(m) == "table" then
				return m
			end
			return nil
		end

		local function Resolve()
			if ClientData and Router then
				return
			end
			if os.clock() < nextResolve then
				return
			end
			nextResolve = os.clock() + 5
			ClientData = ClientData or FindModule("ClientData")
			Router = Router or FindModule("RouterClient")
		end

		local function FindKey(tbl, keys, depth)
			if type(tbl) ~= "table" or depth > 3 then
				return nil
			end
			for _, k in ipairs(keys) do
				local v = tbl[k]
				if v ~= nil then
					return v
				end
			end
			for k, v in pairs(tbl) do
				if type(v) == "table" and not string.find(string.lower(tostring(k)), "inventory", 1, true) then
					local r = FindKey(v, keys, depth + 1)
					if r ~= nil then
						return r
					end
				end
			end
			return nil
		end

		local function MyData()
			Resolve()
			if not ClientData then
				return nil
			end
			local ok, d = pcall(function()
				local all = ClientData.get_data()
				return all[LocalPlayer.Name] or all[tostring(LocalPlayer.UserId)] or all[LocalPlayer.UserId]
			end)
			if ok and type(d) == "table" then
				return d
			end
			return nil
		end

		local function RemoteMatches(inst, words)
			local n = string.lower(inst.Name)
			for _, w in ipairs(words) do
				if not string.find(n, w, 1, true) then
					return false
				end
			end
			return inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction")
		end

		local function
