local NEEDS = { "Hungry", "Thirsty", "Sleepy", "Bored", "Dirty", "Sick", "Toilet" }
local ACTIVITIES = { "Camping", "Beach Party", "School", "Pizza Party", "Salon", "Pool Party", "Zoo", "Playground", "Walk", "Ride", "Mystery" }
local EGGS = { ["Cracked Egg"] = "cracked_egg", ["Pet Egg"] = "pet_egg", ["Royal Egg"] = "royal_egg" }
local EGG_NAMES = { "Cracked Egg", "Pet Egg", "Royal Egg" }
local PET_AGES = { "Newborn", "Junior", "Pre-Teen", "Teen", "Post-Teen", "Full-Grown" }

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
				{ type = "info", name = "Dump File" },
			} },
		},
	},

	StartTab = "OVERVIEW",

	Start = function(UI)
		local Players = game:GetService("Players")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local HttpService = game:GetService("HttpService")
		local VirtualUser = game:GetService("VirtualUser")

		local LocalPlayer = Players.LocalPlayer
		local Alive = true
		local Connections = {}
		local Threads = {}

		local CONFIG_FILE = "WorthHUB_AdoptMe.json"
		local DUMP_FILE = "WorthHUB_adoptme_dump.txt"

		local State = { autoDaily = false, autoEgg = false, antiAfk = true, egg = "Cracked Egg", eggDelay = 30 }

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

		local ClientData, Router = nil, nil
		local function Resolve()
			if not ClientData then
				local ok, m = pcall(function()
					return require(ReplicatedStorage:WaitForChild("ClientModules", 2):WaitForChild("Core", 2):WaitForChild("ClientData", 2))
				end)
				if ok and type(m) == "table" then
					ClientData = m
				end
			end
			if not Router then
				local ok, m = pcall(function()
					return require(ReplicatedStorage:WaitForChild("ClientModules", 2):WaitForChild("Core", 2):WaitForChild("RouterClient", 2))
				end)
				if ok and type(m) == "table" then
					Router = m
				end
			end
		end

		local function MyData()
			Resolve()
			if not ClientData then
				return nil
			end
			local ok, d = pcall(function()
				return ClientData.get_data()[LocalPlayer.Name]
			end)
			if ok and type(d) == "table" then
				return d
			end
			return nil
		end

		local function GetRemote(name)
			Resolve()
			if Router and type(Router.get) == "function" then
				local ok, r = pcall(Router.get, name)
				if ok and typeof(r) == "Instance" then
					return r
				end
			end
			local api = ReplicatedStorage:FindFirstChild("API")
			return api and api:FindFirstChild(name)
		end

		local function Call(name, ...)
			local r = GetRemote(name)
			if not r then
				return false, "remote not found"
			end
			local args = table.pack(...)
			if r:IsA("RemoteFunction") then
				local ok, res = pcall(function()
					return r:InvokeServer(table.unpack(args, 1, args.n))
				end)
				return ok, res
			elseif r:IsA("RemoteEvent") then
				local ok, err = pcall(function()
					r:FireServer(table.unpack(args, 1, args.n))
				end)
				return ok, ok and "sent" or err
			end
			return false, "unsupported remote"
		end

		local function Short(v)
			local s = tostring(v)
			if #s > 34 then
				s = string.sub(s, 1, 31) .. "..."
			end
			return s
		end

		local function EquippedPet(d)
			local em = d and d.equip_manager
			local pets = em and em.pets
			if type(pets) == "table" then
				local p = pets[1]
				if p == nil then
					local _, v = next(pets)
					p = v
				end
				if type(p) == "table" then
					return p
				end
			end
			return nil
		end

		local function AilmentKey(name)
			return (string.lower(name):gsub(" ", "_"))
		end

		local KNOWN = {}
		for _, n in ipairs(NEEDS) do
			KNOWN[AilmentKey(n)] = true
		end
		for _, n in ipairs(ACTIVITIES) do
			KNOWN[AilmentKey(n)] = true
		end

		local function PetAilments(d, pet)
			local am = d and d.ailments_manager
			local all = am and am.ailments
			if type(all) ~= "table" then
				return nil
			end
			local id = pet and (pet.unique or pet.pet_unique)
			if id and type(all[id]) == "table" then
				return all[id]
			end
			for k in pairs(all) do
				if KNOWN[k] then
					return all
				end
			end
			return pet and {} or nil
		end

		local startedAt = os.clock()
		local startBucks = nil

		local function StatusLoop()
			local d = MyData()
			UI.statusSet("Data Module", ClientData ~= nil, ClientData and "Found" or "Not found")
			local api = ReplicatedStorage:FindFirstChild("API")
			UI.statusSet("Router API", Router ~= nil or api ~= nil, Router and "RouterClient" or (api and "API folder" or "Not found"))

			local bucks = d and (d.money or d.bucks)
			if type(bucks) == "number" then
				if not startBucks then
					startBucks = bucks
				end
				UI.statusSet("Bucks", true, Fmt(bucks))
				local gained = bucks - startBucks
				local hours = math.max((os.clock() - startedAt) / 3600, 1 / 3600)
				UI.infoSet("Bucks Gained", (gained >= 0 and "+" or "") .. Fmt(gained))
				UI.infoSet("Bucks / Hour", Fmt(gained / hours))
			else
				UI.statusSet("Bucks", nil, "Unknown")
			end
			local sec = math.floor(os.clock() - startedAt)
			UI.infoSet("Session Time", string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor(sec / 60) % 60, sec % 60))

			local pet = EquippedPet(d)
			UI.statusSet("Pet Data", pet ~= nil, pet and "Readable" or "No pet equipped / unreadable")
			if pet then
				local kind = pet.kind or pet.id or "?"
				local props = type(pet.properties) == "table" and pet.properties or {}
				local tags = {}
				if props.mega_neon then
					tags[#tags + 1] = "Mega Neon"
				elseif props.neon then
					tags[#tags + 1] = "Neon"
				end
				if props.flyable then
					tags[#tags + 1] = "F"
				end
				if props.rideable then
					tags[#tags + 1] = "R"
				end
				UI.statusSet("Equipped Pet", true, Prettify(kind))
				UI.statusSet("Pet Age", type(props.age) == "number", type(props.age) == "number" and (PET_AGES[props.age] or ("Age " .. props.age)) or "Unknown")
				UI.statusSet("Pet Type", true, #tags > 0 and table.concat(tags, " · ") or "Normal")
			else
				UI.statusSet("Equipped Pet", false, "None")
				UI.statusSet("Pet Age", nil, "-")
				UI.statusSet("Pet Type", nil, "-")
			end

			local ail = PetAilments(d, pet)
			UI.statusSet("Ailment Data", ail ~= nil, ail ~= nil and "Readable" or "Not readable")
			local function setAilment(name)
				if ail == nil then
					UI.statusSet(name, nil, "Unknown")
				elseif ail[AilmentKey(name)] ~= nil then
					UI.statusSet(name, false, "Active")
				else
					UI.statusSet(name, true, "OK")
				end
			end
			for _, n in ipairs(NEEDS) do
				setAilment(n)
			end
			for _, n in ipairs(ACTIVITIES) do
				setAilment(n)
			end
		end

		Spawn(function()
			while Alive do
				local ok, err = pcall(StatusLoop)
				if not ok then
					warn("[WorthHUB] status error: " .. tostring(err))
				end
				task.wait(1)
			end
		end)

		local lastDaily, lastEgg = "-", "-"
		local nextDaily, nextEgg = 0, 0

		local function ClaimDaily()
			local ok, res = Call("DailyLoginAPI/ClaimDailyReward")
			lastDaily = (ok and "Sent: " or "Failed: ") .. Short(res)
			UI.infoSet("Last Daily", lastDaily)
			return ok
		end

		local function BuyEgg()
			local id = EGGS[State.egg]
			local ok, res = Call("ShopAPI/BuyItem", "pets", id, { buy_count = 1 })
			lastEgg = (ok and "Sent: " or "Failed: ") .. Short(res)
			UI.infoSet("Last Egg", lastEgg)
			return ok
		end

		Spawn(function()
			while Alive do
				local now = os.clock()
				if State.autoDaily and now >= nextDaily then
					nextDaily = now + 1800
					pcall(ClaimDaily)
				end
				if State.autoEgg and now >= nextEgg then
					nextEgg = now + math.max(State.eggDelay, 5)
					pcall(BuyEgg)
				end
				task.wait(1)
			end
		end)

		UI.ButtonActions["Claim Daily Now"] = function()
			local ok = ClaimDaily()
			Notify("Daily Reward", ok and "Request sent. Check the Last Daily row." or "Request failed. Run API Dump.", 4, ok and "ok" or "warn")
		end
		UI.ButtonActions["Buy Egg Now"] = function()
			local ok = BuyEgg()
			Notify("Buy Egg", ok and "Request sent. Check the Last Egg row." or "Request failed. Run API Dump.", 4, ok and "ok" or "warn")
		end

		table.insert(Connections, LocalPlayer.Idled:Connect(function()
			if Alive and State.antiAfk then
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.new(0, 0))
				end)
			end
		end))

		local function KeyLines(tbl, depth, prefix, out)
			if depth > 3 or #out > 500 then
				return
			end
			local keys = {}
			for k in pairs(tbl) do
				keys[#keys + 1] = tostring(k)
			end
			table.sort(keys)
			for _, k in ipairs(keys) do
				local v = tbl[k]
				if v == nil then
					v = tbl[tonumber(k)]
				end
				local t = typeof(v)
				if t == "table" then
					local n = 0
					for _ in pairs(v) do
						n = n + 1
					end
					out[#out + 1] = string.format("%s%s (table, %d)", prefix, k, n)
					if n <= 60 then
						KeyLines(v, depth + 1, prefix .. "  ", out)
					end
				else
					out[#out + 1] = string.format("%s%s (%s)", prefix, k, t)
				end
			end
		end

		UI.ButtonActions["API Dump"] = function()
			local out = {}
			out[#out + 1] = "== WorthHUB Adopt Me dump =="
			out[#out + 1] = "PlaceId " .. tostring(game.PlaceId) .. "  GameId " .. tostring(game.GameId)
			Resolve()
			out[#out + 1] = "ClientData: " .. tostring(ClientData ~= nil) .. "  RouterClient: " .. tostring(Router ~= nil)
			out[#out + 1] = ""
			out[#out + 1] = "-- ReplicatedStorage.API --"
			local api = ReplicatedStorage:FindFirstChild("API")
			if api then
				local names = {}
				for _, c in ipairs(api:GetChildren()) do
					names[#names + 1] = c.ClassName .. "  " .. c.Name
				end
				table.sort(names)
				for i, n in ipairs(names) do
					if i <= 700 then
						out[#out + 1] = n
					end
				end
			else
				out[#out + 1] = "(no API folder)"
			end
			out[#out + 1] = ""
			out[#out + 1] = "-- My data keys --"
			local d = MyData()
			if d then
				KeyLines(d, 0, "", out)
			else
				out[#out + 1] = "(not readable)"
			end
			local text = table.concat(out, "\n")
			print(text)
			local saved = false
			pcall(function()
				if writefile then
					writefile(DUMP_FILE, text)
					saved = true
				end
			end)
			pcall(function()
				if setclipboard then
					setclipboard(text)
				end
			end)
			UI.infoSet("Dump File", saved and DUMP_FILE or "Console only")
			Notify("API Dump", "Printed to the console (F9)" .. (saved and ", saved to a file" or "") .. " and copied to the clipboard.", 6, "ok")
		end

		return function()
			Alive = false
			SaveConfig()
			for _, c in ipairs(Connections) do
				pcall(function()
					c:Disconnect()
				end)
			end
			for _, t in ipairs(Threads) do
				pcall(task.cancel, t)
			end
		end
	end,
}
